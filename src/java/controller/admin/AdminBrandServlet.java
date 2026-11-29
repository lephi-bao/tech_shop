package controller.admin;

import data.dao.Database;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import model.Brand;

@WebServlet(name = "AdminBrandServlet", urlPatterns = {"/admin/brands"})
public class AdminBrandServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Brand> brands = Database.getBrandDao().findAllForAdmin();

        String editId = request.getParameter("edit");
        if (editId != null && editId.matches("\\d+")) {
            int id = Integer.parseInt(editId);
            for (Brand b : brands) {
                if (b.getId() == id) {
                    request.setAttribute("editBrand", b);
                    break;
                }
            }
        }

        request.setAttribute("brands", brands);
        request.setAttribute("title", "Quản lý thương hiệu");
        request.getRequestDispatcher("/views/admin/brands.jsp").forward(request, response);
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
                Database.getBrandDao().toggleStatus(id, status);
            }
            response.sendRedirect(request.getContextPath() + "/admin/brands?saved=1");
            return;
        }

        if ("delete".equals(action)) {
            int id = parseIntSafe(request.getParameter("id"), 0);
            if (id > 0) {
                boolean deleted = Database.getBrandDao().delete(id);
                if (!deleted) {
                    request.getSession().setAttribute("error", "Không thể xóa vì đang có sản phẩm thuộc thương hiệu này. Bạn hãy dùng nút Ẩn!");
                    response.sendRedirect(request.getContextPath() + "/admin/brands");
                    return;
                }
            }
            response.sendRedirect(request.getContextPath() + "/admin/brands?saved=1");
            return;
        }

        String idParam = request.getParameter("id");
        String rawName = request.getParameter("name");
        String name = (rawName != null) ? rawName.trim() : "";
        if (name.isEmpty()) {
            request.getSession().setAttribute("error", "Tên thương hiệu không được để trống.");
            response.sendRedirect(request.getContextPath() + "/admin/brands");
            return;
        }

        String statusParam = request.getParameter("status");
        boolean status = "1".equals(statusParam) || "true".equalsIgnoreCase(statusParam) || "on".equalsIgnoreCase(statusParam);
        if (idParam != null && idParam.matches("\\d+")) {
            Database.getBrandDao().update(Integer.parseInt(idParam), name, status);
        } else {
            Database.getBrandDao().insert(name, status);
        }
        response.sendRedirect(request.getContextPath() + "/admin/brands?saved=1");
    }

    private int parseIntSafe(String raw, int defaultVal) {
        if (raw == null || !raw.trim().matches("\\d+")) {
            return defaultVal;
        }
        try {
            return Integer.parseInt(raw.trim());
        } catch (NumberFormatException e) {
            return defaultVal;
        }
    }
}
