package filter;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import model.User;

@WebFilter(filterName = "AuthFilter", urlPatterns = {"/*"})
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) req;
        HttpServletResponse response = (HttpServletResponse) res;

        String contextPath = request.getContextPath();
        String uri = request.getRequestURI();
        String path = uri.substring(contextPath.length());

        // 1. Luôn cho phép tài nguyên tĩnh (CSS, JS, ảnh, uploads) và đăng xuất
        if (path.startsWith("/assets/") || path.startsWith("/uploads/") || path.equals("/logout")) {
            chain.doFilter(request, response);
            return;
        }

        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        boolean isAdmin = (user != null && "admin".equalsIgnoreCase(user.getRole()));

        // 2. Phân quyền cho ADMIN: vào được /admin/* và các trang xem cửa hàng (/home, /products...)
        if (isAdmin) {
            boolean isAdminRoute = path.equals("/admin") || path.startsWith("/admin/");
            boolean isStorefrontRoute = path.isEmpty()
                    || path.equals("/")
                    || path.equals("/home")
                    || path.equals("/products")
                    || path.equals("/product-detail");

            if (isAdminRoute) {
                chain.doFilter(request, response);
                return;
            }

            if (!isStorefrontRoute) {
                response.sendRedirect(contextPath + "/admin/dashboard");
                return;
            }
            // Nếu là trang cửa hàng -> đi tiếp xuống dưới để nạp danh mục cho navbar
        }

        // 3. Nếu KHÔNG PHẢI ADMIN mà cố vào /admin/* -> đẩy về /login hoặc /home
        if (path.startsWith("/admin")) {
            if (user == null) {
                response.sendRedirect(contextPath + "/login");
            } else {
                response.sendRedirect(contextPath + "/home");
            }
            return;
        }

        // 4. Các trang yêu cầu đăng nhập của khách hàng
        boolean isCustomerProtected = path.equals("/profile")
                || path.equals("/checkout")
                || path.startsWith("/orders")
                || path.equals("/cart")
                || path.startsWith("/cart/")
                || path.equals("/add-to-cart");

        if (isCustomerProtected && user == null) {
            response.sendRedirect(contextPath + "/login");
            return;
        }

        // Nạp danh mục cho thanh navbar ở tất cả các trang cửa hàng
        if (request.getAttribute("categories") == null) {
            request.setAttribute("categories", data.dao.Database.getCategoryDao().findAll());
        }

        if (user != null && session.getAttribute("cartCount") == null) {
            int totalQty = data.dao.Database.getCartDao().getTotalQuantity(user.getId());
            session.setAttribute("cartCount", totalQty);
        }
        
        chain.doFilter(request, response);
    }
}
