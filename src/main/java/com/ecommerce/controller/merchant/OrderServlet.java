package com.ecommerce.controller.merchant;

import com.ecommerce.dao.MerchantDAO;
import com.ecommerce.dao.OrderDAO;
import com.ecommerce.model.Merchant;
import com.ecommerce.model.Order;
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

@WebServlet("/merchant/orders")
public class OrderServlet extends HttpServlet {
    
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
        Merchant merchant = merchantDAO.findByUserId(user.getId());
        
        // 分页参数
        int currentPage = 1;
        int pageSize = 10; // 每页10条记录
        
        try {
            String pageParam = request.getParameter("page");
            if (pageParam != null && !pageParam.isEmpty()) {
                currentPage = Integer.parseInt(pageParam);
            }
        } catch (NumberFormatException e) {
            currentPage = 1;
        }
        
        // 订单状态参数，默认为 paid（待发货）
        String status = request.getParameter("status");
        if (status == null || status.isEmpty()) {
            status = "paid";
        }
        
        List<Order> orders;
        int totalOrders;
        
        if ("shipped".equals(status)) {
            // 获取已发货的订单及其订单项
            orders = orderDAO.findOrdersWithItemsByMerchantIdAndStatus(merchant.getId(), "shipped", currentPage, pageSize);
            totalOrders = orderDAO.getOrderCountByMerchantIdAndStatus(merchant.getId(), "shipped");
        } else {
            // 获取已支付但未发货的订单及其订单项（默认）
            orders = orderDAO.findOrdersWithItemsByMerchantIdAndStatus(merchant.getId(), "paid", currentPage, pageSize);
            totalOrders = orderDAO.getOrderCountByMerchantIdAndStatus(merchant.getId(), "paid");
            status = "paid"; // 确保状态为 paid
        }
        
        // 获取待发货订单数量
        int pendingOrderCount = orderDAO.getOrderCountByMerchantIdAndStatus(merchant.getId(), "paid");
        request.setAttribute("pendingOrderCount", pendingOrderCount);
        
        // 创建分页对象
        Pagination pagination = new Pagination(currentPage, pageSize, totalOrders);
        
        request.setAttribute("merchant", merchant);
        request.setAttribute("orders", orders);
        request.setAttribute("pagination", pagination);
        request.setAttribute("status", status); // 将状态传递到JSP页面
        request.getRequestDispatcher("/merchant/orders.jsp").forward(request, response);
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
        
        // 检查用户是否被冻结
        if (user.getStatus() == 0) {
            String errorMessage = URLEncoder.encode("您的账户已被冻结，无法进行此操作", StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/merchant/orders?error=" + errorMessage);
            return;
        }
        
        String action = request.getParameter("action");
        
        if ("ship".equals(action)) {
            shipOrder(request, response, user);
        } else {
            response.sendRedirect(request.getContextPath() + "/merchant/orders");
        }
    }
    
    private void shipOrder(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        try {
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            
            // 检查订单是否属于当前商家的某个商品
            Merchant merchant = merchantDAO.findByUserId(user.getId());
            boolean hasOrder = orderDAO.checkOrderByMerchant(orderId, merchant.getId());
            
            if (!hasOrder) {
                String errorMessage = URLEncoder.encode("无权操作该订单", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/merchant/orders?error=" + errorMessage);
                return;
            }
            
            // 更新订单状态为已发货
            boolean success = orderDAO.updateOrderStatus(orderId, "shipped");
            
            if (success) {
                String successMessage = URLEncoder.encode("订单已标记为已发货", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/merchant/orders?success=" + successMessage);
            } else {
                String errorMessage = URLEncoder.encode("订单状态更新失败", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/merchant/orders?error=" + errorMessage);
            }
        } catch (Exception e) {
            e.printStackTrace();
            String errorMessage = URLEncoder.encode("订单状态更新失败: " + e.getMessage(), StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/merchant/orders?error=" + errorMessage);
        }
    }
}