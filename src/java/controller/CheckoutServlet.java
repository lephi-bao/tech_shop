package controller;

import data.dao.Database;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.List;
import model.CartItem;
import model.Order;
import model.User;

@WebServlet(name = "CheckoutServlet", urlPatterns = {"/checkout"})
public class CheckoutServlet extends HttpServlet {

    private static final String PHONE_REGEX = "^0\\d{9}$";

    @Override
    @SuppressWarnings("unchecked")
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
        if (cart == null || cart.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/cart");
            return;
        }

        request.setAttribute("title", "Thanh toán đơn hàng");
        request.getRequestDispatcher("/views/checkout.jsp").forward(request, response);
    }

    @Override
    @SuppressWarnings("unchecked")
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
        if (cart == null || cart.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/cart");
            return;
        }

        String receiverName = request.getParameter("receiverName");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");
        String note = request.getParameter("note");
        String paymentMethod = request.getParameter("paymentMethod");

        if (receiverName == null || receiverName.isBlank()
                || phone == null || phone.isBlank()
                || address == null || address.isBlank()) {
            request.setAttribute("error", "Vui lòng nhập đầy đủ họ tên, số điện thoại và địa chỉ nhận hàng.");
            request.getRequestDispatcher("/views/checkout.jsp").forward(request, response);
            return;
        }

        if (!phone.trim().matches(PHONE_REGEX)) {
            request.setAttribute("error", "Số điện thoại người nhận phải gồm 10 chữ số (bắt đầu bằng 0).");
            request.getRequestDispatcher("/views/checkout.jsp").forward(request, response);
            return;
        }

        BigDecimal total = BigDecimal.ZERO;
        for (CartItem item : cart) {
            total = total.add(item.getSubtotal());
        }

        String method = "QR".equalsIgnoreCase(paymentMethod) ? "QR" : "COD";
        String payStatus = "QR".equals(method) ? "PENDING_VERIFY" : "UNPAID";

        Order order = new Order();
        order.setId_user(user.getId());
        order.setReceiver_name(receiverName.trim());
        order.setPhone(phone.trim());
        order.setAddress(address.trim());
        order.setNote(note != null ? note.trim() : null);
        order.setTotal(total);
        order.setPayment_method(method);
        order.setPayment_status(payStatus);

        int orderId = Database.getOrderDao().createOrder(order, cart);
        if (orderId > 0) {
            session.removeAttribute("cart");
            session.setAttribute("cartCount", 0);
            session.setAttribute("cartTotal", BigDecimal.ZERO);
            session.setAttribute("totalAmount", BigDecimal.ZERO);

            response.sendRedirect(request.getContextPath() + "/orders?success=" + orderId);
        } else {
            request.setAttribute("error", "Đặt hàng thất bại (sản phẩm không đủ số lượng tồn kho). Vui lòng kiểm tra lại giỏ hàng.");
            request.getRequestDispatcher("/views/checkout.jsp").forward(request, response);
        }
    }
}