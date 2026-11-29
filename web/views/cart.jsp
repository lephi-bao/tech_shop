<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<jsp:include page="/inc/header.jsp" />

<main class="py-5">
    <div class="container">
        <div class="d-flex justify-content-between align-items-center mb-4">
            <div>
                <h3 class="fw-bold text-dark mb-1">Giỏ hàng của bạn</h3>
                <p class="text-muted small mb-0">Kiểm tra lại linh kiện và số lượng trước khi thanh toán</p>
            </div>
            <c:if test="${not empty sessionScope.cart}">
                <form action="${pageContext.request.contextPath}/cart" method="post" class="m-0">
                    <input type="hidden" name="action" value="clear">
                    <button type="submit" class="btn btn-sm btn-outline-secondary rounded-pill px-3">
                        Xóa toàn bộ giỏ
                    </button>
                </form>
            </c:if>
        </div>

        <c:choose>
            <c:when test="${empty sessionScope.cart}">
                <div class="text-center py-5 border rounded-4 bg-light">
                    <p class="text-muted mb-3">Giỏ hàng của bạn hiện đang trống.</p>
                    <a href="${pageContext.request.contextPath}/home#products" class="btn btn-dark rounded-pill px-4">
                        Tiếp tục chọn linh kiện
                    </a>
                </div>
            </c:when>

            <c:otherwise>
                <c:set var="grandTotal" value="0" />
                <div class="row g-4">
                    <!-- Danh sách sản phẩm trong giỏ -->
                    <div class="col-lg-8">
                        <div class="border rounded-4 bg-white overflow-hidden">
                            <div class="table-responsive">
                                <table class="table align-middle mb-0">
                                    <thead class="bg-light small text-muted">
                                        <tr>
                                            <th class="ps-4 py-3">Sản phẩm</th>
                                            <th class="py-3">Đơn giá</th>
                                            <th class="py-3" style="width: 150px;">Số lượng</th>
                                            <th class="py-3 text-end">Thành tiền</th>
                                            <th class="pe-4 py-3 text-end"></th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach items="${sessionScope.cart}" var="item">
                                            <c:set var="grandTotal" value="${grandTotal + item.subtotal}" />
                                            <tr>
                                                <td class="ps-4 py-3">
                                                    <div class="d-flex align-items-center gap-3">
                                                        <c:set var="imgSrc" value="${not empty item.product.image && item.product.image.startsWith('uploads/') ? pageContext.request.contextPath.concat('/').concat(item.product.image) : pageContext.request.contextPath.concat('/assets/images/').concat(item.product.image)}" />
                                                        <img src="${imgSrc}"
                                                             onerror="this.src='https://placehold.co/80x80?text=No+Img'"
                                                             alt="<c:out value='${item.product.name}' />"
                                                             class="rounded border p-1 bg-light" style="width: 60px; height: 60px; object-fit: contain;">
                                                        <div>
                                                            <a href="${pageContext.request.contextPath}/product-detail?id=${item.product.id}"
                                                               class="fw-semibold text-dark text-decoration-none d-block">
                                                                <c:out value="${item.product.name}" />
                                                            </a>
                                                            <small class="text-muted">Kho còn: ${item.product.quantity}</small>
                                                        </div>
                                                    </div>
                                                </td>
                                                <td class="text-dark">
                                                    <fmt:formatNumber value="${item.product.price}" type="number" groupingUsed="true" /> &#8363;
                                                </td>
                                                <td>
                                                    <form action="${pageContext.request.contextPath}/cart" method="post" class="d-flex align-items-center gap-1 m-0">
                                                        <input type="hidden" name="action" value="update">
                                                        <input type="hidden" name="productId" value="${item.product.id}">
                                                        <input type="number" name="quantity" value="${item.quantity}"
                                                               min="1" max="${item.product.quantity}"
                                                               onchange="this.form.submit()"
                                                               class="form-control form-control-sm text-center" style="width: 68px;">
                                                    </form>
                                                </td>
                                                <td class="text-end fw-bold text-dark">
                                                    <fmt:formatNumber value="${item.subtotal}" type="number" groupingUsed="true" /> &#8363;
                                                </td>
                                                <td class="pe-4 text-end">
                                                    <form action="${pageContext.request.contextPath}/cart" method="post" class="m-0">
                                                        <input type="hidden" name="action" value="remove">
                                                        <input type="hidden" name="productId" value="${item.product.id}">
                                                        <button type="submit" class="btn btn-sm btn-outline-secondary border-0" title="Xóa">
                                                            &times;
                                                        </button>
                                                    </form>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <!-- Khung tổng kết đơn hàng -->
                    <div class="col-lg-4">
                        <div class="border rounded-4 p-4 bg-light">
                            <h5 class="fw-bold text-dark mb-3">Tóm tắt đơn hàng</h5>
                            <div class="d-flex justify-content-between small text-muted mb-2">
                                <span>Tổng số lượng:</span>
                                <span class="fw-semibold text-dark">${sessionScope.cartCount} sản phẩm</span>
                            </div>
                            <div class="d-flex justify-content-between small text-muted mb-3">
                                <span>Phí vận chuyển:</span>
                                <span class="text-dark">Miễn phí</span>
                            </div>
                            <hr>
                            <div class="d-flex justify-content-between align-items-baseline mb-4">
                                <span class="fw-semibold text-dark">Tổng cộng:</span>
                                <span class="fs-4 fw-bold text-dark">
                                    <fmt:formatNumber value="${grandTotal}" type="number" groupingUsed="true" /> &#8363;
                                </span>
                            </div>

                            <a href="${pageContext.request.contextPath}/checkout" class="btn btn-dark w-100 rounded-pill py-2 fw-semibold mb-2">
                                Tiến hành đặt hàng
                            </a>
                            <a href="${pageContext.request.contextPath}/home#products" class="btn btn-outline-secondary w-100 rounded-pill py-2 small">
                                Tiếp tục mua sắm
                            </a>
                        </div>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </div>
</main>

<jsp:include page="/inc/footer.jsp" />