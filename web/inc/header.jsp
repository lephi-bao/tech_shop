<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html lang="vi">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>${not empty title ? title : 'Tech Shop'} | Linh Kiện & Gear PC</title>
        <link href="${pageContext.request.contextPath}/assets/css/bootstrap.min.css" rel="stylesheet">
        <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet">
        <link href="${pageContext.request.contextPath}/assets/css/techshop-modern.css" rel="stylesheet">
    </head>
    <body>

        <nav class="navbar navbar-expand-lg ts-navbar sticky-top">
            <div class="container gap-2 gap-lg-3">
                <a class="ts-brand" href="${pageContext.request.contextPath}/home">
                    <span class="ts-brand-badge"><i class="bi bi-cpu-fill"></i></span>
                    <span>TECH<span class="text-info">SHOP</span></span>
                </a>

                <form action="${pageContext.request.contextPath}/products" method="get" class="flex-grow-1 mx-lg-3 ts-nav-search">
                    <div class="ts-search-box d-flex align-items-center">
                        <i class="bi bi-search text-secondary me-2"></i>
                        <input type="text" name="q" value="${param.q}" placeholder="Tìm CPU, VGA RTX, RAM DDR5, Mainboard, mã SKU...">
                        <button type="submit" class="btn btn-primary btn-sm rounded-pill px-3 fw-semibold">Tìm</button>
                    </div>
                </form>

                <div class="d-flex align-items-center gap-2">
                    <!-- Nút Trang chủ -->
                    <c:set var="reqUri" value="${pageContext.request.requestURI}" />
                    <c:set var="isHome" value="${fn:endsWith(reqUri, '/home') || fn:endsWith(reqUri, '/home.jsp') || reqUri == pageContext.request.contextPath.concat('/')}" />
                    <a href="${pageContext.request.contextPath}/home"
                       class="btn ${isHome ? 'btn-info text-dark' : 'btn-outline-light'} btn-sm rounded-pill px-3 d-inline-flex align-items-center gap-1 fw-semibold text-nowrap">
                        <i class="bi bi-house-door${isHome ? '-fill' : ' text-info'}"></i>
                        <span class="d-none d-xl-inline">Trang chủ</span>
                    </a>

                    <!-- Dropdown Danh mục linh kiện -->
                    <div class="dropdown">
                        <button class="btn btn-outline-light btn-sm rounded-pill px-3 dropdown-toggle d-inline-flex align-items-center gap-1 fw-semibold text-nowrap"
                                type="button"
                                data-bs-toggle="dropdown"
                                aria-expanded="false">
                            <i class="bi bi-grid-3x3-gap text-info"></i>
                            <span class="d-none d-md-inline">Danh mục</span>
                        </button>
                        <ul class="dropdown-menu shadow-lg border-0 rounded-3 mt-2 ts-cat-dropdown">
                            <li>
                                <a class="dropdown-item py-2 fw-semibold d-flex align-items-center justify-content-between ${empty param.category && empty id_category ? 'active' : ''}"
                                   href="${pageContext.request.contextPath}/products">
                                    <span><i class="bi bi-grid-fill me-2 text-primary"></i>Tất cả linh kiện</span>
                                    <i class="bi bi-arrow-right-short"></i>
                                </a>
                            </li>
                            <li><hr class="dropdown-divider my-1"></li>
                            <c:forEach var="cat" items="${not empty categories ? categories : lstcategory}">
                                <li>
                                    <a class="dropdown-item py-2 d-flex align-items-center justify-content-between ${(param.category == cat.id || id_category == cat.id) ? 'active' : ''}"
                                       href="${pageContext.request.contextPath}/products?category=${cat.id}">
                                        <span><i class="bi bi-cpu me-2 text-info"></i>${cat.name}</span>
                                    </a>
                                </li>
                            </c:forEach>
                        </ul>
                    </div>

                    <a href="${pageContext.request.contextPath}/cart" class="btn btn-dark border-secondary position-relative rounded-pill px-3 text-nowrap">
                        <i class="bi bi-bag-check fs-6"></i>
                        <span class="ms-1 d-none d-sm-inline">Giỏ hàng</span>
                        <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-info text-dark fw-bold">
                            ${not empty sessionScope.cartCount ? sessionScope.cartCount : 0}
                        </span>
                    </a>

                    <c:choose>
                        <c:when test="${not empty sessionScope.user}">
                            <div class="dropdown">
                                <button class="btn btn-primary rounded-pill px-3 dropdown-toggle fw-semibold text-nowrap" type="button" data-bs-toggle="dropdown">
                                    <i class="bi bi-person-circle me-1"></i> ${sessionScope.user.name}
                                </button>

                                <ul class="dropdown-menu dropdown-menu-end shadow border-0 rounded-3 mt-2">
                                    <c:if test="${sessionScope.user.role == 'admin'}">
                                        <li>
                                            <a class="dropdown-item py-2 fw-semibold text-primary" href="${pageContext.request.contextPath}/admin/dashboard">
                                                <i class="bi bi-speedometer2 me-2"></i>Quay lại trang quản trị
                                            </a>
                                        </li>
                                        <li><hr class="dropdown-divider"></li>
                                        <li><a class="dropdown-item py-2 text-danger" href="${pageContext.request.contextPath}/logout"><i class="bi bi-box-arrow-right me-2"></i>Đăng xuất</a></li>
                                    </c:if>
                                    <c:if test="${sessionScope.user.role == 'customer'}">
                                        <li><a class="dropdown-item py-2" href="${pageContext.request.contextPath}/profile"><i class="bi bi-person-vcard me-2 text-primary"></i>Hồ sơ cá nhân</a></li>
                                        <li><a class="dropdown-item py-2" href="${pageContext.request.contextPath}/orders"><i class="bi bi-receipt-cutoff me-2 text-success"></i>Đơn hàng của tôi</a></li>
                                        <li><hr class="dropdown-divider"></li>
                                        <li><a class="dropdown-item py-2 text-danger" href="${pageContext.request.contextPath}/logout"><i class="bi bi-box-arrow-right me-2"></i>Đăng xuất</a></li>
                                    </c:if>
                                </ul>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <a href="${pageContext.request.contextPath}/login" class="btn btn-outline-info btn-sm rounded-pill px-3 fw-semibold text-nowrap">Đăng nhập</a>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </nav>