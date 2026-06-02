package com.ecommerce.controller.merchant;

import com.ecommerce.dao.MerchantDAO;
import com.ecommerce.dao.OrderDAO;
import com.ecommerce.model.Merchant;
import com.ecommerce.model.Order;
import com.ecommerce.model.OrderItem;
import com.ecommerce.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/merchant/order-detail")
public class OrderDetailServlet extends HttpServlet {
    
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
        
        // 获取订单列表页面传来的状态参数，用于返回时保持状态
        String status = request.getParameter("status");
        if (status != null && !status.isEmpty()) {
            request.setAttribute("status", status);
        }
        
        // 获取订单列表页面传来的页码参数，用于返回时保持页码
        String page = request.getParameter("page");
        if (page != null && !page.isEmpty()) {
            request.setAttribute("page", page);
        }
        
        try {
            int orderId = Integer.parseInt(request.getParameter("id"));
            
            // 确保商家记录存在
            merchantDAO.ensureMerchantExists(user.getId());
            Merchant merchant = merchantDAO.findByUserId(user.getId());
            
            // 检查订单是否属于当前商家
            boolean hasOrder = orderDAO.checkOrderByMerchant(orderId, merchant.getId());
            if (!hasOrder) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "无权查看该订单");
                return;
            }
            
            // 获取订单信息
            Order order = orderDAO.findOrderById(orderId);
            if (order == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "订单不存在");
                return;
            }
            
            // 获取订单项（仅限当前商家的商品）
            List<OrderItem> orderItems = orderDAO.findOrderItemsByOrderIdAndMerchantId(orderId, merchant.getId());
            
            request.setAttribute("order", order);
            request.setAttribute("orderItems", orderItems);
            request.setAttribute("merchant", merchant);
            request.getRequestDispatcher("/merchant/order-detail.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "订单ID无效");
        }
    }
}