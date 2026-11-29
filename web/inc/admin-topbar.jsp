<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<header class="bg-white border-bottom px-4 py-3 d-flex justify-content-between align-items-center">
    <div>
        <h4 class="fw-bold mb-0 text-dark">${not empty param.title ? param.title : 'Quản trị hệ thống'}</h4>
        <c:if test="${not empty param.subtitle}">
            <p class="text-muted small mb-0">${param.subtitle}</p>
        </c:if>
    </div>
    <div class="d-flex align-items-center gap-2">
        <span class="badge bg-dark-subtle text-dark border rounded-pill px-3 py-2 fw-semibold">
            <i class="bi bi-shield-check text-primary me-1"></i>
            ${not empty sessionScope.user ? sessionScope.user.name : 'Administrator'}
        </span>
    </div>
</header>