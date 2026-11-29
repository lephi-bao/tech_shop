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
import model.User;

@WebServlet(name = "ProfileServlet", urlPatterns = {"/profile"})
public class ProfileServlet extends HttpServlet {

    private static final String PHONE_REGEX = "^0\\d{9}$";

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        request.setAttribute("title", "Hồ sơ cá nhân");
        request.getRequestDispatcher("/views/profile.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String action = request.getParameter("action");

        if ("password".equals(action)) {
            String oldPass = request.getParameter("oldPassword");
            String newPass = request.getParameter("newPassword");
            if (!PasswordUtils.verifyPassword(oldPass, user.getPassword())) {
                request.setAttribute("error", "Mật khẩu hiện tại không chính xác.");
            } else if (newPass == null || newPass.length() < 6) {
                request.setAttribute("error", "Mật khẩu mới phải có ít nhất 6 ký tự.");
            } else {
                String hashed = PasswordUtils.hashPassword(newPass);
                if (Database.getUserDao().updatePassword(user.getId(), hashed)) {
                    user.setPassword(hashed);
                    session.setAttribute("user", user);
                    request.setAttribute("success", "Đổi mật khẩu thành công.");
                } else {
                    request.setAttribute("error", "Không thể cập nhật mật khẩu, vui lòng thử lại.");
                }
            }
        } else {
            String name = trimOrEmpty(request.getParameter("name"));
            String phone = trimOrEmpty(request.getParameter("phone"));
            String address = trimOrEmpty(request.getParameter("address"));

            if (name.isEmpty()) {
                request.setAttribute("error", "Vui lòng nhập họ và tên.");
            } else if (!phone.matches(PHONE_REGEX)) {
                request.setAttribute("error", "Số điện thoại phải gồm 10 chữ số (bắt đầu bằng số 0).");
            } else if (Database.getUserDao().updateProfile(user.getId(), name, phone, address)) {
                user.setName(name);
                user.setPhone(phone);
                user.setAddress(address);
                session.setAttribute("user", user);
                request.setAttribute("success", "Cập nhật thông tin cá nhân thành công.");
            } else {
                request.setAttribute("error", "Không thể cập nhật (số điện thoại có thể đã được sử dụng).");
            }
        }

        request.setAttribute("title", "Hồ sơ cá nhân");
        request.getRequestDispatcher("/views/profile.jsp").forward(request, response);
    }

    private String trimOrEmpty(String raw) {
        return (raw == null) ? "" : raw.trim();
    }
}