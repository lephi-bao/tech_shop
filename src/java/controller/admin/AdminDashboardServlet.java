package controller.admin;

import data.dao.Database;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import model.Order;
import model.Product;

@WebServlet(name = "AdminDashboardServlet", urlPatterns = {"/admin/dashboard"})
public class AdminDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Product> allProducts = Database.getProductDao().findAllForAdmin();
        List<Product> lowStockProducts = allProducts.stream()
                .filter(p -> p.isStatus() && p.getQuantity() <= 10)
                .toList();

        List<Order> allOrders = Database.getOrderDao().findAll();
        List<Order> recentOrders = allOrders.stream().limit(5).toList();

        request.setAttribute("totalRevenue", Database.getOrderDao().getTotalRevenue());
        request.setAttribute("totalOrders", Database.getOrderDao().countOrdersByStatus(null));
        request.setAttribute("pendingOrders", Database.getOrderDao().countOrdersByStatus("PENDING"));
        request.setAttribute("shippingOrders", Database.getOrderDao().countOrdersByStatus("SHIPPING"));
        request.setAttribute("completedOrders", Database.getOrderDao().countOrdersByStatus("COMPLETED"));
        request.setAttribute("totalProducts", allProducts.size());
        request.setAttribute("totalUsers", Database.getUserDao().findAll().size());
        request.setAttribute("lowStockProducts", lowStockProducts);
        request.setAttribute("recentOrders", recentOrders);
        request.getRequestDispatcher("/views/admin/dashboard.jsp").forward(request, response);
    }
}