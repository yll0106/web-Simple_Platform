package com.ecommerce.controller.buyer;

import com.ecommerce.dao.OrderDAO;
import com.ecommerce.dao.ReviewDAO;
import com.ecommerce.model.Buyer;
import com.ecommerce.model.Order;
import com.ecommerce.model.OrderItem;
import com.ecommerce.model.User;
import com.ecommerce.dao.BuyerDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/buyer/order-detail")
public class OrderDetailServlet extends HttpServlet {
    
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
        
        try {
            int orderId = Integer.parseInt(request.getParameter("id"));
            
            // 获取订单信息
            Order order = orderDAO.findOrderById(orderId);
            
            // 检查订单是否属于当前用户
            if (order == null || order.getBuyerId() != user.getId()) {
                request.setAttribute("errorMessage", "订单不存在或已被删除。");
                request.getRequestDispatcher("/buyer/order-not-found.jsp").forward(request, response);
                return;
            }
            
            // 获取订单项
            List<OrderItem> orderItems = orderDAO.findOrderItemsByOrderId(orderId);
            
            // 获取买家信息
            BuyerDAO buyerDAO = new BuyerDAO();
            Buyer buyer = buyerDAO.findById(user.getId());
            
            // 如果在buyers表中找不到对应的买家记录，则创建一个默认的
            if (buyer == null) {
                buyer = new Buyer();
                buyer.setId(user.getId());
                buyer.setUserId(user.getId());
            }
            
            // 检查每个订单项是否已评价
            ReviewDAO reviewDAO = new ReviewDAO();
            for (OrderItem item : orderItems) {
                boolean isReviewed = reviewDAO.hasReviewed(buyer.getId(), item.getProductId(), item.getId());
                item.setReviewed(isReviewed);
            }
            
            request.setAttribute("order", order);
            request.setAttribute("orderItems", orderItems);
            request.getRequestDispatcher("/buyer/order-detail.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "订单不存在或已被删除。");
            request.getRequestDispatcher("/buyer/order-not-found.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace(); // 打印异常堆栈以便调试
            // 处理其他可能的异常
            request.setAttribute("errorMessage", "系统发生错误，请稍后再试。");
            request.getRequestDispatcher("/buyer/order-not-found.jsp").forward(request, response);
        }
    }
}