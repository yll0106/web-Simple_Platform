package com.ecommerce.controller.merchant;

import com.ecommerce.dao.MerchantDAO;
import com.ecommerce.model.Merchant;
import com.ecommerce.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/merchant/profile")
public class MerchantServlet extends HttpServlet {
    
    private MerchantDAO merchantDAO = new MerchantDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        // 确保商家记录存在
        merchantDAO.ensureMerchantExists(user.getId());
        Merchant merchant = merchantDAO.findByUserId(user.getId());
        
        request.setAttribute("merchant", merchant);
        request.getRequestDispatcher("/merchant/profile.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        String shopName = request.getParameter("shopName");
        String contactInfo = request.getParameter("contactInfo");
        String statusStr = request.getParameter("status");
        
        int status = 1; // 默认正常营业状态
        try {
            status = Integer.parseInt(statusStr);
        } catch (NumberFormatException e) {
            // 保持默认值
        }
        
        // 获取商家信息
        Merchant merchant = merchantDAO.findByUserId(user.getId());
        if (merchant == null) {
            // 如果商家不存在，创建新商家
            merchant = new Merchant();
            merchant.setUserId(user.getId());
            merchant.setShopName(shopName);
            merchant.setContactInfo(contactInfo);
            merchant.setStatus(0); // 新创建的商家默认未激活
            merchantDAO.create(merchant);
        } else {
            // 更新现有商家信息
            merchant.setShopName(shopName);
            merchant.setContactInfo(contactInfo);
            
            // 只有已审核通过的商家才能修改状态为正常营业或停止营业
            // 未审核通过的商家状态保持为0（未激活）
            if (merchant.getStatus() == 1) {
                // 已审核通过的商家只能选择1（正常营业）或2（停止营业）
                if (status == 1 || status == 2) {
                    merchant.setStatus(status);
                }
            }
            
            merchantDAO.update(merchant);
        }
        
        request.setAttribute("merchant", merchant);
        request.setAttribute("successMessage", "商家信息更新成功！");
        request.getRequestDispatcher("/merchant/profile.jsp").forward(request, response);
    }
}