<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<div class="ts-product-card">
    <a href="${pageContext.request.contextPath}/product-detail?id=${p.id}" class="ts-product-thumb text-decoration-none">
        <c:choose>
            <c:when test="${p.quantity > 0}">
                <span class="ts-badge-stock bg-success-subtle text-success border border-success-subtle">
                    <i class="bi bi-check-circle-fill me-1"></i>Còn ${p.quantity}
                </span>
            </c:when>
            <c:otherwise>
                <span class="ts-badge-stock bg-danger-subtle text-danger border border-danger-subtle">Hết hàng</span>
            </c:otherwise>
        </c:choose>

        <c:if test="${not empty p.brand_name}">
            <span class="ts-badge-brand">${p.brand_name}</span>
        </c:if>

        <c:set var="imgSrc" value="${fn:startsWith(p.imageUrl, 'http') ? p.imageUrl : pageContext.request.contextPath.concat('/').concat(p.imageUrl)}" />
        <img src="${imgSrc}" alt="${p.name}" loading="lazy">
    </a>

    <div class="p-3 d-flex flex-column flex-grow-1">
        <div class="d-flex justify-content-between align-items-center mb-1">
            <span class="text-uppercase text-primary fw-bold ts-product-meta">${p.category_name}</span>
            <span class="font-mono text-muted ts-product-meta">${p.sku}</span>
        </div>

        <a href="${pageContext.request.contextPath}/product-detail?id=${p.id}" class="ts-product-title mb-2">
            ${p.name}
        </a>

        <div class="ts-product-specs mb-3">
            ${not empty p.specs ? p.specs : (not empty p.description ? p.description : 'Linh kiện chính hãng, bảo hành tiêu chuẩn nhà sản xuất.')}
        </div>

        <div class="mt-auto pt-2 border-top">
            <div class="d-flex align-items-baseline justify-content-between mb-2">
                <span class="text-muted ts-product-meta">Giá bán</span>
                <div class="ts-price">
                    <fmt:formatNumber value="${p.price}" type="number" groupingUsed="true"/>₫
                </div>
            </div>

            <c:choose>
                <c:when test="${p.quantity > 0}">
                    <form action="${pageContext.request.contextPath}/cart" method="post" class="m-0">
                        <input type="hidden" name="action" value="add">
                        <input type="hidden" name="productId" value="${p.id}">
                        <input type="hidden" name="quantity" value="1">
                        <button type="submit" class="btn btn-primary btn-sm rounded-pill w-100 py-2 fw-semibold text-nowrap ts-btn-add-cart" title="Thêm vào giỏ">
                            Thêm vào giỏ hàng
                        </button>
                    </form>
                </c:when>
                <c:otherwise>
                    <button class="btn btn-secondary btn-sm rounded-pill w-100 py-2 fw-semibold text-nowrap" disabled>Tạm hết</button>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>