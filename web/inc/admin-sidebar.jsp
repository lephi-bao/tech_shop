<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<aside class="ts-admin-sidebar d-flex flex-column">
    <a class="ts-brand mb-4 px-2" href="${pageContext.request.contextPath}/admin/dashboard">
        <span class="ts-brand-badge"><i class="bi bi-cpu-fill"></i></span>
        <span>TECH<span class="text-info">ADMIN</span></span>
    </a>

    <nav class="ts-admin-nav flex-grow-1">
        <a href="${pageContext.request.contextPath}/admin/dashboard"
           class="${param.active == 'dashboard' ? 'active' : ''}">
            <i class="bi bi-speedometer2"></i> Tổng quan
        </a>
        <a href="${pageContext.request.contextPath}/admin/orders"
           class="${param.active == 'orders' ? 'active' : ''}">
            <i class="bi bi-receipt"></i> Đơn hàng
        </a>
        <a href="${pageContext.request.contextPath}/admin/products"
           class="${param.active == 'products' ? 'active' : ''}">
            <i class="bi bi-pc-display"></i> Sản phẩm
        </a>
        <a href="${pageContext.request.contextPath}/admin/categories"
           class="${param.active == 'categories' ? 'active' : ''}">
            <i class="bi bi-tags"></i> Danh mục
        </a>
        <a href="${pageContext.request.contextPath}/admin/brands"
           class="${param.active == 'brands' ? 'active' : ''}">
            <i class="bi bi-award"></i> Thương hiệu
        </a>
        <a href="${pageContext.request.contextPath}/admin/users"
           class="${param.active == 'users' ? 'active' : ''}">
            <i class="bi bi-people"></i> Người dùng
        </a>
    </nav>

    <div class="pt-3 border-top border-secondary border-opacity-25 d-flex flex-column gap-2">
        <a href="${pageContext.request.contextPath}/home" class="btn btn-outline-info btn-sm w-100 rounded-pill fw-semibold">
            <i class="bi bi-shop me-1"></i> Trang chủ cửa hàng
        </a>
        <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-danger btn-sm w-100 rounded-pill">
            <i class="bi bi-box-arrow-left me-1"></i> Đăng xuất
        </a>
    </div>
</aside>