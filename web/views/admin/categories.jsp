<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý danh mục | Tech Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/techshop-modern.css" rel="stylesheet">
</head>
<body class="bg-light">

<div class="ts-admin-wrapper">
    <jsp:include page="/inc/admin-sidebar.jsp">
        <jsp:param name="active" value="categories" />
    </jsp:include>

    <div class="flex-grow-1 d-flex flex-column">
        <jsp:include page="/inc/admin-topbar.jsp">
            <jsp:param name="title" value="Quản lý danh mục" />
            <jsp:param name="subtitle" value="Phân nhóm linh kiện PC hiển thị trên thanh điều hướng và bộ lọc" />
        </jsp:include>

        <main id="adminContent" class="p-4">
            <c:if test="${not empty param.saved}">
                <div class="alert alert-dark rounded-3 small mb-3">Đã cập nhật danh mục thành công.</div>
            </c:if>
            <c:if test="${not empty sessionScope.error}">
                <div class="alert alert-danger alert-dismissible fade show rounded-3 small mb-3" role="alert">
                    ${sessionScope.error}
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
                <c:remove var="error" scope="session" />
            </c:if>

            <form action="${pageContext.request.contextPath}/admin/categories" method="post"
                  class="border rounded-4 bg-white p-3 mb-4 d-flex flex-wrap gap-3 align-items-center">
                <input type="hidden" name="action" value="${editCategory != null ? 'update' : 'add'}">
                <c:if test="${editCategory != null}">
                    <input type="hidden" name="id" value="${editCategory.id}">
                </c:if>
                <input type="text" name="name" value="<c:out value='${editCategory.name}' />"
                       class="form-control form-control-sm rounded-3 ts-admin-name-input"
                       placeholder="Nhập tên danh mục linh kiện..." required>
                <div class="form-check mb-0 small">
                    <input class="form-check-input" type="checkbox" name="status" value="1" id="catStatus"
                           ${editCategory == null || editCategory.status ? 'checked' : ''}>
                    <label class="form-check-label fw-medium" for="catStatus">Hiển thị</label>
                </div>
                <button type="submit" class="btn btn-dark btn-sm rounded-pill px-4 fw-semibold">
                    ${editCategory != null ? 'Cập nhật danh mục' : 'Thêm danh mục'}
                </button>
                <c:if test="${editCategory != null}">
                    <a href="${pageContext.request.contextPath}/admin/categories" class="btn btn-outline-secondary btn-sm rounded-pill px-3">Hủy</a>
                </c:if>
            </form>

            <div class="border rounded-4 bg-white overflow-hidden">
                <table class="table align-middle mb-0 small">
                    <thead class="bg-light text-muted">
                        <tr>
                            <th class="ps-4 py-3">Tên danh mục</th>
                            <th class="py-3 ts-col-150">Trạng thái</th>
                            <th class="pe-4 py-3 text-end ts-col-260">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${categories}" var="c">
                            <tr>
                                <td class="fw-medium text-dark ps-4"><c:out value="${c.name}" /></td>
                                <td>
                                    <span class="badge rounded-pill ${c.status ? 'bg-dark text-white' : 'bg-secondary text-white'}">
                                        ${c.status ? 'Hoạt động' : 'Đang ẩn'}
                                    </span>
                                </td>
                                <td class="pe-4 text-end">
                                    <a href="${pageContext.request.contextPath}/admin/categories?edit=${c.id}"
                                       class="btn btn-sm btn-outline-dark rounded-pill px-3 me-1">Sửa</a>
                                    <form action="${pageContext.request.contextPath}/admin/categories" method="post" class="d-inline m-0">
                                        <input type="hidden" name="action" value="toggle">
                                        <input type="hidden" name="id" value="${c.id}">
                                        <input type="hidden" name="status" value="${!c.status}">
                                        <button type="submit" class="btn btn-sm btn-outline-secondary rounded-pill px-3">
                                            ${c.status ? 'Ẩn' : 'Hiện'}
                                        </button>
                                    </form>
                                    <form action="${pageContext.request.contextPath}/admin/categories" method="post" class="d-inline m-0"
                                          onsubmit="return confirm('Bạn có chắc muốn xóa danh mục này?');">
                                        <input type="hidden" name="action" value="delete">
                                        <input type="hidden" name="id" value="${c.id}">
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