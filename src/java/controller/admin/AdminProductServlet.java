package controller.admin;

import data.dao.Database;
import data.utils.UploadUtils;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;
import java.io.IOException;
import java.math.BigDecimal;
import model.Product;

@WebServlet(name = "AdminProductServlet", urlPatterns = {"/admin/products"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2,
        maxFileSize = 1024 * 1024 * 10,
        maxRequestSize = 1024 * 1024 * 50
)
public class AdminProductServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String editParam = getFirstParam(request, "edit", "editId");
        if (editParam != null && editParam.matches("\\d+")) {
            Product editProd = Database.getProductDao().findByIdForAdmin(Integer.parseInt(editParam));
            request.setAttribute("editProduct", editProd);
            request.setAttribute("product", editProd);
        }

        request.setAttribute("products", Database.getProductDao().findAllForAdmin());
        request.setAttribute("categories", Database.getCategoryDao().findAllForAdmin());
        request.setAttribute("brands", Database.getBrandDao().findAllForAdmin());
        request.setAttribute("title", "Quản lý sản phẩm");
        request.getRequestDispatcher("/views/admin/products.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("toggle".equals(action)) {
            int id = parseIntSafe(request.getParameter("id"), 0);
            boolean status = Boolean.parseBoolean(request.getParameter("status"));
            if (id > 0) {
                Database.getProductDao().toggleStatus(id, status);
            }
            response.sendRedirect(request.getContextPath() + "/admin/products?msg=updated");
            return;
        }

        if ("restock".equals(action)) {
            int id = parseIntSafe(request.getParameter("id"), 0);
            int amount = parseIntSafe(request.getParameter("amount"), 0);
            if (id > 0 && amount > 0) {
                Database.getProductDao().addStock(id, amount);
            }
            response.sendRedirect(request.getContextPath() + "/admin/dashboard?restocked=1");
            return;
        }

        if ("delete".equals(action)) {
            int id = parseIntSafe(request.getParameter("id"), 0);
            if (id > 0) {
                boolean deleted = Database.getProductDao().delete(id);
                if (!deleted) {
                    request.getSession().setAttribute("error", "Không thể xóa sản phẩm này vì đã có trong đơn hàng. Bạn hãy dùng nút Ẩn!");
                } else {
                    response.sendRedirect(request.getContextPath() + "/admin/products?msg=deleted");
                    return;
                }
            }
            response.sendRedirect(request.getContextPath() + "/admin/products");
            return;
        }

        int productId = parseIntSafe(getFirstParam(request, "id", "productId", "product_id"), 0);
        int categoryId = parseIntSafe(getFirstParam(request, "id_category", "categoryId", "category_id"), 0);
        int brandId = parseIntSafe(getFirstParam(request, "id_brand", "brandId", "brand_id"), 0);

        if (categoryId <= 0) {
            response.sendRedirect(request.getContextPath() + "/admin/products?error=missing_category");
            return;
        }

        String sku = trimOrEmpty(request.getParameter("sku"));
        String name = trimOrEmpty(request.getParameter("name"));
        BigDecimal price = parsePriceSafe(request.getParameter("price"));
        int quantity = Math.max(0, parseIntSafe(request.getParameter("quantity"), 0));
        String description = request.getParameter("description");
        String specs = request.getParameter("specs");
        String statusParam = request.getParameter("status");
        boolean status = "1".equals(statusParam) || "true".equalsIgnoreCase(statusParam) || "on".equalsIgnoreCase(statusParam);

        Part imagePart = null;
        try {
            imagePart = request.getPart("imageFile");
        } catch (Exception ignored) {
        }

        String savedPath = (imagePart != null && imagePart.getSize() > 0)
                ? UploadUtils.saveProductImage(imagePart, sku)
                : null;
        String finalImage = savedPath;

        if (finalImage == null) {
            String oldImage = request.getParameter("oldImage");
            if (productId > 0 && oldImage != null && !oldImage.isBlank()) {
                finalImage = oldImage.trim();
            } else {
                finalImage = sku.toLowerCase() + ".png";
            }
        }

        Product p = new Product(
                productId,
                categoryId,
                (brandId > 0) ? brandId : null,
                sku,
                name,
                price,
                quantity,
                finalImage,
                description,
                specs,
                status
        );

        if (productId > 0) {
            Database.getProductDao().update(p);
        } else {
            Database.getProductDao().insert(p);
        }

        response.sendRedirect(request.getContextPath() + "/admin/products?msg=saved");
    }

    private String getFirstParam(HttpServletRequest request, String... names) {
        for (String name : names) {
            String val = request.getParameter(name);
            if (val != null && !val.isBlank()) {
                return val.trim();
            }
        }
        return null;
    }

    private int parseIntSafe(String raw, int defaultVal) {
        if (raw == null || raw.isBlank()) {
            return defaultVal;
        }
        try {
            return Integer.parseInt(raw.trim());
        } catch (NumberFormatException e) {
            return defaultVal;
        }
    }

    private BigDecimal parsePriceSafe(String raw) {
        if (raw == null || raw.isBlank()) {
            return BigDecimal.ZERO;
        }
        String trimmed = raw.trim().replaceAll("\\s+", "");
        // Loại bỏ phần thập phân .00 hoặc ,00 từ DECIMAL(15,2) trước khi xóa dấu phân cách hàng nghìn
        trimmed = trimmed.replaceFirst("[.,]\\d{1,2}$", "");
        String cleaned = trimmed.replaceAll("[.,]", "");
        if (cleaned.isEmpty()) {
            return BigDecimal.ZERO;
        }
        try {
            BigDecimal value = new BigDecimal(cleaned);
            return value.compareTo(BigDecimal.ZERO) < 0 ? BigDecimal.ZERO : value;
        } catch (NumberFormatException e) {
            return BigDecimal.ZERO;
        }
    }

    private String trimOrEmpty(String raw) {
        return (raw == null) ? "" : raw.trim();
    }
}