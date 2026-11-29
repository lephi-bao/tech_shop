package data.utils;

import data.dao.Database;
import java.io.InputStream;
import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.net.http.HttpTimeoutException;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Properties;
import java.util.Set;
import model.Product;

public class AIUtils {

    private static final String DEFAULT_MODEL = "gemini-3.8-flash";
    private static final int MAX_CONTEXT_PRODUCTS = 60;
    private static volatile String cachedWorkingModel = null;

    private static final HttpClient HTTP_CLIENT = HttpClient.newBuilder()
            .version(HttpClient.Version.HTTP_1_1)
            .connectTimeout(Duration.ofSeconds(10))
            .build();

    public static String askHardwareAssistant(String userMessage) {
        String apiKey = System.getenv("GEMINI_API_KEY");
        if (apiKey == null || apiKey.isBlank()) {
            try (InputStream is = Thread.currentThread().getContextClassLoader().getResourceAsStream("config.properties")) {
                if (is != null) {
                    Properties props = new Properties();
                    props.load(is);
                    apiKey = props.getProperty("GEMINI_API_KEY");
                }
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        if (apiKey == null || apiKey.isBlank()) {
            return "Hệ thống chưa cấu hình GEMINI_API_KEY trong biến môi trường hoặc src/java/config.properties.";
        }
        apiKey = apiKey.trim();

        String inventory = buildFilteredInventory(userMessage);

        String systemInstruction = "Bạn là chuyên viên tư vấn phần cứng PC của cửa hàng Tech Shop. "
                + "Tư vấn build PC theo ngân sách, gợi ý nâng cấp và kiểm tra tương thích (Socket CPU, Mainboard, chuẩn RAM DDR4/DDR5, công suất PSU). "
                + "Chỉ đề xuất các sản phẩm đang sẵn kho dưới đây, nêu rõ mã SKU, giá bán và cộng chính xác tổng chi phí nếu build bộ máy. "
                + "QUY TẮC ĐỊNH DẠNG BẮT BUỘC: Tuyệt đối KHÔNG dùng ký tự Markdown như dấu sao (*, **) hay dấu thăng (#). "
                + "Chỉ trình bày văn bản thuần: dùng số thứ tự (1., 2., 3...) cho danh sách sản phẩm hoặc linh kiện trong cấu hình, và dùng dấu gạch ngang (-) cho các ý thông số hoặc giải thích phụ.\n"
                + inventory;

        String payload = "{"
                + "\"system_instruction\":{\"parts\":[{\"text\":" + escapeJson(systemInstruction) + "}]},"
                + "\"contents\":[{\"parts\":[{\"text\":" + escapeJson(userMessage) + "}]}],"
                + "\"generationConfig\":{\"maxOutputTokens\":1024,\"temperature\":0.4}"
                + "}";

        try {
            Set<String> modelsToTry = new LinkedHashSet<>();
            if (cachedWorkingModel != null) {
                modelsToTry.add(cachedWorkingModel);
            }
            modelsToTry.add(DEFAULT_MODEL);
            modelsToTry.addAll(findFastModels(HTTP_CLIENT, apiKey));

            int attempts = 0;
            String lastError = "Máy chủ AI phản hồi chậm.";

            for (String model : modelsToTry) {
                if (attempts >= 3) {
                    break;
                }
                attempts++;
                try {
                    HttpResponse<String> response = callGenerateApi(HTTP_CLIENT, apiKey, model, payload);
                    if (response.statusCode() == 200) {
                        cachedWorkingModel = model;
                        String rawText = extractJsonField(response.body(), "\"text\":");
                        return formatPlainResponse(rawText);
                    }
                    cachedWorkingModel = null;
                    lastError = "HTTP " + response.statusCode() + ": " + extractJsonField(response.body(), "\"message\":");
                    System.err.println("[AIUtils] Model " + model + " -> " + lastError);
                } catch (HttpTimeoutException te) {
                    cachedWorkingModel = null;
                    lastError = "Model " + model + " phản hồi quá 20 giây.";
                    System.err.println("[AIUtils] Timeout trên model: " + model);
                }
            }

            return "Trợ lý AI tạm thời quá tải (" + lastError + "). Bạn vui lòng thử gửi lại sau vài giây nhé.";
        } catch (Exception e) {
            return "Không thể kết nối tới máy chủ AI: " + e.getMessage();
        }
    }

    private static String buildFilteredInventory(String userMessage) {
        List<Product> allProducts = Database.getProductDao().findAll();
        List<Product> inStock = new ArrayList<>();
        for (Product p : allProducts) {
            if (p.isStatus() && p.getQuantity() > 0) {
                inStock.add(p);
            }
        }

        List<Product> selected = inStock;
        if (inStock.size() > MAX_CONTEXT_PRODUCTS && userMessage != null && !userMessage.isBlank()) {
            String lowerQuery = userMessage.toLowerCase(Locale.ROOT);
            String[] tokens = lowerQuery.split("[^\\p{L}\\p{Nd}]+");
            List<Product> matched = new ArrayList<>();
            List<Product> others = new ArrayList<>();

            for (Product p : inStock) {
                String haystack = (p.getSku() + " " + p.getName() + " " + p.getCategory_name() + " "
                        + (p.getBrand_name() != null ? p.getBrand_name() : "") + " "
                        + (p.getSpecs() != null ? p.getSpecs() : "")).toLowerCase(Locale.ROOT);
                boolean hit = false;
                for (String token : tokens) {
                    if (token.length() >= 2 && haystack.contains(token)) {
                        hit = true;
                        break;
                    }
                }
                if (hit) {
                    matched.add(p);
                } else {
                    others.add(p);
                }
            }

            selected = new ArrayList<>(matched);
            for (Product p : others) {
                if (selected.size() >= MAX_CONTEXT_PRODUCTS) {
                    break;
                }
                selected.add(p);
            }
        } else if (inStock.size() > MAX_CONTEXT_PRODUCTS) {
            selected = inStock.subList(0, MAX_CONTEXT_PRODUCTS);
        }

        StringBuilder inventory = new StringBuilder();
        for (Product p : selected) {
            String shortSpecs = "";
            if (p.getSpecs() != null && !p.getSpecs().isBlank()) {
                shortSpecs = p.getSpecs().replaceAll("\\s+", " ").trim();
                if (shortSpecs.length() > 100) {
                    shortSpecs = shortSpecs.substring(0, 100) + "...";
                }
            }
            inventory.append("- [").append(p.getSku()).append("] ")
                    .append(p.getName())
                    .append(" | Loại: ").append(p.getCategory_name())
                    .append(" | Giá: ").append(p.getPrice()).append(" VNĐ")
                    .append(" | Kho: ").append(p.getQuantity());
            if (!shortSpecs.isEmpty()) {
                inventory.append(" | TS: ").append(shortSpecs);
            }
            inventory.append("\n");
        }
        return inventory.toString();
    }

    private static HttpResponse<String> callGenerateApi(HttpClient client, String apiKey, String model, String payload)
            throws Exception {
        String url = "https://generativelanguage.googleapis.com/v1beta/models/"
                + model + ":generateContent?key=" + apiKey;
        HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create(url))
                .header("Content-Type", "application/json; charset=UTF-8")
                .timeout(Duration.ofSeconds(20))
                .POST(HttpRequest.BodyPublishers.ofString(payload, StandardCharsets.UTF_8))
                .build();
        return client.send(request, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
    }

    private static List<String> findFastModels(HttpClient client, String apiKey) {
        List<String> flashLiteModels = new ArrayList<>();
        List<String> flashModels = new ArrayList<>();
        try {
            HttpRequest listReq = HttpRequest.newBuilder()
                    .uri(URI.create("https://generativelanguage.googleapis.com/v1beta/models?key=" + apiKey))
                    .timeout(Duration.ofSeconds(10))
                    .GET()
                    .build();
            HttpResponse<String> listRes = client.send(listReq, HttpResponse.BodyHandlers.ofString(StandardCharsets.UTF_8));
            if (listRes.statusCode() == 200) {
                String[] blocks = listRes.body().split("\"name\"\\s*:\\s*\"models/");
                for (int i = 1; i < blocks.length; i++) {
                    String block = blocks[i];
                    int endQuote = block.indexOf('"');
                    if (endQuote <= 0) {
                        continue;
                    }
                    String name = block.substring(0, endQuote);
                    if (name.startsWith("gemini-")
                            && name.contains("flash")
                            && !name.equals(DEFAULT_MODEL)
                            && !name.contains("image")
                            && !name.contains("live")
                            && !name.contains("tts")
                            && !name.contains("audio")
                            && !name.contains("computer-use")
                            && !name.contains("exp")
                            && block.contains("generateContent")) {
                        if (name.contains("lite")) {
                            flashLiteModels.add(name);
                        } else {
                            flashModels.add(name);
                        }
                    }
                }
            }
        } catch (Exception ignored) {
        }
        List<String> prioritized = new ArrayList<>(flashLiteModels);
        prioritized.addAll(flashModels);
        return prioritized;
    }

    private static String formatPlainResponse(String text) {
        if (text == null) {
            return "";
        }
        String cleaned = text.replace("**", "");
        cleaned = cleaned.replaceAll("(?m)^\\s*#{1,6}\\s+", "");
        cleaned = cleaned.replaceAll("(?m)^\\s*\\*\\s+", "- ");
        cleaned = cleaned.replaceAll("(?<!\\w)\\*([^\\n*]+)\\*(?!\\w)", "$1");
        return cleaned.trim();
    }

    private static String escapeJson(String text) {
        if (text == null) {
            return "\"\"";
        }
        String escaped = text.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "")
                .replace("\t", " ")
                .replaceAll("[\\x00-\\x1F]", "");
        return "\"" + escaped + "\"";
    }

    private static String extractJsonField(String json, String keyToken) {
        int idx = json.indexOf(keyToken);
        if (idx < 0) {
            return "Không trích xuất được nội dung phản hồi từ AI.";
        }
        int start = json.indexOf('"', idx + keyToken.length()) + 1;
        StringBuilder sb = new StringBuilder();
        boolean escaped = false;
        for (int i = start; i < json.length(); i++) {
            char c = json.charAt(i);
            if (escaped) {
                if (c == 'n') {
                    sb.append('\n');
                } else if (c == 't') {
                    sb.append('\t');
                } else if (c == 'u' && i + 4 < json.length()) {
                    String hex = json.substring(i + 1, i + 5);
                    try {
                        sb.append((char) Integer.parseInt(hex, 16));
                        i += 4;
                    } catch (NumberFormatException e) {
                        sb.append("\\u").append(hex);
                        i += 4;
                    }
                } else if (c != 'r') {
                    sb.append(c);
                }
                escaped = false;
            } else if (c == '\\') {
                escaped = true;
            } else if (c == '"') {
                break;
            } else {
                sb.append(c);
            }
        }
        return sb.toString();
    }
}