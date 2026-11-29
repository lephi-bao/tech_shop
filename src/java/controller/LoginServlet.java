package controller;

import data.dao.Database;
import data.utils.PasswordUtils;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import model.CartItem;
import model.User;

@WebServlet(name = "LoginServlet", urlPatterns = {"/login"})
public class LoginServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("user") != null) {
            response.sendRedirect(request.getContextPath() + "/home");
            return;
        }

        request.getRequestDispatcher("/views/login.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String emailphone = request.getParameter("emailphone"); // Email hoặc SĐT
        String password = request.getParameter("password");

        User user = Database.getUserDao().findByEmailOrPhone(emailphone != null ? emailphone.trim() : "");
        if (user == null || !PasswordUtils.verifyPassword(password, user.getPassword())) {
            request.setAttribute("error", "Email/Số điện thoại hoặc mật khẩu không chính xác!");
            request.setAttribute("emailphone", emailphone);
            request.getRequestDispatcher("/views/login.jsp").forward(request, response);
            return;
        }

        if (!user.isStatus()) {
            request.setAttribute("error", "Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản trị viên!");
            request.getRequestDispatcher("/views/login.jsp").forward(request, response);
            return;
        }

        // Tạo session mới & chống Session Fixation
        HttpSession session = request.getSession(true);
        request.changeSessionId();
        session.setAttribute("user", user);

        List<CartItem> cart = Database.getCartDao().findByUserId(user.getId());
        int totalQty = cart.stream().mapToInt(CartItem::getQuantity).sum();
        session.setAttribute("cart", cart);
        session.setAttribute("cartCount", totalQty);

        if ("admin".equalsIgnoreCase(user.getRole())) {
            response.sendRedirect(request.getContextPath() + "/admin/dashboard");
        } else {
            response.sendRedirect(request.getContextPath() + "/home");
        }
    }
}
