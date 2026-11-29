<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<jsp:include page="/inc/header.jsp" />
<jsp:include page="/inc/navbar.jsp" />

<main class="py-5">
    <div class="container">
        <div class="mb-4">
            <h3 class="fw-bold text-dark mb-1">Xác nhận đặt hàng</h3>
            <p class="text-muted small mb-0">Điền thông tin giao nhận và chọn hình thức thanh toán</p>
        </div>

        <c:if test="${not empty error}">
            <div class="alert alert-danger rounded-3 small">${error}</div>
        </c:if>

        <form action="${pageContext.request.contextPath}/checkout" method="post">
            <div class="row g-4">
                <!-- Cột trái: Thông tin giao hàng -->
                <div class="col-lg-7">
                    <div class="border rounded-4 p-4 bg-white">
                        <h5 class="fw-bold text-dark mb-3">Thông tin người nhận</h5>

                        <div class="mb-3">
                            <label class="form-label small fw-semibold text-dark">Họ và tên người nhận *</label>
                            <input type="text" name="receiverName" class="form-control rounded-3"
                                   value="<c:out value='${sessionScope.user.name}' />" required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label small fw-semibold text-dark">Số điện thoại liên hệ *</label>
                            <input type="text" name="phone" class="form-control rounded-3"
                                   value="<c:out value='${sessionScope.user.phone}' />" required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label small fw-semibold text-dark">Địa chỉ giao hàng chi tiết *</label>
                            <input type="text" name="address" class="form-control rounded-3"
                                   value="<c:out value='${sessionScope.user.address}' />" placeholder="Số nhà, đường, phường/xã, quận/huyện, tỉnh/thành" required>
                        </div>

                        <div class="mb-4">
                            <label class="form-label small fw-semibold text-dark">Ghi chú đơn hàng (tùy chọn)</label>
                            <textarea name="note" rows="2" class="form-control rounded-3" placeholder="Ví dụ: Giao giờ hành chính, gọi trước khi giao..."></textarea>
                        </div>

                        <h5 class="fw-bold text-dark mb-3">Phương thức thanh toán</h5>
                        <div class="d-flex flex-column gap-2">
                            <label class="border rounded-3 p-3 d-flex align-items-center gap-3" style="cursor: pointer;">
                                <input class="form-check-input m-0" type="radio" name="paymentMethod" value="QR" checked>
                                <div>
                                    <div class="fw-semibold text-dark small">Chuyển khoản VietQR NAPAS 24/7</div>
                                    <div class="text-muted" style="font-size: 0.78rem;">Quét mã QR ngân hàng — xác nhận thanh toán nhanh chóng</div>
                                </div>
                            </label>

                            <label class="border rounded-3 p-3 d-flex align-items-center gap-3" style="cursor: pointer;">
                                <input class="form-check-input m-0" type="radio" name="paymentMethod" value="COD">
                                <div>
                                    <div class="fw-semibold text-dark small">Thanh toán khi nhận hàng (COD)</div>
                                    <div class="text-muted" style="font-size: 0.78rem;">Kiểm tra hàng và thanh toán tiền mặt cho nhân viên giao hàng</div>
                                </div>
                            </label>
                        </div>
                    </div>
                </div>

                <!-- Cột phải: Chi tiết đơn hàng -->
                <div class="col-lg-5">
                    <div class="border rounded-4 p-4 bg-light">
                        <h5 class="fw-bold text-dark mb-3">Đơn hàng (${sessionScope.cartCount} sản phẩm)</h5>

                        <div class="d-flex flex-column gap-3 mb-3">
                            <c:forEach items="${sessionScope.cart}" var="item">
                                <div class="d-flex justify-content-between align-items-center gap-2">
                                    <div class="small">
                                        <span class="fw-semibold text-dark"><c:out value="${item.product.name}" /></span>
                                        <span class="text-muted"> &times; ${item.quantity}</span>
                                    </div>
                                    <span class="small fw-semibold text-dark text-nowrap">
                                        <fmt:formatNumber value="${item.subtotal}" type="number" groupingUsed="true" /> &#8363;
                                    </span>
                                </div>
                            </c:forEach>
                        </div>

                        <hr>
                        <div class="d-flex justify-content-between small text-muted mb-2">
                            <span>Phí vận chuyển:</span>
                            <span class="text-dark">Miễn phí</span>
                        </div>
                        <div class="d-flex justify-content-between align-items-baseline mb-4">
                            <span class="fw-semibold text-dark">Tổng thanh toán:</span>
                            <span class="fs-4 fw-bold text-dark">
                                <fmt:formatNumber value="${sessionScope.cartTotal}" type="number" groupingUsed="true" /> &#8363;
                            </span>
                        </div>

                        <button type="submit" class="btn btn-dark w-100 rounded-pill py-2 fw-semibold mb-2">
                            Hoàn tất đặt hàng
                        </button>
                        <a href="${pageContext.request.contextPath}/cart" class="btn btn-outline-secondary w-100 rounded-pill py-2 small">
                            Quay lại giỏ hàng
                        </a>
                    </div>
                </div>
            </div>
        </form>
    </div>
</main>

<jsp:include page="/inc/footer.jsp" />