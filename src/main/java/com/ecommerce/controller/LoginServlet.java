package com.ecommerce.controller;

import com.ecommerce.dao.AppealDAO;
import com.ecommerce.dao.UserDAO;
import com.ecommerce.dao.MerchantDAO;
import com.ecommerce.model.Appeal;
import com.ecommerce.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Timestamp;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    
    private UserDAO userDAO = new UserDAO();
    private AppealDAO appealDAO = new AppealDAO();
    private MerchantDAO merchantDAO = new MerchantDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // 显示登录页面
        request.getRequestDispatcher("/login.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        
        User user = userDAO.findByUsernameAndPassword(username, password);
        
        if (user != null) {
            HttpSession session = request.getSession();
            session.setAttribute("user", user);
            
            // 检查用户状态
            if (user.getStatus() != 1) {
                // 用户被冻结，检查是否有未处理的申诉
                if (appealDAO.hasPendingAppeal(user.getId())) {
                    // 用户有未处理的申诉，设置会话属性以便在首页显示提示
                    session.setAttribute("frozenUserWithPendingAppeal", true);
                } else {
                    // 用户被冻结但没有申诉，设置会话属性以便在首页显示提示
                    session.setAttribute("frozenUserWithoutPendingAppeal", true);
                }
            }
            
            // 检查用户是否有最近处理的申诉，如果有则显示结果
            Appeal latestAppeal = appealDAO.getLatestProcessedAppealByUserId(user.getId());
            if (latestAppeal != null && latestAppeal.getAdminRemarks() != null && !latestAppeal.getAdminRemarks().isEmpty() && !"viewed".equals(latestAppeal.getStatus())) {
                // 将处理结果存储在会话中，供页面显示一次
                session.setAttribute("appealResult", latestAppeal.getAdminRemarks());
                session.setAttribute("appealStatus", latestAppeal.getStatus());
                if (latestAppeal.getProcessedAt() != null) {
                    // 使用格式化的字符串存储 processedAt
                    session.setAttribute("processedAt", latestAppeal.getFormattedProcessedAt());
                }
                // 标记申诉为已查看
                appealDAO.markAppealAsViewed(latestAppeal.getId());
            }
            
            // 根据角色重定向到不同页面 - 统一跳转到首页
            response.sendRedirect("products");
        } else {
            // 登录失败，返回登录页面并显示错误信息
            request.setAttribute("errorMessage", "用户名或密码错误");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }
}