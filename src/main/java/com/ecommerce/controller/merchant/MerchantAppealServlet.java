package com.ecommerce.controller.merchant;

import com.ecommerce.dao.AppealDAO;
import com.ecommerce.dao.MerchantDAO;
import com.ecommerce.model.Appeal;
import com.ecommerce.model.Merchant;
import com.ecommerce.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/merchant/appeal")
public class MerchantAppealServlet extends HttpServlet {
    
    private AppealDAO appealDAO = new AppealDAO();
    private MerchantDAO merchantDAO = new MerchantDAO();
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        // 获取商家信息
        Merchant merchant = merchantDAO.findByUserId(user.getId());
        if (merchant == null) {
            response.sendRedirect(request.getContextPath() + "/merchant/profile");
            return;
        }
        
        // 检查商家是否已经有未处理的申诉
        if (appealDAO.hasPendingAppeal(user.getId())) {
            request.setAttribute("errorMessage", "您已提交申诉，请耐心等待管理员处理，无需重复提交");
            request.getRequestDispatcher("/merchant/profile.jsp").forward(request, response);
            return;
        }
        
        String reason = request.getParameter("reason");
        
        if (reason == null || reason.trim().isEmpty()) {
            request.setAttribute("errorMessage", "申诉原因不能为空");
            request.getRequestDispatcher("/merchant/profile.jsp").forward(request, response);
            return;
        }
        
        // 创建申诉对象
        Appeal appeal = new Appeal();
        appeal.setUserId(user.getId());
        appeal.setReason(reason);
        
        // 保存申诉信息到数据库
        boolean success = appealDAO.createAppeal(appeal);
        
        if (success) {
            request.setAttribute("successMessage", "资质审核申诉已提交，请耐心等待管理员审核");
        } else {
            request.setAttribute("errorMessage", "申诉提交失败，请稍后重试");
        }
        
        request.getRequestDispatcher("/merchant/profile.jsp").forward(request, response);
    }
}