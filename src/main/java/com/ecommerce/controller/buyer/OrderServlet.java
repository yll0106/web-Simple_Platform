package com.ecommerce.controller.buyer;

import com.ecommerce.dao.*;
import com.ecommerce.model.*;
import com.ecommerce.util.DBConnection;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/buyer/order")
public class OrderServlet extends HttpServlet {
    
    private CartDAO cartDAO = new CartDAO();
    private BuyerDAO buyerDAO = new BuyerDAO();
    private AddressDAO addressDAO = new AddressDAO();
    private OrderDAO orderDAO = new OrderDAO(); // 添加OrderDAO引用
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        // 获取选中的商品ID
        String[] selectedProductIds = request.getParameterValues("selectedProducts");
        List<CartItem> cartItems;
        
        if (selectedProductIds != null && selectedProductIds.length > 0) {
            // 如果有选中的商品，只获取这些商品
            cartItems = getSelectedCartItems(user.getId(), selectedProductIds);
        } else {
            // 检查session中是否有选中的商品（来自购物车POST请求）
            List<CartItem> selectedCartItems = (List<CartItem>) session.getAttribute("selectedCartItems");
            if (selectedCartItems != null && !selectedCartItems.isEmpty()) {
                cartItems = selectedCartItems;
            } else {
                // 如果没有选中的商品，获取全部购物车商品（不分页）
                cartItems = cartDAO.findCartItemsByBuyerId(user.getId(), 1, Integer.MAX_VALUE);
            }
        }
        
        // 计算总金额
        double totalAmount = 0;
        for (CartItem item : cartItems) {
            totalAmount += item.getSubtotal();
        }
        
        // 获取买家信息和地址
        Buyer buyer = buyerDAO.findById(user.getId());
        List<Address> addresses = addressDAO.findAddressesByBuyerId(user.getId());
        
        request.setAttribute("cartItems", cartItems);
        request.setAttribute("totalAmount", totalAmount);
        request.setAttribute("buyer", buyer);
        request.setAttribute("addresses", addresses);
        request.getRequestDispatcher("/buyer/checkout.jsp").forward(request, response);
    }
    
    // 获取选中商品的购物车项
    private List<CartItem> getSelectedCartItems(int buyerId, String[] selectedProductIds) {
        List<CartItem> selectedItems = new ArrayList<>();
        // 获取所有购物车项（不分页）
        List<CartItem> allCartItems = cartDAO.findCartItemsByBuyerId(buyerId, 1, Integer.MAX_VALUE);
        
        // 将选中的商品ID转换为整数列表
        List<Integer> selectedIds = new ArrayList<>();
        for (String idStr : selectedProductIds) {
            try {
                selectedIds.add(Integer.parseInt(idStr));
            } catch (NumberFormatException e) {
                // 忽略无效的ID
            }
        }
        
        // 筛选出选中的商品
        for (CartItem item : allCartItems) {
            if (selectedIds.contains(item.getProduct().getId())) {
                selectedItems.add(item);
            }
        }
        
        return selectedItems;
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
        
        String action = request.getParameter("action");
        
        if ("placeOrder".equals(action)) {
            // 下单操作
            placeOrder(request, response, user);
        }
    }
    
    private void placeOrder(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        try {
            // 获取参数
            int addressId = Integer.parseInt(request.getParameter("addressId"));
            String paymentMethod = request.getParameter("paymentMethod");
            
            // 获取选中的商品（从session中获取）
            List<CartItem> cartItems = (List<CartItem>) request.getSession().getAttribute("selectedCartItems");
            if (cartItems == null || cartItems.isEmpty()) {
                // 如果session中没有选中的商品，则检查是否有通过GET参数传递的商品
                String[] selectedProductIds = request.getParameterValues("selectedProducts");
                if (selectedProductIds != null && selectedProductIds.length > 0) {
                    cartItems = getSelectedCartItems(user.getId(), selectedProductIds);
                } else {
                    // 如果没有选中的商品，直接返回错误
                    response.sendRedirect(request.getContextPath() + "/buyer/cart?error=no_selected_items");
                    return;
                }
            }
            
            if (cartItems.isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/buyer/cart?error=cart_empty");
                return;
            }
            
            // 获取地址信息
            Address address = addressDAO.findById(addressId);
            String shippingAddress = address.getProvince() + address.getCity() + address.getDistrict() + 
                                   address.getDetailAddress();
            
            // 创建订单 - 为每个商品创建单独的订单
            Connection conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // 开启事务
            
            try {
                List<Integer> orderIds = new ArrayList<>();
                List<CartItem> processedItems = new ArrayList<>();
                
                // 为每个商品创建单独的订单
                for (CartItem item : cartItems) {
                    // 计算单项商品的总金额
                    double itemTotalAmount = item.getSubtotal();
                    
                    // 插入订单记录
                    String orderSql = "INSERT INTO orders (buyer_id, total_amount, status, payment_method, shipping_address) VALUES (?, ?, ?, ?, ?)";
                    PreparedStatement orderStmt = conn.prepareStatement(orderSql, PreparedStatement.RETURN_GENERATED_KEYS);
                    orderStmt.setInt(1, user.getId());
                    orderStmt.setDouble(2, itemTotalAmount);
                    orderStmt.setString(3, "pending"); // 初始状态为待支付
                    orderStmt.setString(4, paymentMethod); // 添加支付方式
                    orderStmt.setString(5, shippingAddress);
                    
                    int affectedRows = orderStmt.executeUpdate();
                    if (affectedRows == 0) {
                        throw new SQLException("创建订单失败");
                    }
                    
                    // 获取生成的订单ID
                    int orderId = -1;
                    ResultSet generatedKeys = orderStmt.getGeneratedKeys();
                    if (generatedKeys.next()) {
                        orderId = generatedKeys.getInt(1);
                    } else {
                        throw new SQLException("创建订单失败，未获取到订单ID");
                    }
                    
                    // 插入订单项
                    String itemSql = "INSERT INTO order_items (order_id, product_id, quantity, price) VALUES (?, ?, ?, ?)";
                    PreparedStatement itemStmt = conn.prepareStatement(itemSql);
                    itemStmt.setInt(1, orderId);
                    itemStmt.setInt(2, item.getProduct().getId());
                    itemStmt.setInt(3, item.getQuantity());
                    itemStmt.setDouble(4, item.getProduct().getPrice());
                    itemStmt.executeUpdate();
                    itemStmt.close();
                    
                    orderIds.add(orderId);
                    processedItems.add(item);
                }
                
                conn.commit(); // 提交事务
                
                HttpSession session = request.getSession();
                // 将订单ID列表存储到session中，用于支付页面显示
                if (!orderIds.isEmpty()) {
                    session.setAttribute("orderIds", orderIds);
                }
                session.setAttribute("totalAmount", getTotalAmount(cartItems));
                session.setAttribute("paymentMethod", paymentMethod);
                session.setAttribute("shippingAddress", shippingAddress);
                session.setAttribute("orderItems", processedItems); // 存储订单项，用于支付时扣减库存和清理购物车
                
                // 只有在下单成功后才清理session中的选中商品信息
                session.removeAttribute("selectedCartItems");
                
                // 重定向到支付页面
                response.sendRedirect(request.getContextPath() + "/buyer/payment");
                
            } catch (SQLException e) {
                conn.rollback(); // 回滚事务
                throw e;
            } finally {
                conn.setAutoCommit(true); // 恢复自动提交
                conn.close();
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/buyer/cart?error=order_failed&message=" + e.getMessage());
        }
    }
    
    // 计算商品总金额
    private double getTotalAmount(List<CartItem> cartItems) {
        double total = 0;
        for (CartItem item : cartItems) {
            total += item.getSubtotal();
        }
        return total;
    }
}