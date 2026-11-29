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

@WebServlet(name = "AdminOrderServlet", urlPatterns = {"/admin/orders"})
public class AdminOrderServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Order> orders = Database.getOrderDao().findAll();
        request.setAttribute("orders", orders);
        request.setAttribute("title", "Quản lý đơn hàng");
        request.getRequestDispatcher("/views/admin/orders.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idParam = request.getParameter("orderId");
        String status = request.getParameter("status");
        String paymentStatus = request.getParameter("paymentStatus");

        if (idParam != null && idParam.matches("\\d+") && status != null && paymentStatus != null) {
            int orderId = Integer.parseInt(idParam);
            if ("CANCELLED".equalsIgnoreCase(status)) {
                Database.getOrderDao().cancelOrderAndRestock(orderId, null);
                Database.getOrderDao().updateOrderStatus(orderId, "CANCELLED", paymentStatus);
            } else {
                Database.getOrderDao().updateOrderStatus(orderId, status, paymentStatus);
            }
        }

        response.sendRedirect(request.getContextPath() + "/admin/orders?updated=1");
    }
}