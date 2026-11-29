<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="jakarta.tags.core" %>
<%@taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@taglib prefix="fn" uri="jakarta.tags.functions" %>

<jsp:include page="/inc/header.jsp" />

<main class="py-5">
    <div class="container">
        <!-- Điều hướng quay lại -->
        <nav aria-label="breadcrumb" class="mb-4">
            <ol class="breadcrumb small">
                <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/home" class="text-dark text-decoration-none">Trang chủ</a></li>
                <li class="breadcrumb-item">
                    <a href="${pageContext.request.contextPath}/products?category=${product.id_category}" class="text-dark text-decoration-none">
                        <c:out value="${product.category_name}" />
                    </a>
                </li>
                <li class="breadcrumb-item active text-muted" aria-current="page"><c:out value="${product.name}" /></li>
            </ol>
        </nav>

        <div class="row g-4 g-lg-5 align-items-start">
            <!-- Cột trái: Ảnh sản phẩm -->
            <div class="col-md-5">
                <div class="border rounded-4 bg-light d-flex align-items-center justify-content-center p-4" style="min-height: 360px;">
                    <c:set var="imgSrc" value="${product.image != null && product.image.startsWith('uploads/') ? pageContext.request.contextPath.concat('/').concat(product.image) : pageContext.request.contextPath.concat('/assets/images/').concat(product.image)}" />
                    <img src="${imgSrc}"
                         onerror="this.src='https://placehold.co/400x300?text=No+Image'"
                         alt="<c:out value='${product.name}' />"
                         class="img-fluid" style="max-height: 300px; object-fit: contain;">
                </div>
            </div>

            <!-- Cột phải: Thông tin & Chọn mua -->
            <div class="col-md-7">
                <div class="d-flex align-items-center gap-2 mb-2">
                    <span class="badge bg-light text-dark border fw-normal"><c:out value="${product.category_name}" /></span>
                    <c:if test="${not empty product.brand_name}">
                        <span class="badge bg-dark text-white fw-normal"><c:out value="${product.brand_name}" /></span>
                    </c:if>
                    <c:if test="${not empty product.sku}">
                        <span class="text-muted small ms-auto">SKU: <c:out value="${product.sku}" /></span>
                    </c:if>
                </div>

                <h2 class="fw-bold text-dark mb-3"><c:out value="${product.name}" /></h2>

                <div class="fs-3 fw-bold text-dark mb-3">
                    <fmt:formatNumber value="${product.price}" type="number" groupingUsed="true" /> &#8363;
                </div>

                <p class="small mb-4">
                    Tình trạng:
                    <c:choose>
                        <c:when test="${product.quantity > 0}">
                            <span class="badge bg-success-subtle text-success border border-success-subtle rounded-pill px-3 py-1 fw-semibold">
                                Còn hàng (${product.quantity} sản phẩm)
                            </span>
                        </c:when>
                        <c:otherwise>
                            <span class="badge bg-danger-subtle text-danger border border-danger-subtle rounded-pill px-3 py-1 fw-semibold">
                                Hết hàng
                            </span>
                        </c:otherwise>
                    </c:choose>
                </p>

                <!-- Form thêm vào giỏ hàng -->
                <c:if test="${product.quantity > 0}">
                    <form action="${pageContext.request.contextPath}/cart" method="post" class="d-flex flex-wrap align-items-center gap-3 mb-4">
                        <input type="hidden" name="action" value="add">
                        <input type="hidden" name="productId" value="${product.id}">

                        <div class="d-inline-flex align-items-center border rounded-pill bg-white px-2 py-1">
                            <button type="button" class="btn btn-sm border-0 text-dark fw-bold px-2" onclick="changeDetailQty(-1)">&minus;</button>
                            <input id="qtyInput" type="number" name="quantity" value="1" min="1" max="${product.quantity}"
                                   class="form-control form-control-sm border-0 text-center fw-semibold p-0" style="width: 46px;">
                            <button type="button" class="btn btn-sm border-0 text-dark fw-bold px-2" onclick="changeDetailQty(1)">+</button>
                        </div>

                        <button type="submit" class="btn btn-se-add-cart rounded-pill px-4 py-2">
                            <i class="bi bi-cart-plus me-1"></i> Thêm vào giỏ hàng
                        </button>
                    </form>
                </c:if>

                <hr class="my-4">

                <!-- Mô tả & Bảng thông số kỹ thuật -->
                <c:if test="${not empty product.description}">
                    <div class="mb-4">
                        <h6 class="fw-bold text-dark mb-2">Mô tả sản phẩm</h6>
                        <p class="text-muted small mb-0" style="white-space: pre-line; line-height: 1.65;"><c:out value="${product.description}" /></p>
                    </div>
                </c:if>

                <c:if test="${not empty product.specs}">
                    <%
                        pageContext.setAttribute("crChar", "\r");
                        pageContext.setAttribute("nlChar", "\n");
                    %>
                    <div class="border rounded-4 overflow-hidden bg-white">
                        <div class="px-3 py-2 bg-light border-bottom">
                            <h6 class="fw-bold text-dark mb-0 small">Thông số kỹ thuật</h6>
                        </div>
                        <c:set var="specLines" value="${fn:split(fn:replace(product.specs, crChar, ''), nlChar)}" />
                        <table class="table table-sm table-striped mb-0 small se-specs-table">
                            <tbody>
                                <c:forEach items="${specLines}" var="line">
                                    <c:set var="trimmedLine" value="${fn:trim(line)}" />
                                    <c:if test="${not empty trimmedLine}">
                                        <c:set var="colonIdx" value="${fn:indexOf(trimmedLine, ':')}" />
                                        <c:choose>
                                            <c:when test="${colonIdx > 0}">
                                                <tr>
                                                    <td class="px-3 py-2"><c:out value="${fn:trim(fn:substring(trimmedLine, 0, colonIdx))}" /></td>
                                                    <td class="px-3 py-2 text-dark"><c:out value="${fn:trim(fn:substringAfter(trimmedLine, ':'))}" /></td>
                                                </tr>
                                            </c:when>
                                            <c:otherwise>
                                                <tr>
                                                    <td colspan="2" class="px-3 py-2 text-dark"><c:out value="${trimmedLine}" /></td>
                                                </tr>
                                            </c:otherwise>
                                        </c:choose>
                                    </c:if>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:if>
            </div>
        </div>
    </div>
</main>

<script>
    function changeDetailQty(delta) {
        const input = document.getElementById('qtyInput');
        if (!input) return;
        const max = parseInt(input.max || '999', 10);
        const current = parseInt(input.value || '1', 10);
        const next = Math.min(max, Math.max(1, current + delta));
        input.value = next;
    }
</script>

<jsp:include page="/inc/footer.jsp" />
