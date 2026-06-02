package com.ecommerce.controller.admin;

import com.ecommerce.dao.AppealDAO;
import com.ecommerce.dao.UserDAO;
import com.ecommerce.dao.MerchantDAO;
import com.ecommerce.model.Appeal;
import com.ecommerce.model.User;
import com.ecommerce.model.Merchant;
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

@WebServlet("/admin/appeals")
public class AppealManagementServlet extends HttpServlet {
    
    private AppealDAO appealDAO = new AppealDAO();
    private UserDAO userDAO = new UserDAO();
    private MerchantDAO merchantDAO = new MerchantDAO();
    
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
        String status = request.getParameter("status");
        if (status == null || status.isEmpty()) {
            status = "pending"; // 默认显示待处理的申诉
        }
        
        // 查询申诉列表
        List<Appeal> appeals = appealDAO.getPendingAppeals();
        
        // 创建分页对象（简化处理，实际应该根据状态筛选并分页）
        Pagination pagination = new Pagination(currentPage, pageSize, appeals.size());
        
        request.setAttribute("appeals", appeals);
        request.setAttribute("pagination", pagination);
        request.setAttribute("selectedStatus", status);
        request.getRequestDispatcher("/admin/appeals.jsp").forward(request, response);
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
            
            if ("processAppeal".equals(action)) {
                int appealId = Integer.parseInt(request.getParameter("appealId"));
                String decision = request.getParameter("decision"); // approved or rejected
                int userId = Integer.parseInt(request.getParameter("userId"));
                String adminRemarksParam = request.getParameter("adminRemarks");
                
                // 根据处理决定设置管理员备注
                String adminRemarks = "";
                if (adminRemarksParam != null && !adminRemarksParam.trim().isEmpty()) {
                    adminRemarks = adminRemarksParam.trim();
                } else {
                    if ("approved".equals(decision)) {
                        adminRemarks = "您的申诉已获批准，账户已解冻。";
                    } else if ("rejected".equals(decision)) {
                        adminRemarks = "您的申诉未获批准，账户仍处于冻结状态。如有疑问，请联系平台客服。";
                    }
                }
                
                // 更新申诉状态
                boolean success = appealDAO.updateAppealStatus(appealId, decision, currentUser.getId(), adminRemarks);
                
                if (success) {
                    // 如果申诉被批准，解冻用户账户
                    if ("approved".equals(decision)) {
                        userDAO.updateUserStatus(userId, 1);
                        // 如果是商家用户，还需要更新商家状态为已批准（1）
                        Merchant merchant = merchantDAO.findByUserId(userId);
                        if (merchant != null) {
                            merchantDAO.updateMerchantStatus(merchant.getId(), 1);
                        }
                    }
                    
                    // 准备返回给用户的提示信息
                    String appealResult = adminRemarks;
                    
                    String encodedResult = URLEncoder.encode(appealResult, StandardCharsets.UTF_8.toString());
                    String successMessage = URLEncoder.encode("申诉处理成功", StandardCharsets.UTF_8.toString());
                    response.sendRedirect(request.getContextPath() + "/admin/appeals?success=" + successMessage + "&appealResult=" + encodedResult);
                } else {
                    String errorMessage = URLEncoder.encode("申诉处理失败", StandardCharsets.UTF_8.toString());
                    response.sendRedirect(request.getContextPath() + "/admin/appeals?error=" + errorMessage);
                }
            } else {
                String errorMessage = URLEncoder.encode("无效的操作", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/appeals?error=" + errorMessage);
            }
        } catch (NumberFormatException e) {
            String errorMessage = URLEncoder.encode("参数格式错误", StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/appeals?error=" + errorMessage);
        }
    }
}