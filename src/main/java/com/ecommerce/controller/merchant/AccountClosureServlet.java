package com.ecommerce.controller.merchant;

import com.ecommerce.dao.MerchantDAO;
import com.ecommerce.dao.OrderDAO;
import com.ecommerce.model.Merchant;
import com.ecommerce.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/merchant/account-closure")
public class AccountClosureServlet extends HttpServlet {
    
    private OrderDAO orderDAO = new OrderDAO();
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
        
        // 获取商家信息
        Merchant merchant = merchantDAO.findByUserId(user.getId());
        if (merchant == null) {
            response.sendRedirect(request.getContextPath() + "/merchant/profile");
            return;
        }
        
        // 检查商家是否有未完成的订单（即其商品的订单未被收货）
        boolean hasUnfinishedOrders = orderDAO.hasUnfinishedOrdersByMerchant(merchant.getId());
        
        if (hasUnfinishedOrders) {
            // 有未完成订单，不能注销
            request.setAttribute("errorMessage", "您的商品还有未完成的订单，无法注销账户。请确保所有涉及您商品的订单都已完成收货后再尝试注销。");
            request.setAttribute("merchant", merchant); // 确保传递商家信息
            request.getRequestDispatcher("/merchant/profile.jsp").forward(request, response);
            return;
        }
        
        // 可以注销，显示确认页面
        request.setAttribute("merchant", merchant);
        request.getRequestDispatcher("/merchant/account-closure-confirm.jsp").forward(request, response);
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
        
        String confirm = request.getParameter("confirm");
        String confirmation = request.getParameter("confirmation");
        
        if ("yes".equals(confirm) && "我确认要注销账户".equals(confirmation)) {
            // 执行注销操作
            boolean success = merchantDAO.closeAccount(user.getId());
            
            if (success) {
                // 注销成功，清除会话
                session.removeAttribute("user");
                session.invalidate();
                request.setAttribute("successMessage", "账户注销成功，感谢您使用我们的服务。");
                request.getRequestDispatcher("/account-closure-success.jsp").forward(request, response);
            } else {
                request.setAttribute("errorMessage", "账户注销失败，请稍后再试。");
                request.getRequestDispatcher("/merchant/account-closure-confirm.jsp").forward(request, response);
            }
        } else if ("yes".equals(confirm)) {
            // 用户确认了但输入的确认短语不正确
            request.setAttribute("errorMessage", "请输入正确的确认短语。");
            request.getRequestDispatcher("/merchant/account-closure-confirm.jsp").forward(request, response);
        } else {
            // 用户取消注销
            response.sendRedirect(request.getContextPath() + "/merchant/profile");
        }
    }
}