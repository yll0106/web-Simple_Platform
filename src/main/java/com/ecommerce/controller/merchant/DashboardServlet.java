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

@WebServlet("/merchant/dashboard")
public class DashboardServlet extends HttpServlet {
    
    private MerchantDAO merchantDAO = new MerchantDAO();
    private OrderDAO orderDAO = new OrderDAO();
    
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
        
        // 获取商家信息
        Merchant merchant = merchantDAO.findByUserId(user.getId());
        
        // 获取销售统计数据
        int todayOrderCount = orderDAO.getTodayOrderCount(merchant.getId());
        double todayRevenue = orderDAO.getTodayRevenue(merchant.getId());
        int pendingOrderCount = orderDAO.getPendingOrderCount(merchant.getId());
        
        // 获取周/月流水数据
        double weeklyRevenue = orderDAO.getWeeklyRevenue(merchant.getId());
        double monthlyRevenue = orderDAO.getMonthlyRevenue(merchant.getId());
        
        // 获取历史对比数据
        double lastWeekRevenue = orderDAO.getLastWeekRevenue(merchant.getId());
        double lastMonthRevenue = orderDAO.getLastMonthRevenue(merchant.getId());
        
        // 获取年度数据
        double annualRevenue = orderDAO.getAnnualRevenue(merchant.getId());
        double lastYearRevenue = orderDAO.getLastYearRevenue(merchant.getId());
        
        // 计算增长率
        double weekGrowth = 0.0;
        double monthGrowth = 0.0;
        double yearGrowth = 0.0;
        
        if (lastWeekRevenue > 0) {
            weekGrowth = ((weeklyRevenue - lastWeekRevenue) / lastWeekRevenue) * 100;
        }
        
        if (lastMonthRevenue > 0) {
            monthGrowth = ((monthlyRevenue - lastMonthRevenue) / lastMonthRevenue) * 100;
        }
        
        if (lastYearRevenue > 0) {
            yearGrowth = ((annualRevenue - lastYearRevenue) / lastYearRevenue) * 100;
        }
        
        // 设置请求属性
        request.setAttribute("merchant", merchant);
        request.setAttribute("todayOrderCount", todayOrderCount);
        request.setAttribute("todayRevenue", todayRevenue);
        request.setAttribute("pendingOrderCount", pendingOrderCount);
        request.setAttribute("weeklyRevenue", weeklyRevenue);
        request.setAttribute("monthlyRevenue", monthlyRevenue);
        request.setAttribute("lastWeekRevenue", lastWeekRevenue);
        request.setAttribute("lastMonthRevenue", lastMonthRevenue);
        request.setAttribute("weekGrowth", weekGrowth);
        request.setAttribute("monthGrowth", monthGrowth);
        request.setAttribute("annualRevenue", annualRevenue);
        request.setAttribute("lastYearRevenue", lastYearRevenue);
        request.setAttribute("yearGrowth", yearGrowth);
        
        request.getRequestDispatcher("/merchant/dashboard.jsp").forward(request, response);
    }
}