<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<jsp:include page="/inc/header.jsp" />

<section class="ts-auth-wrapper">
    <div class="container">
        <div class="ts-auth-card">
            <div class="row g-0">
                <!-- Cột trái: Giới thiệu đặc quyền thành viên -->
                <jsp:include page="/inc/_login-register-content.jsp" />

                <!-- Cột phải: Form đăng nhập -->
                <div class="col-lg-7">
                    <div class="ts-auth-form-side">
                        <div class="d-flex justify-content-between align-items-center mb-4">
                            <a href="${pageContext.request.contextPath}/home" class="text-decoration-none text-muted small fw-semibold">
                                <i class="bi bi-arrow-left me-1"></i> Về cửa hàng
                            </a>
                        </div>

                        <h3 class="fw-bold mb-1">Đăng nhập tài khoản</h3>
                        <p class="text-muted small mb-4">Nhập email hoặc số điện thoại đã đăng ký để tiếp tục.</p>

                        <!-- Thông báo lỗi / đăng ký thành công -->
                        <c:set var="errMsg" value="${not empty error ? error : (not empty error_login ? error_login : sessionScope.error_login)}" />
                        <c:if test="${not empty errMsg}">
                            <div class="alert alert-danger d-flex align-items-center gap-2 rounded-3 py-2 px-3 small mb-3" role="alert">
                                <i class="bi bi-exclamation-triangle-fill fs-6"></i>
                                <div>${errMsg}</div>
                            </div>
                            <c:remove var="error_login" scope="session" />
                        </c:if>

                        <c:if test="${param.registered == '1' || not empty success}">
                            <div class="alert alert-success d-flex align-items-center gap-2 rounded-3 py-2 px-3 small mb-3" role="alert">
                                <i class="bi bi-check-circle-fill fs-6"></i>
                                <div>${not empty success ? success : 'Đăng ký tài khoản thành công! Vui lòng đăng nhập.'}</div>
                            </div>
                        </c:if>

                        <form action="${pageContext.request.contextPath}/login" method="post">
                            <div class="mb-3">
                                <label for="emailphone" class="form-label small fw-bold text-dark">Email hoặc số điện thoại</label>
                                <div class="input-group ts-input-group">
                                    <span class="input-group-text rounded-start-3"><i class="bi bi-person-vcard"></i></span>
                                    <input type="text"
                                           class="form-control rounded-end-3"
                                           id="emailphone"
                                           name="emailphone"
                                           value="${param.emailphone}"
                                           placeholder="Nhập email hoặc số điện thoại"
                                           required
                                           autofocus>
                                </div>
                            </div>

                            <div class="mb-3">
                                <label for="loginPassword" class="form-label small fw-bold text-dark">Mật khẩu</label>
                                <div class="input-group ts-input-group">
                                    <span class="input-group-text rounded-start-3"><i class="bi bi-shield-lock"></i></span>
                                    <input type="password"
                                           class="form-control"
                                           id="loginPassword"
                                           name="password"
                                           placeholder="Nhập mật khẩu của bạn"
                                           required>
                                    <button class="btn btn-outline-secondary rounded-end-3 border-start-0 ts-toggle-pwd-btn"
                                            type="button"
                                            id="toggleLoginPwd"
                                            title="Hiện / ẩn mật khẩu">
                                        <i class="bi bi-eye" id="toggleLoginPwdIcon"></i>
                                    </button>
                                </div>
                            </div>

                            <div class="d-flex justify-content-between align-items-center mb-4">
                                <div class="form-check">
                                    <input class="form-check-input" type="checkbox" id="rememberMe" name="remember">
                                    <label class="form-check-label small text-muted" for="rememberMe">
                                        Ghi nhớ phiên đăng nhập
                                    </label>
                                </div>
                                <span class="small text-muted"><i class="bi bi-lock-fill text-success me-1"></i>Kết nối an toàn</span>
                            </div>

                            <button type="submit" class="btn btn-primary ts-btn-submit w-100 text-white mb-4">
                                Đăng nhập <i class="bi bi-box-arrow-in-right ms-1"></i>
                            </button>

                            <div class="text-center pt-3 border-top">
                                <span class="text-muted small">Chưa có tài khoản?</span>
                                <a href="${pageContext.request.contextPath}/register" class="fw-bold text-primary text-decoration-none ms-1">
                                    Đăng ký ngay <i class="bi bi-arrow-right-short"></i>
                                </a>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<script>
    (function () {
        const pwdInput = document.getElementById('loginPassword');
        const toggleBtn = document.getElementById('toggleLoginPwd');
        const toggleIcon = document.getElementById('toggleLoginPwdIcon');

        toggleBtn?.addEventListener('click', function () {
            const isHidden = pwdInput.type === 'password';
            pwdInput.type = isHidden ? 'text' : 'password';
            toggleIcon.className = isHidden ? 'bi bi-eye-slash' : 'bi bi-eye';
        });
    })();
</script>