<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>


<footer class="bg-dark text-light mt-5 pt-5 pb-4 border-top border-secondary border-opacity-25">
    <div class="container">
        <div class="row g-4">
            <div class="col-lg-5">
                <div class="ts-brand mb-3">
                    <span class="ts-brand-badge"><i class="bi bi-cpu-fill"></i></span>
                    <span>TECH<span class="text-info">SHOP</span></span>
                </div>
                <p class="text-secondary small mb-3">
                    Hệ thống phân phối linh kiện PC chính hãng: CPU, Mainboard, VGA, RAM, SSD, Nguồn & Tản nhiệt.
                    Hỗ trợ tư vấn cấu hình tương thích chuẩn xác bằng trợ lý AI.
                </p>
                <div class="d-flex gap-3 small text-secondary">
                    <span><i class="bi bi-shield-check text-info me-1"></i>Bảo hành chính hãng</span>
                </div>
            </div>
            <div class="col-6 col-lg-3">
                <h6 class="fw-bold text-white mb-3">Danh mục nhanh</h6>
                <ul class="list-unstyled small d-flex flex-column gap-2">
                    <li><a href="${pageContext.request.contextPath}/products?sort=newest" class="text-secondary text-decoration-none">Hàng mới về</a></li>
                    <li><a href="${pageContext.request.contextPath}/products?inStock=1" class="text-secondary text-decoration-none">Sẵn hàng tại kho</a></li>
                    <li><a href="${pageContext.request.contextPath}/orders" class="text-secondary text-decoration-none">Tra cứu đơn hàng</a></li>
                </ul>
            </div>
            <div class="col-6 col-lg-4">
                <h6 class="fw-bold text-white mb-3">Hỗ trợ kỹ thuật & Build PC</h6>
                <p class="text-secondary small mb-2">Nhấn nút <strong>Trợ lý AI</strong> ở góc phải màn hình để gợi ý cấu hình theo ngân sách.</p>
                <span class="badge bg-primary bg-opacity-25 text-info border border-info border-opacity-25">Hotline: 1900 6868</span>
            </div>
        </div>
        <hr class="border-secondary border-opacity-25 my-4">
        <div class="d-flex justify-content-between align-items-center small text-secondary">
            <span>&copy; 2026 Tech Shop. All rights reserved.</span>
            <span class="font-mono">Jakarta EE &bull; MySQL &bull; Gemini AI</span>
        </div>
    </div>
</footer>

<jsp:include page="/inc/ai-chat.jsp" />

<script src="${pageContext.request.contextPath}/assets/js/bootstrap.bundle.min.js"></script>
</body>
</html>