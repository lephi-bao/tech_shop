package controller;

import data.utils.AIUtils;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet(name = "ChatAiServlet", urlPatterns = {"/ai-chat"})
public class ChatAIServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/plain; charset=UTF-8");

        String prompt = request.getParameter("message");
        if (prompt == null || prompt.isBlank()) {
            response.getWriter().write("Vui lòng nhập câu hỏi hoặc ngân sách build PC bạn mong muốn.");
            return;
        }

        if (prompt.length() > 1000) {
            prompt = prompt.substring(0, 1000);
        }

        String reply = AIUtils.askHardwareAssistant(prompt.trim());
        response.getWriter().write(reply);
    }
}
