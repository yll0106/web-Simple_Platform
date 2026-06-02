package com.ecommerce.controller.buyer;

import com.ecommerce.dao.OrderDAO;
import com.ecommerce.model.Order;
import com.ecommerce.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet("/buyer/cancel-order")
public class CancelOrderServlet extends HttpServlet {
    
    private OrderDAO orderDAO = new OrderDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 设置请求和响应编码
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        try {
            int orderId = Integer.parseInt(request.getParameter("id"));
            
            // 获取订单信息
            Order order = orderDAO.findOrderById(orderId);
            
            // 检查订单是否属于当前用户且可以取消（只有待支付的订单才能取消）
            if (order == null || order.getBuyerId() != user.getId() || !"pending".equals(order.getStatus())) {
                response.sendRedirect(request.getContextPath() + "/buyer/orders");
                return;
            }
            
            // 更新订单状态为已取消
            boolean success = orderDAO.updateOrderStatus(orderId, "cancelled");
            
            // 取消订单后跳转回订单列表，并保持原来的状态筛选
            if (success) {
                String message = URLEncoder.encode("订单已成功取消", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/buyer/orders?status=pending&message=" + message);
            } else {
                String error = URLEncoder.encode("取消订单失败", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/buyer/orders?status=pending&error=" + error);
            }
        } catch (NumberFormatException e) {
            String error = URLEncoder.encode("订单不存在", StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/buyer/orders?status=pending&error=" + error);
        }
    }
}