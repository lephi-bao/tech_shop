<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<section class="container my-4">
    <c:set var="isLoggedIn" value="${not empty sessionScope.user}" />
    <c:set var="pSize" value="${not empty pageSize ? pageSize : 8}" />
    <c:set var="cPage" value="${not empty currentPage ? currentPage : 1}" />
    <c:set var="startIdx" value="${(cPage - 1) * pSize}" />
    <c:set var="endIdx" value="${startIdx + pSize - 1}" />
    <c:set var="guestCount" value="0" />
    <c:set var="hasMoreForGuest" value="false" />

    <div class="row g-4">
        <c:forEach var="item" items="${lstProduct}" varStatus="loop">
            <c:if test="${empty id_category || item.id_category == id_category}">
                <c:choose>
                    <%-- Đã đăng nhập: hiển thị đầy đủ theo danh mục / phân trang --%>
                    <c:when test="${isLoggedIn}">
                        <c:if test="${not empty id_category || (loop.index >= startIdx && loop.index <= endIdx)}">
                            <div class="col-12 col-sm-6 col-lg-3">
                                <c:set var="p" value="${item}" scope="request" />
                                <jsp:include page="/inc/product-card.jsp" />
                            </div>
                        </c:if>
                    </c:when>

                    <%-- Chưa đăng nhập: chỉ hiển thị tối đa 10 sản phẩm --%>
                    <c:otherwise>
                        <c:choose>
                            <c:when test="${guestCount < 8}">
                                <div class="col-12 col-sm-6 col-lg-3">
                                    <c:set var="p" value="${item}" scope="request" />
                                    <jsp:include page="/inc/product-card.jsp" />
                                </div>
                                <c:set var="guestCount" value="${guestCount + 1}" />
                            </c:when>
                            <c:otherwise>
                                <c:set var="hasMoreForGuest" value="true" />
                            </c:otherwise>
                        </c:choose>
                    </c:otherwise>
                </c:choose>
            </c:if>
        </c:forEach>
    </div>

    <%-- Phân trang khi đã đăng nhập / Thông báo mở khóa khi chưa đăng nhập --%>
    <c:choose>
        <c:when test="${isLoggedIn}">
            <c:if test="${empty id_category && totalPages > 1}">
                <nav class="mt-4 d-flex justify-content-center">
                    <ul class="pagination pagination-sm gap-1">
                        <c:forEach begin="1" end="${totalPages}" var="i">
                            <li class="page-item ${i == cPage ? 'active' : ''}">
                                <a class="page-link rounded-3 fw-semibold" href="${pageContext.request.contextPath}/home?page=${i}">${i}</a>
                            </li>
                        </c:forEach>
                    </ul>
                </nav>
            </c:if>
        </c:when>
    </c:choose>
</section>