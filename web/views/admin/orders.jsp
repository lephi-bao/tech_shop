<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Quản lý đơn hàng | Tech Shop</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
    <link href="${pageContext.request.contextPath}/assets/css/techshop-modern.css" rel="stylesheet">
</head>
<body class="bg-light">

<div class="ts-admin-wrapper">
    <jsp:include page="/inc/admin-sidebar.jsp">
        <jsp:param name="active" value="orders" />
    </jsp:include>

    <div class="flex-grow-1 d-flex flex-column">
        <jsp:include page="/inc/admin-topbar.jsp">
            <jsp:param name="title" value="Quản lý đơn hàng" />
            <jsp:param name="subtitle" value="Xác nhận thanh toán, cập nhật vận chuyển và quản lý trạng thái đơn" />
        </jsp:include>

        <main id="adminContent" class="p-4">
            <c:if test="${not empty param.updated}">
                <div class="alert alert-dark alert-dismissible fade show rounded-3 small mb-4" role="alert">
                    Đã cập nhật trạng thái đơn hàng thành công.
                    <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                </div>
            </c:if>

            <div class="border rounded-4 bg-white overflow-hidden">
                <div class="table-responsive">
                    <table class="table align-middle mb-0 small">
                        <thead class="bg-light text-muted">
                            <tr>
                                <th class="ps-4 py-3">Mã đơn</th>
                                <th class="py-3">Khách nhận</th>
                                <th class="py-3">Sản phẩm đặt</th>
                                <th class="py-3">Tổng tiền</th>
                                <th class="pe-4 py-3">Thanh toán &amp; Xử lý</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:choose>
                                <c:when test="${empty orders}">
                                    <tr>
                                        <td colspan="5" class="text-center text-muted py-5">Chưa có đơn hàng nào từ khách hàng.</td>
                                    </tr>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach items="${orders}" var="o">
                                        <tr>
                                            <td class="ps-4 py-3 fw-bold text-dark text-nowrap">
                                                #${o.id}
                                                <div class="text-muted fw-normal ts-admin-subtext">
                                                    <fmt:formatDate value="${o.created_at}" pattern="dd/MM/yyyy HH:mm" />
                                                </div>
                                            </td>
                                            <td>
                                                <div class="fw-semibold text-dark"><c:out value="${o.receiver_name}" /></div>
                                                <div class="text-muted">${o.phone}</div>
                                                <div class="text-muted ts-admin-address"><c:out value="${o.address}" /></div>
                                            </td>
                                            <td>
                                                <c:forEach items="${o.details}" var="d">
                                                    <div>
                                                        <span class="text-dark fw-medium"><c:out value="${d.product_name}" /></span>
                                                        <span class="text-muted">&times; ${d.quantity}</span>
                                                    </div>
                                                </c:forEach>
                                            </td>
                                            <td class="fw-bold text-dark text-nowrap">
                                                <fmt:formatNumber value="${o.total}" type="number" groupingUsed="true" /> &#8363;
                                                <div><span class="badge bg-light text-dark border fw-normal">${o.payment_method}</span></div>
                                            </td>
                                            <td class="pe-4">
                                                <form action="${pageContext.request.contextPath}/admin/orders" method="post" class="d-flex flex-column gap-2 m-0 ts-admin-order-form">
                                                    <input type="hidden" name="orderId" value="${o.id}">
                                                    <select name="paymentStatus" class="form-select form-select-sm rounded-3">
                                                        <option value="UNPAID" ${o.payment_status == 'UNPAID' ? 'selected' : ''}>Chưa thanh toán</option>
                                                        <option value="PENDING_VERIFY" ${o.payment_status == 'PENDING_VERIFY' ? 'selected' : ''}>Chờ xác nhận CK</option>
                                                        <option value="PAID" ${o.payment_status == 'PAID' ? 'selected' : ''}>Đã thanh toán</option>
                                                    </select>
                                                    <select name="status" class="form-select form-select-sm rounded-3">
                                                        <option value="PENDING" ${o.status == 'PENDING' ? 'selected' : ''}>Chờ xác nhận</option>
                                                        <option value="CONFIRMED" ${o.status == 'CONFIRMED' ? 'selected' : ''}>Đã xác nhận</option>
                                                        <option value="SHIPPING" ${o.status == 'SHIPPING' ? 'selected' : ''}>Đang giao hàng</option>
                                                        <option value="COMPLETED" ${o.status == 'COMPLETED' ? 'selected' : ''}>Hoàn thành</option>
                                                        <option value="CANCELLED" ${o.status == 'CANCELLED' ? 'selected' : ''}>Đã hủy (Hoàn kho)</option>
                                                    </select>
                                                    <button type="submit" class="btn btn-sm btn-dark rounded-pill px-3 fw-semibold">Cập nhật</button>
                                                </form>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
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