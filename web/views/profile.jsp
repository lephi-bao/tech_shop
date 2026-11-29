<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<jsp:include page="/inc/header.jsp" />

<main class="py-5">
    <div class="container" style="max-width: 820px;">
        <h3 class="fw-bold text-dark mb-4">Hồ sơ tài khoản</h3>

        <c:if test="${not empty success}">
            <div class="alert alert-dark alert-dismissible fade show rounded-3 small" role="alert">
                ${success}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alert alert-danger alert-dismissible fade show rounded-3 small" role="alert">
                ${error}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <div class="row g-4">
            <div class="col-md-6">
                <form action="${pageContext.request.contextPath}/profile" method="post"
                      class="border rounded-4 p-4 bg-white h-100 d-flex flex-column">
                    <h6 class="fw-bold text-dark mb-3">Thông tin liên hệ &amp; Giao hàng</h6>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Email (Không thể thay đổi)</label>
                        <input type="text" class="form-control form-control-sm rounded-3 bg-light" value="${sessionScope.user.email}" readonly>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Họ và tên *</label>
                        <input type="text" name="name" class="form-control form-control-sm rounded-3" value="<c:out value='${sessionScope.user.name}' />" required>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Số điện thoại *</label>
                        <input type="text" name="phone" class="form-control form-control-sm rounded-3" value="<c:out value='${sessionScope.user.phone}' />" required>
                    </div>
                    <div class="mb-4">
                        <label class="form-label small fw-semibold">Địa chỉ mặc định</label>
                        <input type="text" name="address" class="form-control form-control-sm rounded-3" value="<c:out value='${sessionScope.user.address}' />">
                    </div>
                    <div class="mt-auto">
                        <button type="submit" class="btn btn-dark btn-sm rounded-pill px-4 py-2 fw-semibold">Lưu thông tin</button>
                    </div>
                </form>
            </div>

            <div class="col-md-6">
                <form action="${pageContext.request.contextPath}/profile" method="post"
                      class="border rounded-4 p-4 bg-light h-100 d-flex flex-column">
                    <input type="hidden" name="action" value="password">
                    <h6 class="fw-bold text-dark mb-3">Đổi mật khẩu</h6>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Mật khẩu hiện tại *</label>
                        <input type="password" name="oldPassword" class="form-control form-control-sm rounded-3" required>
                    </div>
                    <div class="mb-4">
                        <label class="form-label small fw-semibold">Mật khẩu mới (tối thiểu 6 ký tự) *</label>
                        <input type="password" name="newPassword" minlength="6" class="form-control form-control-sm rounded-3" required>
                    </div>
                    <div class="mt-auto">
                        <button type="submit" class="btn btn-outline-dark btn-sm rounded-pill px-4 py-2 fw-semibold">Cập nhật mật khẩu</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</main>

<jsp:include page="/inc/footer.jsp" />