<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<div class="container mt-4">
    <section class="ts-hero shadow-sm">
        <div class="row align-items-center g-4">
            <div class="col-lg-7">
                <span class="ts-hero-tag mb-3"><i class="bi bi-lightning-charge-fill"></i> PC Hardware & Custom Rig 2026</span>
                <h1 class="display-6 mb-3" style="font-weight: 800;">
                    Nâng cấp hiệu năng tối đa với linh kiện chính hãng
                </h1>
                <p class="text-light opacity-75 mb-4">
                    Đầy đủ CPU thế hệ mới, Card đồ họa hiệu năng cao, RAM tốc độ lớn và nguồn chuẩn 80 Plus.
                    Kiểm tra tương thích tự động bằng trợ lý AI ngay trên trang.
                </p>
                <div class="d-flex flex-wrap gap-2">
                    <button type="button" onclick="document.getElementById('tsAiPanel').classList.add('open')"
                            class="btn btn-outline-info rounded-pill px-4 py-2 fw-semibold">
                        <i class="bi bi-robot me-1"></i> Nhờ AI tư vấn cấu hình
                    </button>
                </div>
            </div>
            <div class="col-lg-5">
                <div class="row g-3">
                    <div class="col-6">
                        <div class="p-3 rounded-4 border border-white border-opacity-10 bg-white bg-opacity-10">
                            <div class="text-info fw-bold fs-4 font-mono">${fn:length(lstProduct)}+</div>
                            <div class="small text-light opacity-75">Mã linh kiện sẵn sàng</div>
                        </div>
                    </div>
                    <div class="col-6">
                        <div class="p-3 rounded-4 border border-white border-opacity-10 bg-white bg-opacity-10">
                            <div class="text-info fw-bold fs-4 font-mono">${fn:length(lstcategory)}</div>
                            <div class="small text-light opacity-75">Nhóm phần cứng</div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </section>
</div>