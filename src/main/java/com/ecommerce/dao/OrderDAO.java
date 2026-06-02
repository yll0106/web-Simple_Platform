package com.ecommerce.dao;

import com.ecommerce.model.Order;
import com.ecommerce.model.OrderItem;
import com.ecommerce.model.Product;
import com.ecommerce.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

public class OrderDAO {
    
    public Order findOrderById(int orderId) {
        String sql = "SELECT o.*, u.username as buyer_username FROM orders o " +
                     "LEFT JOIN users u ON o.buyer_id = u.id " +
                     "WHERE o.id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, orderId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                Order order = new Order();
                order.setId(rs.getInt("id"));
                order.setBuyerId(rs.getInt("buyer_id"));
                order.setTotalAmount(rs.getDouble("total_amount"));
                order.setStatus(rs.getString("status"));
                order.setPaymentMethod(rs.getString("payment_method"));
                order.setShippingAddress(rs.getString("shipping_address"));
                
                // 安全地获取note字段，如果字段不存在则忽略
                try {
                    order.setNote(rs.getString("note"));
                } catch (SQLException e) {
                    // 如果note字段不存在，忽略该错误
                    order.setNote(null);
                }
                
                // 检查created_at是否为null
                Timestamp createdAt = rs.getTimestamp("created_at");
                if (createdAt != null) {
                    order.setCreatedAt(createdAt.toLocalDateTime());
                }
                // 检查confirmed_at是否为null
                Timestamp confirmedAt = rs.getTimestamp("confirmed_at");
                if (confirmedAt != null) {
                    order.setConfirmedAt(confirmedAt.toLocalDateTime());
                }
                
                // 设置买家用户名，如果用户不存在则显示"已注销用户"
                String buyerUsername = rs.getString("buyer_username");
                if (buyerUsername == null) {
                    buyerUsername = "已注销用户";
                }
                order.setBuyerUsername(buyerUsername);
                
                return order;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return null;
    }
    // 新增：根据买家ID和订单状态查找订单（带分页）
    public List<Order> findOrdersByBuyerIdAndStatus(int buyerId, String status, int pageNumber, int pageSize) {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT * FROM orders WHERE buyer_id = ? AND status = ? ORDER BY created_at DESC LIMIT ? OFFSET ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, buyerId);
            stmt.setString(2, status);
            stmt.setInt(3, pageSize);
            stmt.setInt(4, (pageNumber - 1) * pageSize);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Order order = new Order();
                order.setId(rs.getInt("id"));
                order.setBuyerId(rs.getInt("buyer_id"));
                order.setTotalAmount(rs.getDouble("total_amount"));
                order.setStatus(rs.getString("status"));
                order.setPaymentMethod(rs.getString("payment_method"));
                order.setShippingAddress(rs.getString("shipping_address"));
                // 检查created_at是否为null
                Timestamp createdAt = rs.getTimestamp("created_at");
                if (createdAt != null) {
                    order.setCreatedAt(createdAt.toLocalDateTime());
                }
                // 检查confirmed_at是否为null
                Timestamp confirmedAt = rs.getTimestamp("confirmed_at");
                if (confirmedAt != null) {
                    order.setConfirmedAt(confirmedAt.toLocalDateTime());
                }
                orders.add(order);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return orders;
    }
    
    // 新增：获取买家指定状态的订单总数
    public int getOrderCountByBuyerIdAndStatus(int buyerId, String status) {
        String sql = "SELECT COUNT(*) as count FROM orders WHERE buyer_id = ? AND status = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, buyerId);
            stmt.setString(2, status);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0;
    }
    // 新增：检查订单是否属于指定商家
    public boolean checkOrderByMerchant(int orderId, int merchantId) {
        String sql = "SELECT COUNT(*) as count FROM orders o " +
                     "JOIN order_items oi ON o.id = oi.order_id " +
                     "JOIN products p ON oi.product_id = p.id " +
                     "WHERE o.id = ? AND p.merchant_id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, orderId);
            stmt.setInt(2, merchantId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count") > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return false;
    }
    
    // 新增：更新订单状态
    public boolean updateOrderStatus(int orderId, String status) {
        // 先检查订单是否属于已注销用户
        Order order = findOrderById(orderId);
        if (order != null && "已注销用户".equals(order.getBuyerUsername())) {
            // 不允许更新已注销用户的订单状态
            System.out.println("尝试更新已注销用户的订单状态被拒绝，订单ID: " + orderId);
            return false;
        }
        
        String sql = "UPDATE orders SET status = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, status);
            stmt.setInt(2, orderId);
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // 新增：确认收货，将订单状态从"shipped"更新为"completed"
    public boolean confirmReceipt(int orderId) {
        String sql = "UPDATE orders SET status = 'completed', confirmed_at = NOW() WHERE id = ? AND status = 'shipped'";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, orderId);
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public List<OrderItem> findOrderItemsByOrderId(int orderId) {
        List<OrderItem> orderItems = new ArrayList<>();
        String sql = "SELECT oi.*, p.name, p.price, p.image_url, p.description FROM order_items oi " +
                     "JOIN products p ON oi.product_id = p.id " +
                     "WHERE oi.order_id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, orderId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                OrderItem item = new OrderItem();
                item.setId(rs.getInt("id"));
                item.setOrderId(rs.getInt("order_id"));
                item.setProductId(rs.getInt("product_id"));
                item.setQuantity(rs.getInt("quantity"));
                item.setPrice(rs.getDouble("price"));
                
                Product product = new Product();
                product.setId(rs.getInt("product_id"));
                product.setName(rs.getString("name"));
                product.setPrice(rs.getDouble("price"));
                product.setImageUrl(rs.getString("image_url"));
                product.setDescription(rs.getString("description"));
                item.setProduct(product);
                
                orderItems.add(item);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return orderItems;
    }
    
    // 新增：根据订单ID和商家ID查找订单项
    public List<OrderItem> findOrderItemsByOrderIdAndMerchantId(int orderId, int merchantId) {
        List<OrderItem> orderItems = new ArrayList<>();
        String sql = "SELECT oi.*, p.name, p.price, p.image_url, p.description FROM order_items oi " +
                     "JOIN products p ON oi.product_id = p.id " +
                     "WHERE oi.order_id = ? AND p.merchant_id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, orderId);
            stmt.setInt(2, merchantId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                OrderItem item = new OrderItem();
                item.setId(rs.getInt("id"));
                item.setOrderId(rs.getInt("order_id"));
                item.setProductId(rs.getInt("product_id"));
                item.setQuantity(rs.getInt("quantity"));
                item.setPrice(rs.getDouble("price"));
                
                Product product = new Product();
                product.setId(rs.getInt("product_id"));
                product.setName(rs.getString("name"));
                product.setPrice(rs.getDouble("price"));
                product.setImageUrl(rs.getString("image_url"));
                product.setDescription(rs.getString("description"));
                item.setProduct(product);
                
                orderItems.add(item);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return orderItems;
    }
    
    // 新增：获取商家今日订单数
    public int getTodayOrderCount(int merchantId) {
        String sql = "SELECT COUNT(DISTINCT o.id) as order_count FROM orders o " +
                     "JOIN order_items oi ON o.id = oi.order_id " +
                     "JOIN products p ON oi.product_id = p.id " +
                     "WHERE p.merchant_id = ? " +
                     "AND DATE(o.created_at) = CURDATE() " +
                     "AND o.status IN ('paid', 'shipped', 'completed')";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, merchantId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("order_count");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0;
    }
    
    // 新增：获取商家今日销售额
    public double getTodayRevenue(int merchantId) {
        String sql = "SELECT SUM(oi.price * oi.quantity) as total_revenue FROM orders o " +
                     "JOIN order_items oi ON o.id = oi.order_id " +
                     "JOIN products p ON oi.product_id = p.id " +
                     "WHERE p.merchant_id = ? " +
                     "AND DATE(o.created_at) = CURDATE() " +
                     "AND o.status IN ('paid', 'shipped', 'completed')";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, merchantId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble("total_revenue");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0.0;
    }
    
    // 新增：获取商家待处理订单数（已支付但未发货的订单）
    public int getPendingOrderCount(int merchantId) {
        String sql = "SELECT COUNT(DISTINCT o.id) as pending_count FROM orders o " +
                     "JOIN order_items oi ON o.id = oi.order_id " +
                     "JOIN products p ON oi.product_id = p.id " +
                     "WHERE p.merchant_id = ? " +
                     "AND o.status = 'paid'";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, merchantId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("pending_count");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0;
    }
    
    // 新增：获取商家本周销售额
    public double getWeeklyRevenue(int merchantId) {
        String sql = "SELECT SUM(oi.price * oi.quantity) as total_revenue FROM orders o " +
                     "JOIN order_items oi ON o.id = oi.order_id " +
                     "JOIN products p ON oi.product_id = p.id " +
                     "WHERE p.merchant_id = ? " +
                     "AND YEARWEEK(o.created_at, 1) = YEARWEEK(CURDATE(), 1) " +
                     "AND o.status IN ('paid', 'shipped', 'completed')";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, merchantId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble("total_revenue");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0.0;
    }
    
    // 新增：获取商家本月销售额
    public double getMonthlyRevenue(int merchantId) {
        String sql = "SELECT SUM(oi.price * oi.quantity) as total_revenue FROM orders o " +
                     "JOIN order_items oi ON o.id = oi.order_id " +
                     "JOIN products p ON oi.product_id = p.id " +
                     "WHERE p.merchant_id = ? " +
                     "AND YEAR(o.created_at) = YEAR(CURDATE()) " +
                     "AND MONTH(o.created_at) = MONTH(CURDATE()) " +
                     "AND o.status IN ('paid', 'shipped', 'completed')";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, merchantId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble("total_revenue");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0.0;
    }
    
    // 新增：获取商家上周销售额
    public double getLastWeekRevenue(int merchantId) {
        String sql = "SELECT SUM(oi.price * oi.quantity) as total_revenue FROM orders o " +
                     "JOIN order_items oi ON o.id = oi.order_id " +
                     "JOIN products p ON oi.product_id = p.id " +
                     "WHERE p.merchant_id = ? " +
                     "AND YEARWEEK(o.created_at, 1) = YEARWEEK(DATE_SUB(CURDATE(), INTERVAL 1 WEEK), 1) " +
                     "AND o.status IN ('paid', 'shipped', 'completed')";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, merchantId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble("total_revenue");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0.0;
    }
    
    // 新增：获取商家上月销售额
    public double getLastMonthRevenue(int merchantId) {
        String sql = "SELECT SUM(oi.price * oi.quantity) as total_revenue FROM orders o " +
                     "JOIN order_items oi ON o.id = oi.order_id " +
                     "JOIN products p ON oi.product_id = p.id " +
                     "WHERE p.merchant_id = ? " +
                     "AND YEAR(o.created_at) = YEAR(DATE_SUB(CURDATE(), INTERVAL 1 MONTH)) " +
                     "AND MONTH(o.created_at) = MONTH(DATE_SUB(CURDATE(), INTERVAL 1 MONTH)) " +
                     "AND o.status IN ('paid', 'shipped', 'completed')";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, merchantId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble("total_revenue");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0.0;
    }
    
    // 新增：获取所有订单（分页）
    public List<Order> findAllOrders(int pageNumber, int pageSize) {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT o.*, u.username as buyer_username FROM orders o " +
                     "LEFT JOIN users u ON o.buyer_id = u.id " +
                     "ORDER BY o.created_at DESC LIMIT ? OFFSET ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, pageSize);
            stmt.setInt(2, (pageNumber - 1) * pageSize);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Order order = new Order();
                order.setId(rs.getInt("id"));
                order.setBuyerId(rs.getInt("buyer_id"));
                order.setTotalAmount(rs.getDouble("total_amount"));
                order.setStatus(rs.getString("status"));
                order.setPaymentMethod(rs.getString("payment_method"));
                order.setShippingAddress(rs.getString("shipping_address"));
                // 检查created_at是否为null
                Timestamp createdAt = rs.getTimestamp("created_at");
                if (createdAt != null) {
                    order.setCreatedAt(createdAt.toLocalDateTime());
                }
                // 检查confirmed_at是否为null
                Timestamp confirmedAt = rs.getTimestamp("confirmed_at");
                if (confirmedAt != null) {
                    order.setConfirmedAt(confirmedAt.toLocalDateTime());
                }
                // 设置买家用户名，如果用户不存在则显示"已注销用户"
                String buyerUsername = rs.getString("buyer_username");
                if (buyerUsername == null) {
                    buyerUsername = "已注销用户";
                }
                order.setBuyerUsername(buyerUsername);
                
                // 安全地获取note字段，如果字段不存在则忽略
                try {
                    order.setNote(rs.getString("note"));
                } catch (SQLException e) {
                    // 如果note字段不存在，忽略该错误
                    order.setNote(null);
                }
                
                orders.add(order);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return orders;
    }
    
    // 新增：获取所有订单总数
    public int getAllOrdersCount() {
        String sql = "SELECT COUNT(*) as count FROM orders";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            if (rs.next()) {
                return rs.getInt("count");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0;
    }
    
    // 新增：根据状态获取订单（分页）
    public List<Order> findOrdersByStatus(String status, int pageNumber, int pageSize) {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT o.*, u.username as buyer_username FROM orders o " +
                     "LEFT JOIN users u ON o.buyer_id = u.id " +
                     "WHERE o.status = ? ORDER BY o.created_at DESC LIMIT ? OFFSET ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, status);
            stmt.setInt(2, pageSize);
            stmt.setInt(3, (pageNumber - 1) * pageSize);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Order order = new Order();
                order.setId(rs.getInt("id"));
                order.setBuyerId(rs.getInt("buyer_id"));
                order.setTotalAmount(rs.getDouble("total_amount"));
                order.setStatus(rs.getString("status"));
                order.setPaymentMethod(rs.getString("payment_method"));
                order.setShippingAddress(rs.getString("shipping_address"));
                // 检查created_at是否为null
                Timestamp createdAt = rs.getTimestamp("created_at");
                if (createdAt != null) {
                    order.setCreatedAt(createdAt.toLocalDateTime());
                }
                // 检查confirmed_at是否为null
                Timestamp confirmedAt = rs.getTimestamp("confirmed_at");
                if (confirmedAt != null) {
                    order.setConfirmedAt(confirmedAt.toLocalDateTime());
                }
                // 设置买家用户名，如果用户不存在则显示"已注销用户"
                String buyerUsername = rs.getString("buyer_username");
                if (buyerUsername == null) {
                    buyerUsername = "已注销用户";
                }
                order.setBuyerUsername(buyerUsername);
                
                // 安全地获取note字段，如果字段不存在则忽略
                try {
                    order.setNote(rs.getString("note"));
                } catch (SQLException e) {
                    // 如果note字段不存在，忽略该错误
                    order.setNote(null);
                }
                
                orders.add(order);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return orders;
    }
    
    // 新增：根据状态获取订单总数
    public int getOrderCountByStatus(String status) {
        String sql = "SELECT COUNT(*) as count FROM orders WHERE status = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, status);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0;
    }
    
    // 新增：根据关键字搜索订单（分页）
    public List<Order> findOrdersByKeyword(String keyword, int pageNumber, int pageSize) {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT o.*, u.username as buyer_username FROM orders o LEFT JOIN users u ON o.buyer_id = u.id " +
                     "WHERE o.id LIKE ? OR u.username LIKE ? " +
                     "ORDER BY o.created_at DESC LIMIT ? OFFSET ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            String searchKeyword = "%" + keyword + "%";
            stmt.setString(1, searchKeyword);
            stmt.setString(2, searchKeyword);
            stmt.setInt(3, pageSize);
            stmt.setInt(4, (pageNumber - 1) * pageSize);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Order order = new Order();
                order.setId(rs.getInt("id"));
                order.setBuyerId(rs.getInt("buyer_id"));
                order.setTotalAmount(rs.getDouble("total_amount"));
                order.setStatus(rs.getString("status"));
                order.setPaymentMethod(rs.getString("payment_method"));
                order.setShippingAddress(rs.getString("shipping_address"));
                // 检查created_at是否为null
                Timestamp createdAt = rs.getTimestamp("created_at");
                if (createdAt != null) {
                    order.setCreatedAt(createdAt.toLocalDateTime());
                }
                // 检查confirmed_at是否为null
                Timestamp confirmedAt = rs.getTimestamp("confirmed_at");
                if (confirmedAt != null) {
                    order.setConfirmedAt(confirmedAt.toLocalDateTime());
                }
                // 设置买家用户名，如果用户不存在则显示"已注销用户"
                String buyerUsername = rs.getString("buyer_username");
                if (buyerUsername == null) {
                    buyerUsername = "已注销用户";
                }
                order.setBuyerUsername(buyerUsername);
                
                // 安全地获取note字段，如果字段不存在则忽略
                try {
                    order.setNote(rs.getString("note"));
                } catch (SQLException e) {
                    // 如果note字段不存在，忽略该错误
                    order.setNote(null);
                }
                
                orders.add(order);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return orders;
    }
    
    // 新增：根据关键字搜索订单总数
    public int getOrderCountByKeyword(String keyword) {
        String sql = "SELECT COUNT(*) as count FROM orders o JOIN users u ON o.buyer_id = u.id " +
                     "WHERE o.id LIKE ? OR u.username LIKE ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            String searchKeyword = "%" + keyword + "%";
            stmt.setString(1, searchKeyword);
            stmt.setString(2, searchKeyword);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0;
    }
    
    // 新增：根据状态和关键字搜索订单（分页）
    public List<Order> findOrdersByStatusAndKeyword(String status, String keyword, int pageNumber, int pageSize) {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT o.*, u.username as buyer_username FROM orders o LEFT JOIN users u ON o.buyer_id = u.id " +
                     "WHERE o.status = ? AND (o.id LIKE ? OR u.username LIKE ?) " +
                     "ORDER BY o.created_at DESC LIMIT ? OFFSET ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            String searchKeyword = "%" + keyword + "%";
            stmt.setString(1, status);
            stmt.setString(2, searchKeyword);
            stmt.setString(3, searchKeyword);
            stmt.setInt(4, pageSize);
            stmt.setInt(5, (pageNumber - 1) * pageSize);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Order order = new Order();
                order.setId(rs.getInt("id"));
                order.setBuyerId(rs.getInt("buyer_id"));
                order.setTotalAmount(rs.getDouble("total_amount"));
                order.setStatus(rs.getString("status"));
                order.setPaymentMethod(rs.getString("payment_method"));
                order.setShippingAddress(rs.getString("shipping_address"));
                // 检查created_at是否为null
                Timestamp createdAt = rs.getTimestamp("created_at");
                if (createdAt != null) {
                    order.setCreatedAt(createdAt.toLocalDateTime());
                }
                // 检查confirmed_at是否为null
                Timestamp confirmedAt = rs.getTimestamp("confirmed_at");
                if (confirmedAt != null) {
                    order.setConfirmedAt(confirmedAt.toLocalDateTime());
                }
                // 设置买家用户名，如果用户不存在则显示"已注销用户"
                String buyerUsername = rs.getString("buyer_username");
                if (buyerUsername == null) {
                    buyerUsername = "已注销用户";
                }
                order.setBuyerUsername(buyerUsername);
                
                // 安全地获取note字段，如果字段不存在则忽略
                try {
                    order.setNote(rs.getString("note"));
                } catch (SQLException e) {
                    // 如果note字段不存在，忽略该错误
                    order.setNote(null);
                }
                
                orders.add(order);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return orders;
    }
    
    // 新增：根据状态和关键字搜索订单总数
    public int getOrderCountByStatusAndKeyword(String status, String keyword) {
        String sql = "SELECT COUNT(*) as count FROM orders o JOIN users u ON o.buyer_id = u.id " +
                     "WHERE o.status = ? AND (o.id LIKE ? OR u.username LIKE ?)";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            String searchKeyword = "%" + keyword + "%";
            stmt.setString(1, status);
            stmt.setString(2, searchKeyword);
            stmt.setString(3, searchKeyword);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0;
    }
    
    // 新增：获取商家去年销售额
    public double getLastYearRevenue(int merchantId) {
        String sql = "SELECT SUM(oi.price * oi.quantity) as total_revenue FROM orders o " +
                     "JOIN order_items oi ON o.id = oi.order_id " +
                     "JOIN products p ON oi.product_id = p.id " +
                     "WHERE p.merchant_id = ? " +
                     "AND YEAR(o.created_at) = YEAR(DATE_SUB(CURDATE(), INTERVAL 1 YEAR)) " +
                     "AND o.status IN ('paid', 'shipped', 'completed')";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, merchantId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble("total_revenue");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0.0;
    }
    
    // 新增：获取商家年度销售额
    public double getAnnualRevenue(int merchantId) {
        String sql = "SELECT SUM(oi.price * oi.quantity) as total_revenue FROM orders o " +
                     "JOIN order_items oi ON o.id = oi.order_id " +
                     "JOIN products p ON oi.product_id = p.id " +
                     "WHERE p.merchant_id = ? " +
                     "AND YEAR(o.created_at) = YEAR(CURDATE()) " +
                     "AND o.status IN ('paid', 'shipped', 'completed')";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, merchantId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble("total_revenue");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0.0;
    }
    
    // 新增：更新订单备注
    public boolean updateOrderNote(int orderId, String note) {
        // 先检查订单是否属于已注销用户
        Order order = findOrderById(orderId);
        if (order != null && "已注销用户".equals(order.getBuyerUsername())) {
            // 不允许更新已注销用户的订单备注
            System.out.println("尝试更新已注销用户的订单备注被拒绝，订单ID: " + orderId);
            return false;
        }
        
        String sql = "UPDATE orders SET note = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, note);
            stmt.setInt(2, orderId);
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // 新增：取消订单
    public boolean cancelOrder(int orderId) {
        // 先检查订单是否属于已注销用户
        Order order = findOrderById(orderId);
        if (order != null && "已注销用户".equals(order.getBuyerUsername())) {
            // 不允许取消已注销用户的订单
            System.out.println("尝试取消已注销用户的订单被拒绝，订单ID: " + orderId);
            return false;
        }
        
        String sql = "UPDATE orders SET status = 'cancelled' WHERE id = ? AND status IN ('pending', 'paid')";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, orderId);
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // 新增：获取平台总订单数
    public int getTotalOrderCount() {
        String sql = "SELECT COUNT(*) as count FROM orders";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            if (rs.next()) {
                return rs.getInt("count");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0;
    }
    
    // 新增：按状态统计订单数量
    public Map<String, Integer> getOrderCountByStatus() {
        Map<String, Integer> statusCountMap = new HashMap<>();
        String sql = "SELECT status, COUNT(*) as count FROM orders GROUP BY status";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                statusCountMap.put(rs.getString("status"), rs.getInt("count"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return statusCountMap;
    }
    
    // 新增：获取平台总销售额
    public double getTotalRevenue() {
        String sql = "SELECT SUM(total_amount) as total_revenue FROM orders WHERE status IN ('paid', 'shipped', 'completed')";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            if (rs.next()) {
                return rs.getDouble("total_revenue");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0.0;
    }
    
    // 新增：获取商家指定状态的订单总数
    public int getOrderCountByMerchantIdAndStatus(int merchantId, String status) {
        String sql = "SELECT COUNT(DISTINCT o.id) as count FROM orders o " +
                     "JOIN order_items oi ON o.id = oi.order_id " +
                     "JOIN products p ON oi.product_id = p.id " +
                     "WHERE p.merchant_id = ? AND o.status = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, merchantId);
            stmt.setString(2, status);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0;
    }
    
    // 新增：检查买家是否有未完成的订单（非completed状态）
    public boolean hasUnfinishedOrdersByBuyer(int buyerId) {
        String sql = "SELECT COUNT(*) as count FROM orders WHERE buyer_id = ? AND status != 'completed'";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, buyerId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count") > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return false;
    }
    
    // 新增：检查商家是否有未完成的订单（其商品的订单非completed状态）
    public boolean hasUnfinishedOrdersByMerchant(int merchantId) {
        String sql = "SELECT COUNT(DISTINCT o.id) as count FROM orders o " +
                     "JOIN order_items oi ON o.id = oi.order_id " +
                     "JOIN products p ON oi.product_id = p.id " +
                     "WHERE p.merchant_id = ? AND o.status != 'completed'";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, merchantId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count") > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return false;
    }
    
    // 新增：根据商家ID和订单状态查找订单及其订单项（分页）
    public List<Order> findOrdersWithItemsByMerchantIdAndStatus(int merchantId, String status, int pageNumber, int pageSize) {
        List<Order> orders = new ArrayList<>();
        String sql = "SELECT DISTINCT o.* FROM orders o " +
                     "JOIN order_items oi ON o.id = oi.order_id " +
                     "JOIN products p ON oi.product_id = p.id " +
                     "WHERE p.merchant_id = ? AND o.status = ? " +
                     "ORDER BY o.created_at DESC LIMIT ? OFFSET ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, merchantId);
            stmt.setString(2, status);
            stmt.setInt(3, pageSize);
            stmt.setInt(4, (pageNumber - 1) * pageSize);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Order order = new Order();
                order.setId(rs.getInt("id"));
                order.setBuyerId(rs.getInt("buyer_id"));
                order.setTotalAmount(rs.getDouble("total_amount"));
                order.setStatus(rs.getString("status"));
                order.setPaymentMethod(rs.getString("payment_method"));
                order.setShippingAddress(rs.getString("shipping_address"));
                // 检查created_at是否为null
                Timestamp createdAt = rs.getTimestamp("created_at");
                if (createdAt != null) {
                    order.setCreatedAt(createdAt.toLocalDateTime());
                }
                // 检查confirmed_at是否为null
                Timestamp confirmedAt = rs.getTimestamp("confirmed_at");
                if (confirmedAt != null) {
                    order.setConfirmedAt(confirmedAt.toLocalDateTime());
                }
                
                // 获取订单项
                List<OrderItem> orderItems = findOrderItemsByOrderIdAndMerchantId(order.getId(), merchantId);
                order.setOrderItems(orderItems);
                
                orders.add(order);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return orders;
    }
}