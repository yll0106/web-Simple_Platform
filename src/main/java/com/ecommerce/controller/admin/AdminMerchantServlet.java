package com.ecommerce.controller.admin;

import com.ecommerce.dao.MerchantDAO;
import com.ecommerce.dao.UserDAO;
import com.ecommerce.model.Merchant;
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

@WebServlet("/admin/merchants")
public class AdminMerchantServlet extends HttpServlet {
    
    private MerchantDAO merchantDAO = new MerchantDAO();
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
        String statusParam = request.getParameter("status");
        
        // 查询商家列表
        List<Merchant> merchants;
        int totalMerchants;
        
        if (statusParam != null && !statusParam.isEmpty()) {
            try {
                int status = Integer.parseInt(statusParam);
                merchants = merchantDAO.findMerchantsByStatus(status, currentPage, pageSize);
                totalMerchants = merchantDAO.getMerchantCountByStatus(status);
            } catch (NumberFormatException e) {
                merchants = merchantDAO.findAllMerchants(currentPage, pageSize);
                totalMerchants = merchantDAO.getTotalMerchantCount();
            }
        } else {
            merchants = merchantDAO.findAllMerchants(currentPage, pageSize);
            totalMerchants = merchantDAO.getTotalMerchantCount();
        }
        
        // 创建分页对象
        Pagination pagination = new Pagination(currentPage, pageSize, totalMerchants);
        
        request.setAttribute("merchants", merchants);
        request.setAttribute("pagination", pagination);
        request.setAttribute("selectedStatus", statusParam);
        request.getRequestDispatcher("/admin/merchants.jsp").forward(request, response);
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
                int merchantId = Integer.parseInt(request.getParameter("merchantId"));
                int status = Integer.parseInt(request.getParameter("status"));
                
                boolean success = merchantDAO.updateMerchantStatus(merchantId, status);
                
                if (success) {
                    String successMessage = URLEncoder.encode("商家状态更新成功", StandardCharsets.UTF_8.toString());
                    response.sendRedirect(request.getContextPath() + "/admin/merchants?success=" + successMessage);
                } else {
                    String errorMessage = URLEncoder.encode("更新商家状态失败", StandardCharsets.UTF_8.toString());
                    response.sendRedirect(request.getContextPath() + "/admin/merchants?error=" + errorMessage);
                }
            } else if ("approve".equals(action)) {
                int merchantId = Integer.parseInt(request.getParameter("merchantId"));
                
                boolean success = merchantDAO.updateMerchantStatus(merchantId, 1); // 1表示已批准
                
                if (success) {
                    // 同时更新用户状态为正常（解冻）
                    Merchant merchant = merchantDAO.findById(merchantId);
                    if (merchant != null) {
                        userDAO.updateUserStatus(merchant.getUserId(), 1);
                    }
                    
                    String successMessage = URLEncoder.encode("商家审核通过", StandardCharsets.UTF_8.toString());
                    response.sendRedirect(request.getContextPath() + "/admin/merchants?success=" + successMessage);
                } else {
                    String errorMessage = URLEncoder.encode("审核商家失败", StandardCharsets.UTF_8.toString());
                    response.sendRedirect(request.getContextPath() + "/admin/merchants?error=" + errorMessage);
                }
            } else if ("reject".equals(action)) {
                int merchantId = Integer.parseInt(request.getParameter("merchantId"));
                
                boolean success = merchantDAO.updateMerchantStatus(merchantId, -1); // -1表示拒绝
                
                if (success) {
                    String successMessage = URLEncoder.encode("商家审核拒绝", StandardCharsets.UTF_8.toString());
                    response.sendRedirect(request.getContextPath() + "/admin/merchants?success=" + successMessage);
                } else {
                    String errorMessage = URLEncoder.encode("拒绝商家申请失败", StandardCharsets.UTF_8.toString());
                    response.sendRedirect(request.getContextPath() + "/admin/merchants?error=" + errorMessage);
                }
            } else {
                String errorMessage = URLEncoder.encode("无效的操作", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/admin/merchants?error=" + errorMessage);
            }
        } catch (NumberFormatException e) {
            String errorMessage = URLEncoder.encode("参数格式错误", StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/admin/merchants?error=" + errorMessage);
        }
    }
}