<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý thương hiệu | Tech Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/techshop-modern.css" rel="stylesheet">
</head>
<body class="bg-light">

<div class="ts-admin-wrapper">
    <jsp:include page="/inc/admin-sidebar.jsp">
        <jsp:param name="active" value="brands" />
    </jsp:include>

    <div class="flex-grow-1 d-flex flex-column">
        <jsp:include page="/inc/admin-topbar.jsp">
            <jsp:param name="title" value="Quản lý thương hiệu" />
            <jsp:param name="subtitle" value="Quản lý các hãng sản xuất phần cứng (Intel, AMD, ASUS, MSI...)" />
        </jsp:include>

        <main id="adminContent" class="p-4">
            <c:if test="${not empty param.saved}">
                <div class="alert alert-dark rounded-3 small mb-3">Đã cập nhật thương hiệu thành công.</div>
            </c:if>
            <c:if test="${not empty sessionScope.error}">
                <div class="alert alert-danger alert-dismissible fade show rounded-3 small mb-3" role="alert">
                    ${sessionScope.error}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
                <c:remove var="error" scope="session" />
            </c:if>

            <form action="${pageContext.request.contextPath}/admin/brands" method="post"
                  class="border rounded-4 bg-white p-3 mb-4 d-flex flex-wrap gap-3 align-items-center">
                <input type="hidden" name="action" value="${editBrand != null ? 'update' : 'add'}">
                <c:if test="${editBrand != null}">
                    <input type="hidden" name="id" value="${editBrand.id}">
                </c:if>
                <input type="text" name="name" value="<c:out value='${editBrand.name}' />"
                       class="form-control form-control-sm rounded-3 ts-admin-name-input"
                       placeholder="Nhập tên hãng (Intel, AMD, ASUS...)..." required>
                <div class="form-check mb-0 small">
                    <input class="form-check-input" type="checkbox" name="status" value="1" id="brandStatus"
                           ${editBrand == null || editBrand.status ? 'checked' : ''}>
                    <label class="form-check-label fw-medium" for="brandStatus">Hiển thị</label>
                </div>
                <button type="submit" class="btn btn-dark btn-sm rounded-pill px-4 fw-semibold">
                    ${editBrand != null ? 'Cập nhật thương hiệu' : 'Thêm thương hiệu'}
                </button>
                <c:if test="${editBrand != null}">
                    <a href="${pageContext.request.contextPath}/admin/brands" class="btn btn-outline-secondary btn-sm rounded-pill px-3">Hủy</a>
                </c:if>
            </form>

            <div class="border rounded-4 bg-white overflow-hidden">
                <table class="table align-middle mb-0 small">
                    <thead class="bg-light text-muted">
                        <tr>
                            <th class="ps-4 py-3">Tên thương hiệu</th>
                            <th class="py-3 ts-col-150">Trạng thái</th>
                            <th class="pe-4 py-3 text-end ts-col-260">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${brands}" var="b">
                            <tr>
                                <td class="fw-medium text-dark ps-4"><c:out value="${b.name}" /></td>
                                <td>
                                    <span class="badge rounded-pill ${b.status ? 'bg-dark text-white' : 'bg-secondary text-white'}">
                                        ${b.status ? 'Hoạt động' : 'Đang ẩn'}
                                    </span>
                                </td>
                                <td class="pe-4 text-end">
                                    <a href="${pageContext.request.contextPath}/admin/brands?edit=${b.id}"
                                       class="btn btn-sm btn-outline-dark rounded-pill px-3 me-1">Sửa</a>
                                    <form action="${pageContext.request.contextPath}/admin/brands" method="post" class="d-inline m-0">
                                        <input type="hidden" name="action" value="toggle">
                                        <input type="hidden" name="id" value="${b.id}">
                                        <input type="hidden" name="status" value="${!b.status}">
                                        <button type="submit" class="btn btn-sm btn-outline-secondary rounded-pill px-3">
                                            ${b.status ? 'Ẩn' : 'Hiện'}
                                        </button>
                                    </form>
                                    <form action="${pageContext.request.contextPath}/admin/brands" method="post" class="d-inline m-0"
                                          onsubmit="return confirm('Bạn có chắc muốn xóa thương hiệu này?');">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="id" value="${b.id}">
                                        <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-3 ms-1">
                                            Xóa
                                        </button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </main>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>