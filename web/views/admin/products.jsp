<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Quản lý sản phẩm | Tech Shop</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
        <link href="${pageContext.request.contextPath}/assets/css/techshop-modern.css" rel="stylesheet">
    </head>
    <body class="bg-light">
        <div class="d-flex bg-light" style="min-height: 100vh;">
            <jsp:include page="/inc/admin-sidebar.jsp">
                <jsp:param name="active" value="products" />
            </jsp:include>

            <div class="flex-grow-1 d-flex flex-column">
                <jsp:include page="/inc/admin-topbar.jsp">
                    <jsp:param name="title" value="Quản lý sản phẩm" />
                </jsp:include>

                <main id="adminContent" class="p-4" data-title="Quản lý sản phẩm">
                    <c:if test="${not empty param.saved or param.msg == 'saved'}">
                        <div class="alert alert-dark rounded-3 small mb-3">Đã lưu thông tin sản phẩm thành công.</div>
                    </c:if>
                    <c:if test="${param.msg == 'updated'}">
                        <div class="alert alert-dark rounded-3 small mb-3">Đã cập nhật trạng thái hiển thị sản phẩm.</div>
                    </c:if>
                    <c:if test="${param.msg == 'deleted'}">
                        <div class="alert alert-dark rounded-3 small mb-3">Đã xóa sản phẩm thành công.</div>
                    </c:if>
                    <c:if test="${param.error == 'missing_category'}">
                        <div class="alert alert-danger rounded-3 small mb-3">Vui lòng chọn danh mục hợp lệ cho sản phẩm.</div>
                    </c:if>
                    <c:if test="${not empty error}">
                        <div class="alert alert-danger rounded-3 small mb-3">${error}</div>
                    </c:if>
                    <c:if test="${not empty sessionScope.error}">
                        <div class="alert alert-danger alert-dismissible fade show rounded-3 small mb-3" role="alert">
                            ${sessionScope.error}
                            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                        </div>
                        <c:remove var="error" scope="session" />
                    </c:if>

                    <!-- Form Thêm / Cập nhật sản phẩm -->
                    <form action="${pageContext.request.contextPath}/admin/products" method="post" enctype="multipart/form-data"
                          class="border rounded-4 bg-white p-4 mb-4">
                        <input type="hidden" name="action" value="save">
                        <input type="hidden" name="id" value="${editProduct != null ? editProduct.id : 0}">
                        <input type="hidden" name="oldImage" value="${editProduct != null ? editProduct.image : ''}">

                        <h6 class="fw-bold text-dark mb-3">
                            ${editProduct != null ? 'Cập nhật sản phẩm #' : 'Thêm linh kiện mới'}${editProduct != null ? editProduct.id : ''}
                        </h6>

                        <div class="row g-3 small">
                            <div class="col-md-3">
                                <label class="form-label fw-semibold">Mã SKU *</label>
                                <input type="text" name="sku" class="form-control form-control-sm rounded-3"
                                       value="<c:out value='${editProduct.sku}' />" placeholder="VD: CPU-I5-12400F" required>
                            </div>
                            <div class="col-md-5">
                                <label class="form-label fw-semibold">Tên sản phẩm *</label>
                                <input type="text" name="name" class="form-control form-control-sm rounded-3"
                                       value="<c:out value='${editProduct.name}' />" required>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label fw-semibold">Danh mục *</label>
                                <select name="categoryId" class="form-select form-select-sm rounded-3" required>
                                    <c:forEach items="${categories}" var="c">
                                        <option value="${c.id}" ${editProduct.id_category == c.id ? 'selected' : ''}>${c.name}</option>
                                    </c:forEach>
                                </select>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label fw-semibold">Thương hiệu</label>
                                <select name="brandId" class="form-select form-select-sm rounded-3">
                                    <option value="0">-- Không chọn --</option>
                                    <c:forEach items="${brands}" var="b">
                                        <option value="${b.id}" ${editProduct.id_brand == b.id ? 'selected' : ''}>${b.name}</option>
                                    </c:forEach>
                                </select>
                            </div>

                            <div class="col-md-3">
                                <label class="form-label fw-semibold">Giá bán (VNĐ) *</label>
                                <input type="number" name="price" min="0" step="1000" class="form-control form-control-sm rounded-3"
                                       value="${editProduct != null ? editProduct.price : ''}" required>
                            </div>
                            <div class="col-md-2">
                                <label class="form-label fw-semibold">Số lượng kho *</label>
                                <input type="number" name="quantity" min="0" class="form-control form-control-sm rounded-3"
                                       value="${editProduct != null ? editProduct.quantity : 10}" required>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label fw-semibold">Ảnh sản phẩm (JPG, PNG, WEBP, SVG)</label>
                                <input type="file" name="imageFile" accept=".jpg,.jpeg,.png,.webp,.svg" class="form-control form-control-sm rounded-3">
                            </div>
                            <div class="col-md-3 d-flex align-items-end">
                                <div class="form-check mb-1">
                                    <input class="form-check-input" type="checkbox" name="status" id="prodStatus"
                                           ${editProduct == null || editProduct.status ? 'checked' : ''}>
                                    <label class="form-check-label fw-semibold" for="prodStatus">Hiển thị bán trên web</label>
                                </div>
                            </div>

                            <div class="col-md-6">
                                <label class="form-label fw-semibold">Mô tả ngắn</label>
                                <textarea name="description" rows="2" class="form-control form-control-sm rounded-3"><c:out value="${editProduct.description}" /></textarea>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold">Thông số kỹ thuật (Mỗi thông số 1 dòng)</label>
                                <textarea name="specs" rows="2" class="form-control form-control-sm rounded-3"
                                          placeholder="Socket: LGA1700&#10;Số nhân/luồng: 6 nhân 12 luồng"><c:out value="${editProduct.specs}" /></textarea>
                            </div>

                            <div class="col-12 d-flex gap-2">
                                <button type="submit" class="btn btn-dark btn-sm rounded-pill px-4 fw-semibold">
                                    ${editProduct != null ? 'Lưu thay đổi' : 'Thêm sản phẩm'}
                                </button>
                                <c:if test="${editProduct != null}">
                                    <a href="${pageContext.request.contextPath}/admin/products" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
                                        Hủy sửa
                                    </a>
                                </c:if>
                            </div>
                        </div>
                    </form>

                    <!-- Bảng danh sách sản phẩm -->
                    <div class="border rounded-4 bg-white overflow-hidden">
                        <div class="table-responsive">
                            <table class="table align-middle mb-0 small">
                                <thead class="bg-light text-muted">
                                    <tr>
                                        <th class="ps-4 py-3">Sản phẩm</th>
                                        <th class="py-3 text-center" style="width: 170px;">Danh mục / Hãng</th>
                                        <th class="py-3" style="width: 140px;">Giá bán</th>
                                        <th class="py-3 text-center" style="width: 100px;">Tồn kho</th>
                                        <th class="py-3 text-center" style="width: 140px;">Trạng thái</th>
                                        <th class="pe-4 py-3 text-center" style="width: 240px;">Thao tác</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach items="${products}" var="p">
                                        <c:set var="imgSrc" value="${p.image != null && p.image.startsWith('uploads/') ? pageContext.request.contextPath.concat('/').concat(p.image) : pageContext.request.contextPath.concat('/assets/images/').concat(p.image)}" />
                                        <tr>
                                            <td class="ps-4 py-3">
                                                <div class="d-flex align-items-center gap-3">
                                                    <img src="${imgSrc}" onerror="this.src='https://placehold.co/60x60?text=SP'"
                                                         style="width: 44px; height: 44px; object-fit: contain;" class="border rounded p-1 bg-white">
                                                    <div>
                                                        <div class="fw-semibold text-dark"><c:out value="${p.name}" /></div>
                                                        <div class="text-muted" style="font-size: 0.75rem;">SKU: ${p.sku}</div>
                                                    </div>
                                                </div>
                                            </td>
                                            <td class="text-center">
                                                <div><c:out value="${p.category_name}" /></div>
                                                <div class="text-muted" style="font-size: 0.75rem;"><c:out value="${p.brand_name}" /></div>
                                            </td>
                                            <td class="fw-bold text-dark text-nowrap">
                                                <fmt:formatNumber value="${p.price}" type="number" groupingUsed="true" /> &#8363;
                                            </td>
                                            <td class="text-center">
                                                <span class="badge ${p.quantity <= 5 ? 'bg-warning text-dark' : 'bg-light text-dark border'} rounded-pill d-inline-block"
                                                      style="min-width: 46px;">
                                                    ${p.quantity}
                                                </span>
                                            </td>
                                            <td class="text-center">
                                                <span class="badge rounded-pill py-2 d-inline-block ${p.status ? 'bg-dark text-white' : 'bg-secondary text-white'}"
                                                      style="width: 96px;">
                                                    ${p.status ? 'Đang bán' : 'Đang ẩn'}
                                                </span>
                                            </td>
                                            <td class="pe-4 text-center text-nowrap">
                                                <div class="d-inline-flex align-items-center justify-content-center gap-2">
                                                    <a href="${pageContext.request.contextPath}/admin/products?edit=${p.id}"
                                                       class="btn btn-sm btn-outline-dark rounded-pill px-0" style="width: 64px;">
                                                        Sửa
                                                    </a>
                                                    <form action="${pageContext.request.contextPath}/admin/products" method="post" class="m-0">
                                                        <input type="hidden" name="action" value="toggle">
                                                        <input type="hidden" name="id" value="${p.id}">
                                                        <input type="hidden" name="status" value="${!p.status}">
                                                        <button type="submit" class="btn btn-sm btn-outline-secondary rounded-pill px-0" style="width: 64px;">
                                                            ${p.status ? 'Ẩn' : 'Hiện'}
                                                        </button>
                                                    </form>
                                                    <form action="${pageContext.request.contextPath}/admin/products" method="post" class="m-0"
                                                          onsubmit="return confirm('Bạn có chắc muốn xóa sản phẩm này?');">
                                                        <input type="hidden" name="action" value="delete">
                                                        <input type="hidden" name="id" value="${p.id}">
                                                        <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-0" style="width: 64px;">
                                                            Xóa
                                                        </button>
                                                    </form>
                                                </div>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </main>
            </div>
        </div>
        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html>