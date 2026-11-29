<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<jsp:include page="/inc/header.jsp" />

<main class="container my-4">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-4">
        <div>
            <nav aria-label="breadcrumb">
                <ol class="breadcrumb small mb-1">
                    <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/home" class="text-decoration-none">Trang chủ</a></li>
                    <li class="breadcrumb-item active"><a href="${pageContext.request.contextPath}/products" class="text-decoration-none">Kho linh kiện</a></li>
                        <c:if test="${not empty currentCategory}">
                        <li class="breadcrumb-item active text-primary fw-semibold">${currentCategory.name}</li>
                        </c:if>
                </ol>
            </nav>
            <h3 class="fw-bold mb-0">
                ${not empty currentCategory ? currentCategory.name : 'Tất cả linh kiện & phụ kiện'}
                <span class="badge bg-primary-subtle text-primary fs-6 ms-2 rounded-pill">${totalItems} sản phẩm</span>
            </h3>
        </div>

        <c:if test="${hasActiveFilters}">
            <a href="${pageContext.request.contextPath}/products" class="btn btn-outline-danger btn-sm rounded-pill px-3">
                <i class="bi bi-x-circle me-1"></i> Xóa tất cả bộ lọc
            </a>
        </c:if>
    </div>

    <div class="row g-4">
        <!-- Sidebar Filter -->
        <aside class="col-lg-3">
            <form action="${pageContext.request.contextPath}/products" method="get" class="ts-filter-card">
                <div class="d-flex align-items-center justify-content-between mb-3 pb-2 border-bottom">
                    <span class="fw-bold"><i class="bi bi-sliders2 me-2 text-primary"></i>Bộ lọc kỹ thuật</span>
                </div>

                <div class="mb-3">
                    <label class="form-label small fw-bold text-muted">Từ khóa / SKU</label>
                    <input type="text" name="q" value="${param.q}" class="form-control form-control-sm" placeholder="VD: RTX 4060, B760...">
                </div>

                <div class="mb-3">
                    <label class="form-label small fw-bold text-muted">Danh mục</label>
                    <select name="category" class="form-select form-select-sm">
                        <option value="">-- Tất cả danh mục --</option>
                        <c:forEach var="c" items="${categories}">
                            <option value="${c.id}" ${param.category == c.id ? 'selected' : ''}>${c.name}</option>
                        </c:forEach>
                    </select>
                </div>

                <div class="mb-3">
                    <label class="form-label small fw-bold text-muted">Thương hiệu</label>
                    <select name="brand" class="form-select form-select-sm">
                        <option value="">-- Tất cả hãng --</option>
                        <c:forEach var="b" items="${brands}">
                            <option value="${b.id}" ${param.brand == b.id ? 'selected' : ''}>${b.name}</option>
                        </c:forEach>
                    </select>
                </div>

                <div class="mb-3">
                    <label class="form-label small fw-bold text-muted">Khoảng giá nhanh</label>
                    <select name="priceRange" class="form-select form-select-sm">
                        <option value="">-- Mọi mức giá --</option>
                        <option value="under_1m" ${param.priceRange == 'under_1m' ? 'selected' : ''}>Dưới 1 triệu</option>
                        <option value="1m_3m" ${param.priceRange == '1m_3m' ? 'selected' : ''}>Từ 1 - 3 triệu</option>
                        <option value="3m_7m" ${param.priceRange == '3m_7m' ? 'selected' : ''}>Từ 3 - 7 triệu</option>
                        <option value="over_7m" ${param.priceRange == 'over_7m' ? 'selected' : ''}>Trên 7 triệu</option>
                    </select>
                </div>

                <div class="mb-3">
                    <label class="form-label small fw-bold text-muted">Hoặc nhập khoảng giá (VNĐ)</label>
                    <div class="row g-2">
                        <div class="col-6">
                            <input type="text" name="minPrice" value="${param.minPrice}" class="form-control form-control-sm" placeholder="Từ">
                        </div>
                        <div class="col-6">
                            <input type="text" name="maxPrice" value="${param.maxPrice}" class="form-control form-control-sm" placeholder="Đến">
                        </div>
                    </div>
                </div>

                <div class="mb-3">
                    <label class="form-label small fw-bold text-muted">Sắp xếp theo</label>
                    <select name="sort" class="form-select form-select-sm">
                        <option value="newest" ${param.sort == 'newest' || empty param.sort ? 'selected' : ''}>Mới nhất</option>
                        <option value="price_asc" ${param.sort == 'price_asc' ? 'selected' : ''}>Giá tăng dần</option>
                        <option value="price_desc" ${param.sort == 'price_desc' ? 'selected' : ''}>Giá giảm dần</option>
                        <option value="name_asc" ${param.sort == 'name_asc' ? 'selected' : ''}>Tên A - Z</option>
                    </select>
                </div>

                <div class="form-check form-switch mb-4">
                    <input class="form-check-input" type="checkbox" id="inStockCheck" name="inStock" value="1" ${inStockOnly ? 'checked' : ''}>
                    <label class="form-check-label small fw-semibold" for="inStockCheck">Chỉ hiện sản phẩm còn hàng</label>
                </div>

                <button type="submit" class="btn btn-primary w-100 rounded-pill fw-semibold">
                    <i class="bi bi-funnel-fill me-1"></i> Áp dụng bộ lọc
                </button>
            </form>
        </aside>

        <!-- Product Grid -->
        <section class="col-lg-9">
            <c:choose>
                <c:when test="${empty products}">
                    <div class="bg-white rounded-4 border p-5 text-center">
                        <i class="bi bi-search display-4 text-muted"></i>
                        <h5 class="fw-bold mt-3">Không tìm thấy linh kiện phù hợp</h5>
                        <p class="text-muted small">Hãy thử nới rộng khoảng giá hoặc xóa bớt điều kiện lọc.</p>
                        <a href="${pageContext.request.contextPath}/products" class="btn btn-primary rounded-pill px-4">Xem toàn bộ sản phẩm</a>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="row g-3">
                        <c:forEach var="p" items="${products}">
                            <div class="col-12 col-sm-6 col-xl-4">
                                <div class="ts-product-card">
                                    <a href="${pageContext.request.contextPath}/product-detail?id=${p.id}" class="ts-product-thumb text-decoration-none">
                                        <span class="ts-badge-stock ${p.quantity > 0 ? 'bg-success-subtle text-success' : 'bg-danger-subtle text-danger'}">
                                            ${p.quantity > 0 ? 'Còn '.concat(p.quantity) : 'Hết hàng'}
                                        </span>
                                        <c:if test="${not empty p.brand_name}">
                                            <span class="ts-badge-brand">${p.brand_name}</span>
                                        </c:if>
                                        <c:set var="imgSrc" value="${fn:startsWith(p.imageUrl, 'http') ? p.imageUrl : pageContext.request.contextPath.concat('/').concat(p.imageUrl)}" />
                                        <img src="${imgSrc}" alt="${p.name}" loading="lazy">
                                    </a>

                                    <div class="p-3 d-flex flex-column flex-grow-1">
                                        <div class="d-flex justify-content-between small mb-1">
                                            <span class="text-primary fw-bold" style="font-size: 0.72rem;">${p.category_name}</span>
                                            <span class="font-mono text-muted" style="font-size: 0.72rem;">${p.sku}</span>
                                        </div>
                                        <a href="${pageContext.request.contextPath}/product-detail?id=${p.id}" class="ts-product-title mb-2">${p.name}</a>
                                        <div class="ts-product-specs mb-3">${not empty p.specs ? p.specs : p.description}</div>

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
                            </div>
                        </c:forEach>
                    </div>

                    <c:if test="${totalPages > 1}">
                        <nav class="mt-4 d-flex justify-content-center">
                            <ul class="pagination pagination-sm gap-1">
                                <c:forEach begin="1" end="${totalPages}" var="i">
                                    <c:url var="pageUrl" value="/products">
                                        <c:param name="page" value="${i}"/>
                                        <c:if test="${not empty param.q}"><c:param name="q" value="${param.q}"/></c:if>
                                        <c:if test="${not empty param.category}"><c:param name="category" value="${param.category}"/></c:if>
                                        <c:if test="${not empty param.brand}"><c:param name="brand" value="${param.brand}"/></c:if>
                                        <c:if test="${not empty param.priceRange}"><c:param name="priceRange" value="${param.priceRange}"/></c:if>
                                        <c:if test="${not empty param.minPrice}"><c:param name="minPrice" value="${param.minPrice}"/></c:if>
                                        <c:if test="${not empty param.maxPrice}"><c:param name="maxPrice" value="${param.maxPrice}"/></c:if>
                                        <c:if test="${inStockOnly}"><c:param name="inStock" value="1"/></c:if>
                                        <c:if test="${not empty param.sort}"><c:param name="sort" value="${param.sort}"/></c:if>
                                    </c:url>
                                    <li class="page-item ${i == currentPage ? 'active' : ''}">
                                        <a class="page-link rounded-3 fw-semibold" href="${pageUrl}">${i}</a>
                                    </li>
                                </c:forEach>
                            </ul>
                        </nav>
                    </c:if>
                </c:otherwise>
            </c:choose>
        </section>
    </div>
</main>

<jsp:include page="/inc/footer.jsp" />