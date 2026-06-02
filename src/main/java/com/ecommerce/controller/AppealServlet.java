package com.ecommerce.controller;

import com.ecommerce.dao.AppealDAO;
import com.ecommerce.model.Appeal;
import com.ecommerce.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet("/appeal")
public class AppealServlet extends HttpServlet {
    
    private AppealDAO appealDAO = new AppealDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 设置请求和响应编码
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        // 检查用户是否已登录且账户被冻结
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        if (user.getStatus() == 1) {
            // 如果账户未被冻结，重定向到主页
            response.sendRedirect(request.getContextPath() + "/products");
            return;
        }
        
        // 检查用户是否已经有未处理的申诉
        if (appealDAO.hasPendingAppeal(user.getId())) {
            request.setAttribute("errorMessage", "您已提交申诉，请耐心等待管理员处理，无需重复提交");
        }
        
        request.getRequestDispatcher("/appeal.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 设置请求和响应编码
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        // 检查用户是否已登录且账户被冻结
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        if (user.getStatus() == 1) {
            // 如果账户未被冻结，重定向到主页
            response.sendRedirect(request.getContextPath() + "/products");
            return;
        }
        
        // 检查用户是否已经有未处理的申诉
        if (appealDAO.hasPendingAppeal(user.getId())) {
            request.setAttribute("errorMessage", "您已提交申诉，请耐心等待管理员处理，无需重复提交");
            request.getRequestDispatcher("/appeal.jsp").forward(request, response);
            return;
        }
        
        String appealReason = request.getParameter("appealReason");
        
        if (appealReason == null || appealReason.trim().isEmpty()) {
            request.setAttribute("errorMessage", "申诉原因不能为空");
            request.getRequestDispatcher("/appeal.jsp").forward(request, response);
            return;
        }
        
        // 创建申诉对象
        Appeal appeal = new Appeal();
        appeal.setUserId(user.getId());
        appeal.setReason(appealReason);
        
        // 保存申诉信息到数据库
        boolean success = appealDAO.createAppeal(appeal);
        
        if (success) {
            // 申诉提交成功，清除用户会话，使其回到未登录状态
            session.removeAttribute("user");
            session.invalidate();
            // 重定向到首页并附带成功消息参数
            String message = URLEncoder.encode("申诉已提交成功，请耐心等待管理员审核解冻", StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/products?appealSuccess=" + message);
            return;
        } else {
            String errorMessage = URLEncoder.encode("申诉提交失败，请稍后重试", StandardCharsets.UTF_8.toString());
            request.setAttribute("errorMessage", errorMessage);
        }
        
        request.getRequestDispatcher("/appeal.jsp").forward(request, response);
    }
}