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
import model.Product;
import model.User;

@WebServlet(name = "CartServlet", urlPatterns = {"/cart"})
public class CartServlet extends HttpServlet {

    private void syncCartSession(HttpSession session, int userId, HttpServletRequest request) {
        List<CartItem> cart = Database.getCartDao().findByUserId(userId);
        int totalQty = cart.stream().mapToInt(CartItem::getQuantity).sum();
        BigDecimal totalAmount = cart.stream()
                .map(CartItem::getSubtotal)
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        session.setAttribute("cart", cart);
        session.setAttribute("cartCount", totalQty);
        session.setAttribute("cartTotal", totalAmount);
        session.setAttribute("totalAmount", totalAmount);

        if (request != null) {
            request.setAttribute("cart", cart);
            request.setAttribute("cartItems", cart);
            request.setAttribute("cartTotal", totalAmount);
            request.setAttribute("totalAmount", totalAmount);
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        syncCartSession(session, user.getId(), request);
        request.getRequestDispatcher("/views/cart.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");
        if (action == null || action.isBlank()) {
            action = "add";
        }

        if ("clear".equals(action)) {
            Database.getCartDao().clearByUserId(user.getId());
        } else {
            int productId = parseIntSafe(request.getParameter("productId"), 0);
            if (productId > 0) {
                switch (action) {
                    case "add" -> {
                        int qty = Math.max(1, parseIntSafe(request.getParameter("quantity"), 1));
                        Database.getCartDao().addOrUpdate(user.getId(), productId, qty);
                    }
                    case "update" -> {
                        int qty = parseIntSafe(request.getParameter("quantity"), 1);
                        if (qty > 0) {
                            Database.getCartDao().updateQuantity(user.getId(), productId, qty);
                        } else {
                            Database.getCartDao().remove(user.getId(), productId);
                        }
                    }
                    case "remove" -> Database.getCartDao().remove(user.getId(), productId);
                }
            }
        }

        syncCartSession(session, user.getId(), null);

        String referer = request.getHeader("Referer");
        if ("add".equals(action) && referer != null && !referer.contains("/cart")) {
            response.sendRedirect(referer);
        } else {
            response.sendRedirect(request.getContextPath() + "/cart");
        }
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
}