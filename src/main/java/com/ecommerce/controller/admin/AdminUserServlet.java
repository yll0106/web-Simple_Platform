package com.ecommerce.controller.admin;

import com.ecommerce.dao.UserDAO;
import com.ecommerce.model.User;
import com.ecommerce.util.Pagination;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.List;

@WebServlet("/admin/users")
public class AdminUserServlet extends HttpServlet {
    
    private UserDAO userDAO = new UserDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 设置请求和响应编码
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");
        
        // 检查是否为管理员
        if (currentUser == null || !"admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        // 分页参数
        int currentPage = 1;
        int pageSize = 10;
        
        try {
            String pageParam = request.getParameter("page");
            if (pageParam != null && !pageParam.isEmpty()) {
                currentPage = Integer.parseInt(pageParam);
            }
        } catch (NumberFormatException e) {
            currentPage = 1;
        }
        
        // 获取筛选参数
        String role = request.getParameter("role");
        
        // 查询用户列表
        List<User> users;
        int totalUsers;
        
        if (role != null && !role.isEmpty()) {
            users = userDAO.findUsersByRole(role, currentPage, pageSize);
            totalUsers = userDAO.getUserCountByRole(role);
        } else {
            users = userDAO.findAllUsers(currentPage, pageSize);
            totalUsers = userDAO.getTotalUserCount();
        }
        
        // 创建分页对象
        Pagination pagination = new Pagination(currentPage, pageSize, totalUsers);
        
        request.setAttribute("users", users);
        request.setAttribute("pagination", pagination);
        request.setAttribute("selectedRole", role);
        request.getRequestDispatcher("/admin/users.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        // 设置请求和响应编码
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");
        
        // 检查是否为管理员
        if (currentUser == null || !"admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        try {
            String action = request.getParameter("action");
            
            if ("updateStatus".equals(action)) {
                int userId = Integer.parseInt(request.getParameter("userId"));
                int status = Integer.parseInt(request.getParameter("status"));
                
                // 检查是否尝试冻结管理员账户（包括自己）
                User targetUser = userDAO.findUserById(userId);
                if (targetUser != null && "admin".equals(targetUser.getRole())) {
                    String errorMessage = URLEncoder.encode("不能冻结管理员账户", StandardCharsets.UTF_8.toString());
                    response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMessage);
                    return;
                }
                
                boolean success = userDAO.updateUserStatus(userId, status);
                
                if (success) {
                    String successMessage = URLEncoder.encode("用户状态更新成功", StandardCharsets.UTF_8.toString());
                    response.sendRedirect(request.getContextPath() + "/admin/users?success=" + successMessage);
                } else {
                    String errorMessage = URLEncoder.encode("更新用户状态失败", StandardCharsets.UTF_8.toString());
                    response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMessage);
                }
            } else {
                String errorMessage = URLEncoder.encode("无效的操作", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMessage);
            }
        } catch (NumberFormatException e) {
            String errorMessage = URLEncoder.encode("参数格式错误", StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/users?error=" + errorMessage);
        }
    }
}