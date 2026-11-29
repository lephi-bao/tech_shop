<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Admin Dashboard | Tech Shop</title>
        <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
        <link href="${pageContext.request.contextPath}/assets/css/techshop-modern.css" rel="stylesheet">
    </head>
    <body>

        <div class="ts-admin-wrapper">
            <aside class="ts-admin-sidebar d-flex flex-column">
                <a class="ts-brand mb-4 px-2" href="${pageContext.request.contextPath}/admin/dashboard">
                    <span class="ts-brand-badge"><i class="bi bi-cpu-fill"></i></span>
                    <span>TECH<span class="text-info">ADMIN</span></span>
                </a>

                <nav class="ts-admin-nav flex-grow-1">
                    <a href="${pageContext.request.contextPath}/admin/dashboard" class="active"><i class="bi bi-speedometer2"></i> Tổng quan</a>
                    <a href="${pageContext.request.contextPath}/admin/orders"><i class="bi bi-receipt"></i> Đơn hàng</a>
                    <a href="${pageContext.request.contextPath}/admin/products"><i class="bi bi-pc-display"></i> Sản phẩm</a>
                    <a href="${pageContext.request.contextPath}/admin/categories"><i class="bi bi-tags"></i> Danh mục</a>
                    <a href="${pageContext.request.contextPath}/admin/brands"><i class="bi bi-award"></i> Thương hiệu</a>
                    <a href="${pageContext.request.contextPath}/admin/users"><i class="bi bi-people"></i> Người dùng</a>
                </nav>

                <div class="pt-3 border-top border-secondary border-opacity-25 d-flex flex-column gap-2">
                    <a href="${pageContext.request.contextPath}/home" class="btn btn-outline-info btn-sm w-100 rounded-pill fw-semibold">
                        <i class="bi bi-shop me-1"></i> Trang chủ cửa hàng
                    </a>
                    <a href="${pageContext.request.contextPath}/logout" class="btn btn-outline-danger btn-sm w-100 rounded-pill">
                        <i class="bi bi-box-arrow-left me-1"></i> Đăng xuất
                    </a>
                </div>
            </aside>

            <main class="flex-grow-1 p-4">
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <div>
                        <h3 class="fw-bold mb-0">Bảng điều khiển hệ thống</h3>
                        <p class="text-muted small mb-0">Theo dõi doanh thu, tiến độ đơn hàng và cảnh báo tồn kho linh kiện</p>
                    </div>
                    <c:if test="${param.restocked == '1'}">
                        <div class="alert alert-success py-2 px-3 mb-0 rounded-pill small fw-semibold">
                            <i class="bi bi-check-circle-fill me-1"></i> Đã nhập thêm tồn kho thành công!
                        </div>
                    </c:if>
                </div>

                <!-- KPI Cards -->
                <div class="row g-3 mb-4">
                    <div class="col-sm-6 col-xl-3">
                        <div class="ts-kpi-card">
                            <div class="text-muted small fw-semibold mb-1">Doanh thu đã thanh toán</div>
                            <div class="fs-4 fw-bold text-primary font-mono">
                                <fmt:formatNumber value="${totalRevenue}" type="number" groupingUsed="true"/>₫
                            </div>
                            <div class="small text-success mt-1"><i class="bi bi-check2-circle me-1"></i>${completedOrders} đơn hoàn tất</div>
                        </div>
                    </div>
                    <div class="col-sm-6 col-xl-3">
                        <div class="ts-kpi-card">
                            <div class="text-muted small fw-semibold mb-1">Tổng đơn hàng</div>
                            <div class="fs-4 fw-bold font-mono">${totalOrders}</div>
                            <div class="small text-warning mt-1"><i class="bi bi-hourglass-split me-1"></i>${pendingOrders} chờ xử lý &bull; ${shippingOrders} đang giao</div>
                        </div>
                    </div>
                    <div class="col-sm-6 col-xl-3">
                        <div class="ts-kpi-card">
                            <div class="text-muted small fw-semibold mb-1">Tổng mã sản phẩm</div>
                            <div class="fs-4 fw-bold font-mono">${totalProducts}</div>
                            <div class="small text-danger mt-1"><i class="bi bi-exclamation-triangle me-1"></i>${lowStockProducts.size()} mã sắp hết hàng</div>
                        </div>
                    </div>
                    <div class="col-sm-6 col-xl-3">
                        <div class="ts-kpi-card">
                            <div class="text-muted small fw-semibold mb-1">Tài khoản khách hàng</div>
                            <div class="fs-4 fw-bold font-mono">${totalUsers}</div>
                            <div class="small text-muted mt-1">Hệ thống hoạt động ổn định</div>
                        </div>
                    </div>
                </div>

                <div class="row g-4">
                    <!-- Cảnh báo sắp hết hàng + Form nhập nhanh (/admin/products?action=restock) -->
                    <div class="col-lg-5">
                        <div class="ts-filter-card h-100">
                            <h6 class="fw-bold mb-3 text-danger"><i class="bi bi-box-seam me-2"></i>Cảnh báo tồn kho thấp (&le; 10)</h6>
                            <div class="table-responsive">
                                <table class="table table-sm align-middle mb-0">
                                    <thead class="table-light small">
                                        <tr>
                                            <th>Linh kiện</th>
                                            <th class="text-center">Tồn</th>
                                            <th class="text-end">Nhập kho</th>
                                        </tr>
                                    </thead>
                                    <tbody class="small">
                                        <c:forEach var="lp" items="${lowStockProducts}">
                                            <tr>
                                                <td>
                                                    <div class="fw-semibold text-truncate" style="max-width: 170px;">${lp.name}</div>
                                                    <span class="font-mono text-muted" style="font-size: 0.72rem;">${lp.sku}</span>
                                                </td>
                                                <td class="text-center">
                                                    <span class="badge ${lp.quantity == 0 ? 'bg-danger' : 'bg-warning text-dark'}">${lp.quantity}</span>
                                                </td>
                                                <td class="text-end">
                                                    <form action="${pageContext.request.contextPath}/admin/products" method="post" class="d-inline-flex gap-1">
                                                        <input type="hidden" name="action" value="restock">
                                                        <input type="hidden" name="id" value="${lp.id}">
                                                        <input type="number" name="amount" value="10" min="1" class="form-control form-control-sm" style="width: 62px;">
                                                        <button type="submit" class="btn btn-primary btn-sm">+Nhập</button>
                                                    </form>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                        <c:if test="${empty lowStockProducts}">
                                            <tr><td colspan="3" class="text-center text-muted py-3">Tất cả sản phẩm đều đủ tồn kho.</td></tr>
                                        </c:if>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>

                    <!-- Đơn hàng gần đây -->
                    <div class="col-lg-7">
                        <div class="ts-filter-card h-100">
                            <div class="d-flex justify-content-between align-items-center mb-3">
                                <h6 class="fw-bold mb-0"><i class="bi bi-clock-history me-2 text-primary"></i>5 đơn hàng mới nhất</h6>
                                <a href="${pageContext.request.contextPath}/admin/orders" class="btn btn-outline-primary btn-sm rounded-pill">Xem tất cả</a>
                            </div>
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0 small">
                                    <thead class="table-light">
                                        <tr>
                                            <th>Mã</th>
                                            <th>Khách nhận</th>
                                            <th>Tổng tiền</th>
                                            <th>Thanh toán</th>
                                            <th>Trạng thái</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="o" items="${recentOrders}">
                                            <tr>
                                                <td class="font-mono fw-bold">#${o.id}</td>
                                                <td>
                                                    <div class="fw-semibold">${o.receiver_name}</div>
                                                    <div class="text-muted ts-admin-subtext">${o.phone}</div>
                                                </td>
                                                <td class="font-mono fw-bold text-primary text-nowrap">
                                                    <fmt:formatNumber value="${o.total}" type="number" groupingUsed="true"/>₫
                                                </td>
                                                <td>
                                                    <div class="d-flex flex-wrap gap-1">
                                                        <%-- Phương thức thanh toán --%>
                                                        <span class="badge bg-light text-dark border">
                                                            <c:choose>
                                                                <c:when test="${o.payment_method == 'QR' || o.payment_method == 'VIETQR'}">VietQR</c:when>
                                                                <c:when test="${o.payment_method == 'COD'}">Tiền mặt (COD)</c:when>
                                                                <c:otherwise>${o.payment_method}</c:otherwise>
                                                            </c:choose>
                                                        </span>

                                                        <%-- Trạng thái thanh toán --%>
                                                        <c:choose>
                                                            <c:when test="${o.payment_status == 'PAID'}">
                                                                <span class="badge bg-success-subtle text-success border border-success-subtle">Đã thanh toán</span>
                                                            </c:when>
                                                            <c:when test="${o.payment_status == 'PENDING_VERIFY'}">
                                                                <span class="badge bg-warning-subtle text-warning-emphasis border border-warning-subtle">Chờ xác nhận CK</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge bg-secondary-subtle text-secondary border border-secondary-subtle">Chưa thanh toán</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </div>
                                                </td>
                                                <td class="text-nowrap">
                                                    <%-- Trạng thái đơn hàng --%>
                                                    <c:choose>
                                                        <c:when test="${o.status == 'PENDING'}">
                                                            <span class="badge bg-warning-subtle text-warning-emphasis border border-warning-subtle">Chờ xác nhận</span>
                                                        </c:when>
                                                        <c:when test="${o.status == 'CONFIRMED'}">
                                                            <span class="badge bg-info-subtle text-info-emphasis border border-info-subtle">Đã xác nhận</span>
                                                        </c:when>
                                                        <c:when test="${o.status == 'SHIPPING'}">
                                                            <span class="badge bg-primary-subtle text-primary border border-primary-subtle">Đang giao hàng</span>
                                                        </c:when>
                                                        <c:when test="${o.status == 'COMPLETED'}">
                                                            <span class="badge bg-success-subtle text-success border border-success-subtle">Hoàn thành</span>
                                                        </c:when>
                                                        <c:when test="${o.status == 'CANCELLED'}">
                                                            <span class="badge bg-danger-subtle text-danger border border-danger-subtle">Đã hủy</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge bg-light text-dark border">${o.status}</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            </main>
        </div>

        <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    </body>
</html>