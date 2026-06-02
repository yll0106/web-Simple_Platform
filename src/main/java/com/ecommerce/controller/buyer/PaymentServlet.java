package com.ecommerce.controller.buyer;

import com.ecommerce.dao.CartDAO;
import com.ecommerce.dao.OrderDAO;
import com.ecommerce.model.CartItem;
import com.ecommerce.model.OrderItem;
import com.ecommerce.model.User;
import com.ecommerce.util.DBConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/buyer/payment")
public class PaymentServlet extends HttpServlet {
    
    private CartDAO cartDAO = new CartDAO();
    private OrderDAO orderDAO = new OrderDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 设置请求编码
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        // 检查是否是从订单列表页面发起的支付请求
        String orderIdParam = request.getParameter("orderId");
        if (orderIdParam != null && !orderIdParam.isEmpty()) {
            // 处理从订单列表发起的支付请求
            handleDirectPayment(request, response, user, orderIdParam);
            return;
        }
        
        // 从session中获取订单信息（来自购物车结算）
        List<Integer> orderIds = (List<Integer>) session.getAttribute("orderIds");
        Double totalAmount = (Double) session.getAttribute("totalAmount");
        String paymentMethod = (String) session.getAttribute("paymentMethod");
        String shippingAddress = (String) session.getAttribute("shippingAddress");
        
        if (orderIds == null || orderIds.isEmpty() || totalAmount == null) {
            response.sendRedirect(request.getContextPath() + "/buyer/cart");
            return;
        }
        
        // 检查订单状态，确保订单仍然是待支付状态
        try {
            Connection conn = DBConnection.getConnection();
            for (int orderId : orderIds) {
                String sql = "SELECT status FROM orders WHERE id = ? AND buyer_id = ?";
                PreparedStatement stmt = conn.prepareStatement(sql);
                stmt.setInt(1, orderId);
                stmt.setInt(2, user.getId());
                
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    String status = rs.getString("status");
                    if (!"pending".equals(status)) {
                        // 订单不是待支付状态，重定向到待支付订单列表
                        response.sendRedirect(request.getContextPath() + "/buyer/orders?status=pending&message=" + 
                                           URLEncoder.encode("订单状态已变更，无法支付", StandardCharsets.UTF_8.toString()));
                        return;
                    }
                } else {
                    // 订单不存在，重定向到购物车
                    response.sendRedirect(request.getContextPath() + "/buyer/cart");
                    return;
                }
            }
            conn.close();
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/buyer/cart?error=payment_check_failed");
            return;
        }
        
        request.setAttribute("orderIds", orderIds);
        request.setAttribute("totalAmount", totalAmount);
        request.setAttribute("paymentMethod", paymentMethod);
        request.setAttribute("shippingAddress", shippingAddress);
        request.getRequestDispatcher("/buyer/payment.jsp").forward(request, response);
    }
    
    // 处理从订单列表发起的直接支付请求
    private void handleDirectPayment(HttpServletRequest request, HttpServletResponse response, User user, String orderIdParam) 
            throws ServletException, IOException {
        try {
            int orderId = Integer.parseInt(orderIdParam);
            
            // 检查订单是否存在且属于当前用户
            Connection conn = DBConnection.getConnection();
            String checkSql = "SELECT o.*, oi.quantity, p.id as product_id FROM orders o " +
                             "JOIN order_items oi ON o.id = oi.order_id " +
                             "JOIN products p ON oi.product_id = p.id " +
                             "WHERE o.id = ? AND o.buyer_id = ? AND o.status = 'pending'";
            
            PreparedStatement checkStmt = conn.prepareStatement(checkSql);
            checkStmt.setInt(1, orderId);
            checkStmt.setInt(2, user.getId());
            
            ResultSet rs = checkStmt.executeQuery();
            
            if (!rs.next()) {
                // 订单不存在或不是待支付状态
                response.sendRedirect(request.getContextPath() + "/buyer/orders?status=pending&error=" + 
                                   URLEncoder.encode("订单不存在或状态异常", StandardCharsets.UTF_8.toString()));
                conn.close();
                return;
            }
            
            // 获取订单信息
            double totalAmount = rs.getDouble("total_amount");
            String paymentMethod = rs.getString("payment_method");
            String shippingAddress = rs.getString("shipping_address");
            
            // 构造订单ID列表
            List<Integer> orderIds = new ArrayList<>();
            orderIds.add(orderId);
            
            conn.close();
            
            // 将订单信息存储到session中
            HttpSession session = request.getSession();
            session.setAttribute("orderIds", orderIds);
            session.setAttribute("totalAmount", totalAmount);
            session.setAttribute("paymentMethod", paymentMethod);
            session.setAttribute("shippingAddress", shippingAddress);
            
            request.setAttribute("orderIds", orderIds);
            request.setAttribute("totalAmount", totalAmount);
            request.setAttribute("paymentMethod", paymentMethod);
            request.setAttribute("shippingAddress", shippingAddress);
            request.getRequestDispatcher("/buyer/payment.jsp").forward(request, response);
            
        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/buyer/orders?status=pending&error=" + 
                               URLEncoder.encode("订单ID格式错误", StandardCharsets.UTF_8.toString()));
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/buyer/orders?status=pending&error=" + 
                               URLEncoder.encode("支付检查失败", StandardCharsets.UTF_8.toString()));
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 设置请求编码
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        // 获取订单ID列表
        List<Integer> orderIds = (List<Integer>) session.getAttribute("orderIds");
        String paymentMethod = (String) session.getAttribute("paymentMethod");
        
        // 直接处理支付逻辑，而不是转发
        processPayment(request, response, user, orderIds, paymentMethod);
    }
    
    // 处理支付逻辑
    private void processPayment(HttpServletRequest request, HttpServletResponse response, User user, 
                              List<Integer> orderIds, String paymentMethod) throws IOException {
        HttpSession session = request.getSession();
        
        try {
            // 检查订单是否已经支付
            Connection conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // 开启事务
            
            try {
                // 检查所有订单状态
                boolean allPaid = true;
                for (int orderId : orderIds) {
                    String checkSql = "SELECT status FROM orders WHERE id = ?";
                    PreparedStatement checkStmt = conn.prepareStatement(checkSql);
                    checkStmt.setInt(1, orderId);
                    ResultSet rs = checkStmt.executeQuery();
                    
                    if (!rs.next()) {
                        throw new SQLException("订单不存在");
                    }
                    
                    String status = rs.getString("status");
                    if (!"paid".equals(status)) {
                        allPaid = false;
                    }
                    
                    if (!"pending".equals(status) && !"paid".equals(status)) {
                        throw new SQLException("订单状态异常");
                    }
                }
                
                if (allPaid) {
                    // 所有订单已支付，重定向到第一个订单详情页面
                    response.sendRedirect(request.getContextPath() + "/buyer/order-detail?id=" + orderIds.get(0));
                    return;
                }
                
                // 更新所有订单状态为已支付
                for (int orderId : orderIds) {
                    String updateSql = "UPDATE orders SET status = 'paid' WHERE id = ?";
                    PreparedStatement updateStmt = conn.prepareStatement(updateSql);
                    updateStmt.setInt(1, orderId);
                    int rowsAffected = updateStmt.executeUpdate();
                    
                    if (rowsAffected == 0) {
                        throw new SQLException("支付失败，订单更新异常");
                    }
                }
                
                // 获取订单项，用于扣减库存和清理购物车
                List<CartItem> orderItems = (List<CartItem>) session.getAttribute("orderItems");
                if (orderItems == null) {
                    // 如果session中没有订单项，从数据库中获取订单项
                    orderItems = new ArrayList<>();
                    for (int orderId : orderIds) {
                        List<OrderItem> orderItemList = orderDAO.findOrderItemsByOrderId(orderId);
                        for (OrderItem orderItem : orderItemList) {
                            CartItem cartItem = new CartItem();
                            cartItem.setProduct(orderItem.getProduct());
                            cartItem.setQuantity(orderItem.getQuantity());
                            orderItems.add(cartItem);
                        }
                    }
                }
                
                // 扣减商品库存并清理购物车中已购买的商品
                for (CartItem item : orderItems) {
                    // 扣减商品库存
                    String stockSql = "UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?";
                    PreparedStatement stockStmt = conn.prepareStatement(stockSql);
                    stockStmt.setInt(1, item.getQuantity());
                    stockStmt.setInt(2, item.getProduct().getId());
                    stockStmt.setInt(3, item.getQuantity());
                    
                    int stockRows = stockStmt.executeUpdate();
                    if (stockRows == 0) {
                        throw new SQLException("商品 " + item.getProduct().getName() + " 库存不足");
                    }
                    
                    // 从购物车中移除已购买的商品
                    cartDAO.removeCartItem(user.getId(), item.getProduct().getId());
                }
                
                conn.commit(); // 提交事务
                
                // 清理session中的订单信息
                session.removeAttribute("orderIds");
                session.removeAttribute("totalAmount");
                session.removeAttribute("paymentMethod");
                session.removeAttribute("shippingAddress");
                session.removeAttribute("orderItems");
                
                // 支付成功，重定向到订单详情页面
                if (orderIds.size() == 1) {
                    // 如果只有一个订单，直接跳转到该订单详情页面
                    response.sendRedirect(request.getContextPath() + "/buyer/order-detail?id=" + orderIds.get(0));
                } else {
                    // 如果有多个订单，跳转到订单列表页面
                    response.sendRedirect(request.getContextPath() + "/buyer/orders?status=paid");
                }
                
            } catch (SQLException e) {
                conn.rollback(); // 回滚事务
                throw e;
            } finally {
                conn.setAutoCommit(true);
                conn.close();
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            // 支付失败，重定向回支付页面并显示错误信息
            String errorMessage = URLEncoder.encode("支付失败: " + e.getMessage(), StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/buyer/payment?error=payment_failed&message=" + errorMessage);
        }
    }
}