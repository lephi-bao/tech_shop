<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý tài khoản | Tech Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/techshop-modern.css" rel="stylesheet">
</head>
<body class="bg-light">

<div class="ts-admin-wrapper">
    <jsp:include page="/inc/admin-sidebar.jsp">
        <jsp:param name="active" value="users" />
    </jsp:include>

    <div class="flex-grow-1 d-flex flex-column">
        <jsp:include page="/inc/admin-topbar.jsp">
            <jsp:param name="title" value="Quản lý tài khoản" />
            <jsp:param name="subtitle" value="Kiểm soát quyền truy cập và khóa/mở khóa tài khoản khách hàng" />
        </jsp:include>

        <main id="adminContent" class="p-4">
            <c:if test="${not empty param.updated}">
                <div class="alert alert-dark alert-dismissible fade show rounded-3 small mb-4" role="alert">
                    Đã cập nhật trạng thái tài khoản thành công.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <div class="border rounded-4 bg-white overflow-hidden">
                <div class="table-responsive">
                    <table class="table align-middle mb-0 small">
                        <thead class="bg-light text-muted">
                            <tr>
                                <th class="ps-4 py-3">Khách hàng</th>
                                <th class="py-3">Liên hệ</th>
                                <th class="py-3">Vai trò</th>
                                <th class="py-3">Trạng thái</th>
                                <th class="pe-4 py-3 text-end">Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach items="${users}" var="u">
                                <tr>
                                    <td class="ps-4 py-3">
                                        <div class="fw-semibold text-dark"><c:out value="${u.name}" /></div>
                                    </td>
                                    <td>
                                        <div><c:out value="${u.email}" /></div>
                                        <div class="text-muted">${u.phone}</div>
                                    </td>
                                    <td>
                                        <span class="badge ${u.role == 'admin' ? 'bg-dark text-white' : 'bg-light text-dark border'}">
                                            ${u.role}
                                        </span>
                                    </td>
                                    <td>
                                        <span class="badge rounded-pill ${u.status ? 'bg-dark text-white' : 'bg-secondary text-white'}">
                                            ${u.status ? 'Hoạt động' : 'Đã khóa'}
                                        </span>
                                    </td>
                                    <td class="pe-4 text-end">
                                        <c:if test="${u.role != 'admin'}">
                                            <form action="${pageContext.request.contextPath}/admin/users" method="post" class="m-0">
                                                <input type="hidden" name="id" value="${u.id}">
                                                <input type="hidden" name="status" value="${!u.status}">
                                                <button type="submit" class="btn btn-sm btn-outline-secondary rounded-pill px-3">
                                                    ${u.status ? 'Khóa tài khoản' : 'Mở khóa'}
                                                </button>
                                            </form>
                                        </c:if>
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