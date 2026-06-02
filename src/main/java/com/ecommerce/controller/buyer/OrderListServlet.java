package com.ecommerce.controller.buyer;

import com.ecommerce.dao.OrderDAO;
import com.ecommerce.dao.ReviewDAO;
import com.ecommerce.model.Buyer;
import com.ecommerce.dao.BuyerDAO;
import com.ecommerce.model.Order;
import com.ecommerce.model.OrderItem;
import com.ecommerce.model.User;
import com.ecommerce.util.Pagination;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Iterator;
import java.util.List;

@WebServlet("/buyer/orders")
public class OrderListServlet extends HttpServlet {
    
    private OrderDAO orderDAO = new OrderDAO();
    private ReviewDAO reviewDAO = new ReviewDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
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
        
        // 订单状态参数，默认为 pending（待支付）
        String status = request.getParameter("status");
        if (status == null || status.isEmpty()) {
            status = "pending";
        }
        
        try {
            List<Order> orders;
            int totalOrders;
            
            if ("pending".equals(status)) {
                // 获取待支付的订单
                orders = orderDAO.findOrdersByBuyerIdAndStatus(user.getId(), "pending", currentPage, pageSize);
                totalOrders = orderDAO.getOrderCountByBuyerIdAndStatus(user.getId(), "pending");
            } else if ("paid".equals(status)) {
                // 获取已支付的订单
                orders = orderDAO.findOrdersByBuyerIdAndStatus(user.getId(), "paid", currentPage, pageSize);
                totalOrders = orderDAO.getOrderCountByBuyerIdAndStatus(user.getId(), "paid");
            } else if ("shipped".equals(status)) {
                // 获取已发货的订单
                orders = orderDAO.findOrdersByBuyerIdAndStatus(user.getId(), "shipped", currentPage, pageSize);
                totalOrders = orderDAO.getOrderCountByBuyerIdAndStatus(user.getId(), "shipped");
            } else if ("completed".equals(status)) {
                // 获取已完成的订单
                orders = orderDAO.findOrdersByBuyerIdAndStatus(user.getId(), "completed", currentPage, pageSize);
                totalOrders = orderDAO.getOrderCountByBuyerIdAndStatus(user.getId(), "completed");
            } else {
                // 获取待支付的订单（默认）
                orders = orderDAO.findOrdersByBuyerIdAndStatus(user.getId(), "pending", currentPage, pageSize);
                totalOrders = orderDAO.getOrderCountByBuyerIdAndStatus(user.getId(), "pending");
                status = "pending"; // 确保状态为 pending
            }
            
            // 获取买家信息
            BuyerDAO buyerDAO = new BuyerDAO();
            Buyer buyer = buyerDAO.findById(user.getId());
            
            // 为每个订单获取订单项，并检查评价状态（仅对已完成的订单）
            for (Order order : orders) {
                List<OrderItem> orderItems = orderDAO.findOrderItemsByOrderId(order.getId());
                
                // 如果是已完成的订单，检查每个商品的评价状态
                if ("completed".equals(status) && buyer != null) {
                    for (OrderItem item : orderItems) {
                        boolean isReviewed = reviewDAO.hasReviewed(buyer.getId(), item.getProductId(), item.getId());
                        item.setReviewed(isReviewed);
                    }
                }
                
                order.setOrderItems(orderItems);
            }
            
            // 过滤掉数据库中已删除但列表中仍存在的订单
            Iterator<Order> iterator = orders.iterator();
            while (iterator.hasNext()) {
                Order order = iterator.next();
                // 检查订单是否真实存在于数据库中
                Order dbOrder = orderDAO.findOrderById(order.getId());
                if (dbOrder == null) {
                    iterator.remove();
                } else {
                    // 更新订单信息为数据库中的最新信息
                    order.setStatus(dbOrder.getStatus());
                    order.setTotalAmount(dbOrder.getTotalAmount());
                    order.setPaymentMethod(dbOrder.getPaymentMethod());
                    order.setShippingAddress(dbOrder.getShippingAddress());
                    order.setCreatedAt(dbOrder.getCreatedAt());
                }
            }
            
            // 创建分页对象
            Pagination pagination = new Pagination(currentPage, pageSize, totalOrders);
            
            request.setAttribute("orders", orders);
            request.setAttribute("pagination", pagination);
            request.setAttribute("status", status); // 将状态传递到JSP页面
            request.getRequestDispatcher("/buyer/orders.jsp").forward(request, response);
        } catch (Exception e) {
            e.printStackTrace();
            throw new ServletException("获取订单列表时发生错误", e);
        }
    }
}