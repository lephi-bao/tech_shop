<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<button type="button" class="ts-ai-fab" id="tsAiToggle">
    <i class="bi bi-robot fs-5"></i>
    <span>Trợ lý AI</span>
</button>

<div class="ts-ai-panel" id="tsAiPanel">
    <div class="p-3 bg-dark text-white d-flex justify-content-between align-items-center">
        <div class="d-flex align-items-center gap-2">
            <i class="bi bi-cpu text-info fs-5"></i>
            <div>
                <div class="fw-bold small">Trợ lý AI</div>
                <div class="text-info" style="font-size: 0.72rem;">Đề xuất linh kiện sẵn kho & kiểm tra tương thích</div>
            </div>
        </div>
        <button type="button" class="btn-close btn-close-white btn-sm" id="tsAiClose"></button>
    </div>
    <div class="ts-ai-messages" id="tsAiMessages">
        <div class="ts-msg-bot">Xin chào! Bạn muốn build PC tầm giá bao nhiêu (ví dụ: "Build PC chơi game 15 triệu") hay cần kiểm tra tương thích linh kiện nào?</div>
    </div>
    <form id="tsAiForm" class="p-2 bg-white border-top d-flex gap-2">
        <input type="text" id="tsAiInput" class="form-control form-control-sm rounded-pill px-3"
               placeholder="Nhập ngân sách hoặc câu hỏi..." maxlength="1000" required>
        <button type="submit" class="btn btn-primary btn-sm rounded-pill px-3" id="tsAiSend">
            <i class="bi bi-send-fill"></i>
        </button>
    </form>
</div>

<script>
    (function () {
        const panel = document.getElementById('tsAiPanel');
        const toggleBtn = document.getElementById('tsAiToggle');
        const closeBtn = document.getElementById('tsAiClose');
        const form = document.getElementById('tsAiForm');
        const input = document.getElementById('tsAiInput');
        const box = document.getElementById('tsAiMessages');
        const sendBtn = document.getElementById('tsAiSend');

        toggleBtn?.addEventListener('click', () => panel.classList.toggle('open'));
        closeBtn?.addEventListener('click', () => panel.classList.remove('open'));

        form?.addEventListener('submit', async (e) => {
            e.preventDefault();
            const msg = input.value.trim();
            if (!msg) return;

            const userDiv = document.createElement('div');
            userDiv.className = 'ts-msg-user';
            userDiv.textContent = msg;
            box.appendChild(userDiv);
            input.value = '';
            sendBtn.disabled = true;

            const loadingDiv = document.createElement('div');
            loadingDiv.className = 'ts-msg-bot text-muted';
            loadingDiv.textContent = 'Đang kiểm tra kho linh kiện và tính toán cấu hình...';
            box.appendChild(loadingDiv);
            box.scrollTop = box.scrollHeight;

            try {
                const body = new URLSearchParams({ message: msg });
                const res = await fetch('${pageContext.request.contextPath}/ai-chat', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8' },
                    body: body.toString()
                });
                loadingDiv.className = 'ts-msg-bot';
                loadingDiv.textContent = await res.text();
            } catch (err) {
                loadingDiv.className = 'ts-msg-bot text-danger';
                loadingDiv.textContent = 'Lỗi kết nối tới trợ lý AI. Vui lòng thử lại.';
            } finally {
                sendBtn.disabled = false;
                box.scrollTop = box.scrollHeight;
            }
        });
    })();
</script>