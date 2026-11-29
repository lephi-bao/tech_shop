package controller;

import data.dao.Database;
import data.utils.Constants;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.BufferedReader;
import java.io.IOException;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Locale;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@WebServlet(name = "PaymentWebhookServlet", urlPatterns = {"/payment"})
public class PaymentServlet extends HttpServlet {

    // Bắt mã đơn hàng dạng TECHSHOP123 hoặc DH123 trong nội dung chuyển khoản
    private static final Pattern ORDER_CODE_PATTERN =
            Pattern.compile("(?:TECHSHOP|DH)\\s*#?(\\d+)", Pattern.CASE_INSENSITIVE);

    // Bắt số tiền từ các field JSON phổ biến (transferAmount, amount, value)
    private static final Pattern AMOUNT_PATTERN =
            Pattern.compile("\"(?:transferAmount|amount|value)\"\\s*:\\s*\"?([0-9]+(?:\\.[0-9]+)?)\"?");

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json; charset=UTF-8");

        // 1. Xác thực Secret Key từ Header (hỗ trợ chuẩn "Apikey <key>" của SePay hoặc "Bearer <key>" / "X-Webhook-Secret")
        String incomingSecret = extractToken(request);
        if (!isValidSecret(incomingSecret, Constants.WEBHOOK_SECRET)) {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.getWriter().write("{\"success\":false,\"message\":\"Invalid webhook secret\"}");
            return;
        }

        // 2. Đọc toàn bộ JSON body
        StringBuilder body = new StringBuilder();
        try (BufferedReader reader = request.getReader()) {
            String line;
            while ((line = reader.readLine()) != null) {
                body.append(line);
            }
        }
        String payload = body.toString();

        // 3. Trích xuất orderId và số tiền giao dịch
        int orderId = extractOrderId(payload);
        BigDecimal amount = extractAmount(payload);

        if (orderId <= 0 || amount == null) {
            // Trả 200 OK để cổng thanh toán không retry các giao dịch chuyển khoản không thuộc đơn hàng
            response.setStatus(HttpServletResponse.SC_OK);
            response.getWriter().write("{\"success\":false,\"message\":\"Ignored: no matching order code\"}");
            return;
        }

        // 4. Cập nhật trạng thái đơn hàng trong MySQL
        boolean updated = Database.getOrderDao().confirmQrPayment(orderId, amount);
        response.setStatus(HttpServletResponse.SC_OK);
        if (updated) {
            response.getWriter().write("{\"success\":true,\"orderId\":" + orderId + "}");
        } else {
            response.getWriter().write("{\"success\":false,\"message\":\"Order not eligible or amount insufficient\"}");
        }
    }

    private String extractToken(HttpServletRequest request) {
        String customHeader = request.getHeader("X-Webhook-Secret");
        if (customHeader != null && !customHeader.isBlank()) {
            return customHeader.trim();
        }
        String auth = request.getHeader("Authorization");
        if (auth == null || auth.isBlank()) {
            return "";
        }
        String trimmed = auth.trim();
        String lower = trimmed.toLowerCase(Locale.ROOT);
        if (lower.startsWith("apikey ")) {
            return trimmed.substring(7).trim();
        }
        if (lower.startsWith("bearer ")) {
            return trimmed.substring(7).trim();
        }
        return trimmed;
    }

    private boolean isValidSecret(String provided, String expected) {
        if (provided == null || expected == null || expected.isBlank()) {
            return false;
        }
        return MessageDigest.isEqual(
                provided.getBytes(StandardCharsets.UTF_8),
                expected.getBytes(StandardCharsets.UTF_8)
        );
    }

    private int extractOrderId(String json) {
        Matcher m = ORDER_CODE_PATTERN.matcher(json);
        if (m.find()) {
            try {
                return Integer.parseInt(m.group(1));
            } catch (NumberFormatException ignored) {
            }
        }
        return -1;
    }

    private BigDecimal extractAmount(String json) {
        Matcher m = AMOUNT_PATTERN.matcher(json);
        if (m.find()) {
            try {
                return new BigDecimal(m.group(1));
            } catch (NumberFormatException ignored) {
            }
        }
        return null;
    }
}