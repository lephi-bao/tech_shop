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

@WebServlet(name = "RegisterServlet", urlPatterns = {"/register"})
public class RegisterServlet extends HttpServlet {

    private static final String EMAIL_REGEX = "^[\\w-+]+(\\.[\\w]+)*@[\\w-]+(\\.[\\w]+)*(\\.[a-zA-Z]{2,})$";
    private static final String PHONE_REGEX = "^0\\d{9}$"; // 10 số, bắt đầu bằng số 0

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/views/register.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String name = request.getParameter("name") != null ? request.getParameter("name").trim() : "";
        String email = request.getParameter("email") != null ? request.getParameter("email").trim() : "";
        String phone = request.getParameter("phone") != null ? request.getParameter("phone").trim() : "";
        String address = request.getParameter("address") != null ? request.getParameter("address").trim() : "";
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        boolean hasError = false;

        if (name.isEmpty()) {
            request.setAttribute("error", "Vui lòng nhập họ và tên!");
            hasError = true;
        }

        if (!email.matches(EMAIL_REGEX)) {
            request.setAttribute("error", "Email không hợp lệ!");
            hasError = true;
        }

        if (!phone.matches(PHONE_REGEX)) {
            request.setAttribute("err", "Số điện thoại phải gồm 10 chữ số (bắt đầu bằng 0)!");
            hasError = true;
        }

        if (password == null || password.length() < 6) {
            request.setAttribute("error_re", "Mật khẩu phải có ít nhất 6 ký tự!");
            hasError = true;
        } else if (!password.equals(confirmPassword)) {
            request.setAttribute("error_re", "Mật khẩu xác nhận không khớp!");
            hasError = true;
        }

        // Dừng ngay và trả về form nếu có bất kỳ lỗi nhập liệu nào
        if (hasError) {
            request.getRequestDispatcher("/views/register.jsp").forward(request, response);
            return;
        }

        if (Database.getUserDao().existsByEmailOrPhone(email, phone)) {
            request.setAttribute("error", "Email hoặc số điện thoại đã được đăng ký!");
            request.getRequestDispatcher("/views/register.jsp").forward(request, response);
            return;
        }

        User user = new User();
        user.setName(name);
        user.setEmail(email);
        user.setPhone(phone);
        user.setAddress(address);
        user.setPassword(PasswordUtils.hashPassword(password));

        if (Database.getUserDao().insert(user)) {
            // Lấy lại bản ghi đầy đủ (có id, role, status mặc định từ DB)
            User createdUser = Database.getUserDao().findByEmailOrPhone(email);
            if (createdUser != null) {
                HttpSession session = request.getSession(true);
                request.changeSessionId(); // Chống Session Fixation
                session.setAttribute("user", createdUser);
            }
            response.sendRedirect(request.getContextPath() + "/home");
        } else {
            request.setAttribute("error", "Đăng ký thất bại, vui lòng thử lại!");
            request.getRequestDispatcher("/views/register.jsp").forward(request, response);
        }
    }
}