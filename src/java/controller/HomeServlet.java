package controller;

import data.dao.Database;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import model.Category;
import model.Product;

@WebServlet(name = "HomeServlet", urlPatterns = {"/home"})
public class HomeServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Category> lstcategory = Database.getCategoryDao().findAll();
        request.setAttribute("lstcategory", lstcategory);

        List<Product> lstProduct = Database.getProductDao().findAll();
        request.setAttribute("lstProduct", lstProduct);

        // Nhận tham số lọc danh mục giống mẫu của thầy
        request.setAttribute("id_category", request.getParameter("id_category"));

        // Tính thông số phân trang (8 sản phẩm / trang) khi đã đăng nhập
        int pageSize = 8;
        int currentPage = 1;
        String pageParam = request.getParameter("page");
        if (pageParam != null && pageParam.matches("\\d+")) {
            currentPage = Math.max(1, Integer.parseInt(pageParam));
        }

        int totalPages = (int) Math.ceil((double) lstProduct.size() / pageSize);
        if (totalPages > 0 && currentPage > totalPages) {
            currentPage = totalPages;
        }

        request.setAttribute("pageSize", pageSize);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("title", "Home Page");

        request.getRequestDispatcher("/views/home.jsp").forward(request, response);
    }
}