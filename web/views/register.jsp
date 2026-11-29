<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<jsp:include page="/inc/header.jsp" />

<section class="ts-auth-wrapper">
    <div class="container">
        <div class="ts-auth-card">
            <div class="row g-0">
                <!-- Cột trái: Form đăng ký -->
                <div class="col-lg-7">
                    <div class="ts-auth-form-side">
                        <div class="d-flex justify-content-between align-items-center mb-4">
                            <a href="${pageContext.request.contextPath}/home" class="text-decoration-none text-muted small fw-semibold">
                                <i class="bi bi-arrow-left me-1"></i> Về cửa hàng
                            </a>
                        </div>

                        <h3 class="fw-bold mb-1">Đăng ký tài khoản</h3>
                        <p class="text-muted small mb-4">Điền đầy đủ thông tin bên dưới để tạo tài khoản khách hàng.</p>

                        <!-- Thông báo lỗi từ Servlet -->
                        <c:set var="errMsg" value="${not empty error ? error : (not empty error_register ? error_register : sessionScope.error_register)}" />
                        <c:if test="${not empty errMsg}">
                            <div class="alert alert-danger d-flex align-items-center gap-2 rounded-3 py-2 px-3 small mb-3" role="alert">
                                <i class="bi bi-exclamation-triangle-fill fs-6"></i>
                                <div>${errMsg}</div>
                            </div>
                            <c:remove var="error_register" scope="session" />
                        </c:if>

                        <!-- Cảnh báo mật khẩu nhập lại không khớp -->
                        <div class="alert alert-warning d-none align-items-center gap-2 rounded-3 py-2 px-3 small mb-3" id="pwdMismatchAlert" role="alert">
                            <i class="bi bi-exclamation-circle-fill fs-6"></i>
                            <div>Mật khẩu xác nhận không khớp. Vui lòng kiểm tra lại.</div>
                        </div>

                        <form action="${pageContext.request.contextPath}/register" method="post" id="registerForm">
                            <div class="mb-3">
                                <label for="regName" class="form-label small fw-bold text-dark">Họ và tên</label>
                                <div class="input-group ts-input-group">
                                    <span class="input-group-text rounded-start-3"><i class="bi bi-person"></i></span>
                                    <input type="text"
                                           class="form-control rounded-end-3"
                                           id="regName"
                                           name="name"
                                           value="${not empty name ? name : param.name}"
                                           placeholder="Nhập họ và tên của bạn"
                                           required
                                           autofocus>
                                </div>
                            </div>

                            <div class="row g-3 mb-3">
                                <div class="col-md-6">
                                    <label for="regEmail" class="form-label small fw-bold text-dark">Email</label>
                                    <div class="input-group ts-input-group">
                                        <span class="input-group-text rounded-start-3"><i class="bi bi-envelope"></i></span>
                                        <input type="email"
                                               class="form-control rounded-end-3"
                                               id="regEmail"
                                               name="email"
                                               value="${not empty email ? email : param.email}"
                                               placeholder="example@gmail.com"
                                               required>
                                    </div>
                                </div>

                                <div class="col-md-6">
                                    <label for="regPhone" class="form-label small fw-bold text-dark">Số điện thoại</label>
                                    <div class="input-group ts-input-group">
                                        <span class="input-group-text rounded-start-3"><i class="bi bi-telephone"></i></span>
                                        <input type="tel"
                                               class="form-control rounded-end-3"
                                               id="regPhone"
                                               name="phone"
                                               value="${not empty phone ? phone : param.phone}"
                                               placeholder="09xxxxxxxx"
                                               pattern="[0-9]{9,11}"
                                               title="Số điện thoại gồm 9 đến 11 chữ số"
                                               required>
                                    </div>
                                </div>
                            </div>

                            <div class="mb-3">
                                <label for="regPassword" class="form-label small fw-bold text-dark">Mật khẩu</label>
                                <div class="input-group ts-input-group">
                                    <span class="input-group-text rounded-start-3"><i class="bi bi-shield-lock"></i></span>
                                    <input type="password"
                                           class="form-control"
                                           id="regPassword"
                                           name="password"
                                           placeholder="Tối thiểu 6 ký tự"
                                           minlength="6"
                                           required>
                                    <button class="btn btn-outline-secondary rounded-end-3 border-start-0 ts-toggle-pwd-btn"
                                            type="button"
                                            data-target="regPassword"
                                            title="Hiện / ẩn mật khẩu">
                                        <i class="bi bi-eye"></i>
                                    </button>
                                </div>
                            </div>

                            <div class="mb-3">
                                <label for="regConfirmPassword" class="form-label small fw-bold text-dark">Xác nhận mật khẩu</label>
                                <div class="input-group ts-input-group">
                                    <span class="input-group-text rounded-start-3"><i class="bi bi-shield-check"></i></span>
                                    <input type="password"
                                           class="form-control"
                                           id="regConfirmPassword"
                                           name="confirmPassword"
                                           placeholder="Nhập lại mật khẩu"
                                           minlength="6"
                                           required>
                                    <button class="btn btn-outline-secondary rounded-end-3 border-start-0 ts-toggle-pwd-btn"
                                            type="button"
                                            data-target="regConfirmPassword"
                                            title="Hiện / ẩn mật khẩu">
                                        <i class="bi bi-eye"></i>
                                    </button>
                                </div>
                            </div>

                            <div class="form-check mb-4">
                                <input class="form-check-input" type="checkbox" id="agreeTerms" required>
                                <label class="form-check-label small text-muted" for="agreeTerms">
                                    Tôi đồng ý với điều khoản sử dụng và chính sách bảo mật của Tech Shop
                                </label>
                            </div>

                            <button type="submit" class="btn btn-primary ts-btn-submit w-100 text-white mb-4">
                                Tạo tài khoản <i class="bi bi-person-plus-fill ms-1"></i>
                            </button>

                            <div class="text-center pt-3 border-top">
                                <span class="text-muted small">Đã có tài khoản?</span>
                                <a href="${pageContext.request.contextPath}/login" class="fw-bold text-primary text-decoration-none ms-1">
                                    Đăng nhập ngay <i class="bi bi-arrow-right-short"></i>
                                </a>
                            </div>
                        </form>
                    </div>
                </div>

                <!-- Cột phải: Giới thiệu đặc quyền thành viên -->

                <jsp:include page="/inc/_login-register-content.jsp" />
            </div>
        </div>
    </div>
</section>

<script>
    (function () {
        document.querySelectorAll('.ts-toggle-pwd-btn').forEach(function (btn) {
            btn.addEventListener('click', function () {
                const input = document.getElementById(btn.getAttribute('data-target'));
                const icon = btn.querySelector('i');
                const isHidden = input.type === 'password';
                input.type = isHidden ? 'text' : 'password';
                icon.className = isHidden ? 'bi bi-eye-slash' : 'bi bi-eye';
            });
        });

        const form = document.getElementById('registerForm');
        const pwd = document.getElementById('regPassword');
        const confirmPwd = document.getElementById('regConfirmPassword');
        const alertBox = document.getElementById('pwdMismatchAlert');

        form?.addEventListener('submit', function (e) {
            if (pwd.value !== confirmPwd.value) {
                e.preventDefault();
                alertBox.classList.remove('d-none');
                alertBox.classList.add('d-flex');
                confirmPwd.focus();
            } else {
                alertBox.classList.add('d-none');
                alertBox.classList.remove('d-flex');
            }
        });
    })();
</script>
