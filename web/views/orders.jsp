<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<jsp:include page="/inc/header.jsp" />

<main class="py-5">
    <div class="container">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h3 class="fw-bold text-dark mb-1">Đơn hàng của tôi</h3>
                <p class="text-muted small mb-0">Theo dõi lịch sử đặt mua và trạng thái xử lý đơn hàng</p>
            </div>
            <a href="${pageContext.request.contextPath}/home#products" class="btn btn-sm btn-outline-secondary rounded-pill px-3">
                Tiếp tục mua sắm
            </a>
        </div>

        <c:if test="${not empty param.success}">
            <div class="alert alert-dark alert-dismissible fade show rounded-3 small mb-4" role="alert">
                Đặt hàng thành công! Mã đơn hàng của bạn là <strong>#${param.success}</strong>.
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>

        <c:choose>
            <c:when test="${empty orders}">
                <div class="text-center py-5 border rounded-4 bg-light">
                    <p class="text-muted mb-3">Bạn chưa có đơn hàng nào.</p>
                    <a href="${pageContext.request.contextPath}/home#products" class="btn btn-dark rounded-pill px-4">
                        Khám phá linh kiện ngay
                    </a>
                </div>
            </c:when>

            <c:otherwise>
                <div class="d-flex flex-column gap-4">
                    <c:forEach items="${orders}" var="o">
                        <div class="border rounded-4 bg-white overflow-hidden">
                            <!-- Header đơn hàng -->
                            <div class="bg-light px-4 py-3 border-bottom d-flex flex-wrap justify-content-between align-items-center gap-2">
                                <div class="d-flex flex-wrap align-items-center gap-3 small">
                                    <span class="fw-bold text-dark">Đơn hàng #${o.id}</span>
                                    <span class="text-muted">
                                        Ngày đặt: <fmt:formatDate value="${o.created_at}" pattern="dd/MM/yyyy HH:mm" />
                                    </span>
                                    <span class="badge bg-white text-dark border fw-normal">${o.payment_method}</span>
                                    <span class="badge bg-white text-secondary border fw-normal">
                                        <c:choose>
                                            <c:when test="${o.payment_status == 'PAID'}">Đã thanh toán</c:when>
                                            <c:when test="${o.payment_status == 'PENDING_VERIFY'}">Chờ xác nhận CK</c:when>
                                            <c:otherwise>Chưa thanh toán</c:otherwise>
                                        </c:choose>
                                    </span>
                                </div>

                                <div class="d-flex align-items-center gap-2">
                                    <span class="badge rounded-pill px-3 py-2
                                          ${o.status == 'COMPLETED' ? 'bg-dark text-white' : (o.status == 'CANCELLED' ? 'bg-secondary text-white' : 'bg-white text-dark border')}">
                                        <c:choose>
                                            <c:when test="${o.status == 'PENDING'}">Chờ xác nhận</c:when>
                                            <c:when test="${o.status == 'CONFIRMED'}">Đã xác nhận</c:when>
                                            <c:when test="${o.status == 'SHIPPING'}">Đang giao hàng</c:when>
                                            <c:when test="${o.status == 'COMPLETED'}">Hoàn thành</c:when>
                                            <c:when test="${o.status == 'CANCELLED'}">Đã hủy</c:when>
                                            <c:otherwise>${o.status}</c:otherwise>
                                        </c:choose>
                                    </span>
                                    <c:if test="${o.status == 'PENDING'}">
                                        <form action="${pageContext.request.contextPath}/orders" method="post" class="d-inline m-0">
                                            <input type="hidden" name="action" value="cancel">
                                            <input type="hidden" name="orderId" value="${o.id}">
                                            <button type="submit" class="btn btn-sm btn-outline-secondary rounded-pill px-3"
                                                    onclick="return confirm('Xác nhận hủy đơn hàng #${o.id}?');">
                                                Hủy đơn
                                            </button>
                                        </form>
                                    </c:if>
                                </div>
                            </div>

                            <!-- Chi tiết sản phẩm -->
                            <div class="p-4">
                                <div class="d-flex flex-column gap-3 mb-3">
                                    <c:forEach items="${o.details}" var="item">
                                        <div class="d-flex justify-content-between align-items-center gap-3">
                                            <div class="d-flex align-items-center gap-3">
                                                <c:set var="orderItemImg" value="${not empty item.product_image && item.product_image.startsWith('uploads/') ? pageContext.request.contextPath.concat('/').concat(item.product_image) : pageContext.request.contextPath.concat('/assets/images/').concat(item.product_image)}" />
                                                <img src="${orderItemImg}"
                                                     onerror="this.src='https://placehold.co/60x60?text=No+Img'"
                                                     alt="<c:out value='${item.product_name}' />"
                                                     class="rounded border p-1 bg-light" style="width: 52px; height: 52px; object-fit: contain;">
                                                <div>
                                                    <div class="fw-semibold text-dark small"><c:out value="${item.product_name}" /></div>
                                                    <div class="text-muted" style="font-size: 0.78rem;">
                                                        SKU: ${item.sku} &bull; <fmt:formatNumber value="${item.price}" type="number" groupingUsed="true" /> &#8363; &times; ${item.quantity}
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="fw-semibold text-dark small">
                                                <fmt:formatNumber value="${item.subtotal}" type="number" groupingUsed="true" /> &#8363;
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>

                                <hr class="my-3">
                                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2">
                                    <div class="small text-muted">
                                        Giao tới: <strong class="text-dark"><c:out value="${o.receiver_name}" /></strong> (${o.phone}) &mdash; <c:out value="${o.address}" />
                                    </div>
                                    <div class="fs-6 fw-bold text-dark">
                                        Tổng tiền: <fmt:formatNumber value="${o.total}" type="number" groupingUsed="true" /> &#8363;
                                    </div>
                                </div>
                                <c:if test="${(o.payment_method == 'QR' || o.payment_method == 'VIETQR') and o.payment_status != 'PAID' and o.status != 'CANCELLED'}">
                                    <div class="mt-3 p-3 rounded-3 bg-light border d-flex flex-wrap align-items-center gap-3">
                                        <img src="https://img.vietqr.io/image/MB-0900000000-compact2.png?amount=${o.total}&addInfo=TECHSHOP%20DH${o.id}"
                                             alt="Mã thanh toán VietQR" style="width: 130px; height: 130px;" class="rounded border bg-white p-1">
                                        <div class="small">
                                            <div class="fw-bold text-dark mb-1">Quét mã VietQR để thanh toán đơn #${o.id}</div>
                                            <div class="text-muted">Số tiền: <strong class="text-dark"><fmt:formatNumber value="${o.total}" type="number" groupingUsed="true" /> &#8363;</strong></div>
                                            <div class="text-muted">Nội dung CK: <strong class="text-dark">TECHSHOP DH${o.id}</strong></div>
                                            <div class="text-muted" style="font-size: 0.75rem;">Hệ thống sẽ xác nhận trạng thái Đã thanh toán ngay sau khi nhận được giao dịch.</div>
                                        </div>
                                    </div>
                                </c:if>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</main>

<jsp:include page="/inc/footer.jsp" />