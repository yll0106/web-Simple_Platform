package com.ecommerce.dao;

import com.ecommerce.model.Review;
import com.ecommerce.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ReviewDAO {
    private Connection connection;
    
    public ReviewDAO() {
        try {
            connection = DBConnection.getConnection();
        } catch (Exception e) {
            System.err.println("Failed to initialize database connection: " + e.getMessage());
            e.printStackTrace();
            // 不抛出异常，而是在每次使用时检查connection是否为null
            connection = null;
        }
    }
    
    // 添加评价
    public boolean addReview(Review review) {
        if (connection == null) {
            System.err.println("Database connection is null");
            return false;
        }
        
        String sql = "INSERT INTO reviews (product_id, buyer_id, order_item_id, rating, comment) VALUES (?, ?, ?, ?, ?)";
        try (PreparedStatement stmt = connection.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            stmt.setInt(1, review.getProductId());
            stmt.setInt(2, review.getBuyerId());
            stmt.setInt(3, review.getOrderItemId());
            stmt.setInt(4, review.getRating());
            stmt.setString(5, review.getComment() != null ? review.getComment() : "");
            
            int rowsAffected = stmt.executeUpdate();
            if (rowsAffected > 0) {
                ResultSet rs = stmt.getGeneratedKeys();
                if (rs.next()) {
                    review.setId(rs.getInt(1));
                }
                return true;
            }
        } catch (SQLException e) {
            System.err.println("Error adding review: " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) {
            System.err.println("Unexpected error adding review: " + e.getMessage());
            e.printStackTrace();
        }
        return false;
    }
    
    // 根据商品ID获取所有评价
    public List<Review> getReviewsByProductId(int productId) {
        List<Review> reviews = new ArrayList<>();
        
        if (connection == null) {
            System.err.println("Database connection is null");
            return reviews;
        }
        
        // 修复SQL查询，连接users表而不是buyers表来获取用户名
        String sql = "SELECT r.*, u.username as buyer_name, p.name as product_name " +
                     "FROM reviews r " +
                     "JOIN buyers b ON r.buyer_id = b.id " +
                     "JOIN users u ON b.user_id = u.id " +
                     "JOIN products p ON r.product_id = p.id " +
                     "WHERE r.product_id = ? " +
                     "ORDER BY r.created_at DESC";
        
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setInt(1, productId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Review review = new Review();
                review.setId(rs.getInt("id"));
                review.setProductId(rs.getInt("product_id"));
                review.setBuyerId(rs.getInt("buyer_id"));
                review.setOrderItemId(rs.getInt("order_item_id"));
                review.setRating(rs.getInt("rating"));
                review.setComment(rs.getString("comment"));
                review.setCreatedAt(rs.getTimestamp("created_at").toLocalDateTime());
                review.setBuyerName(rs.getString("buyer_name"));
                review.setProductName(rs.getString("product_name"));
                reviews.add(review);
            }
        } catch (SQLException e) {
            System.err.println("Error getting reviews by product ID: " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) {
            System.err.println("Unexpected error getting reviews by product ID: " + e.getMessage());
            e.printStackTrace();
        }
        
        return reviews;
    }
    // 根据买家ID获取所有评价（带分页）
    public List<Review> getReviewsByBuyerId(int buyerId, int pageNumber, int pageSize) {
        List<Review> reviews = new ArrayList<>();
        
        if (connection == null) {
            System.err.println("Database connection is null");
            return reviews;
        }
        
        // 简化SQL查询，仅获取reviews表的基本信息
        String sql = "SELECT r.* FROM reviews r " +
                     "WHERE r.buyer_id = ? " +
                     "ORDER BY r.created_at DESC LIMIT ? OFFSET ?";
        
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setInt(1, buyerId);
            stmt.setInt(2, pageSize);
            stmt.setInt(3, (pageNumber - 1) * pageSize);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Review review = new Review();
                review.setId(rs.getInt("id"));
                review.setProductId(rs.getInt("product_id"));
                review.setBuyerId(rs.getInt("buyer_id"));
                review.setOrderItemId(rs.getInt("order_item_id"));
                review.setRating(rs.getInt("rating"));

                try {
                    String comment = rs.getString("comment");
                    if (comment != null) {
                        review.setComment(comment);
                    }
                } catch (Exception e) {
                    System.err.println("Error setting comment: " + e.getMessage());
                    e.printStackTrace();
                }

                try {
                    Timestamp createdAt = rs.getTimestamp("created_at");
                    if (createdAt != null) {
                        review.setCreatedAt(createdAt.toLocalDateTime());
                    }
                } catch (Exception e) {
                    System.err.println("Error setting createdAt: " + e.getMessage());
                    e.printStackTrace();
                }

                // 获取商品名称
                try {
                    String productName = getProductNameById(review.getProductId());
                    if (productName != null) {
                        review.setProductName(productName);
                    }
                } catch (Exception e) {
                    System.err.println("Error setting productName: " + e.getMessage());
                    e.printStackTrace();
                }

                reviews.add(review);
            }
        } catch (SQLException e) {
            System.err.println("Error getting reviews by buyer ID: " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) {
            System.err.println("Unexpected error getting reviews by buyer ID: " + e.getMessage());
            e.printStackTrace();
        }
        
        return reviews;
    }
    
    // 根据商品ID获取商品名称
    private String getProductNameById(int productId) {
        String sql = "SELECT name FROM products WHERE id = ?";
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setInt(1, productId);
            ResultSet rs = stmt.executeQuery();
            if (rs.next()) {
                return rs.getString("name");
            }
        } catch (SQLException e) {
            System.err.println("Error getting product name by ID: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }
    
    // 获取买家评价总数
    public int getReviewCountByBuyerId(int buyerId) {
        if (connection == null) {
            System.err.println("Database connection is null");
            return 0;
        }
        
        String sql = "SELECT COUNT(*) as count FROM reviews WHERE buyer_id = ?";
        
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setInt(1, buyerId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count");
            }
        } catch (SQLException e) {
            System.err.println("Error getting review count by buyer ID: " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) {
            System.err.println("Unexpected error getting review count by buyer ID: " + e.getMessage());
            e.printStackTrace();
        }
        
        return 0;
    }
    
    // 检查买家是否已经对某个商品的订单项进行了评价
    public boolean hasReviewed(int buyerId, int productId, int orderItemId) {
        if (connection == null) {
            System.err.println("Database connection is null");
            return false;
        }
        
        // 检查完整的唯一性约束 (product_id, buyer_id, order_item_id)
        String sql = "SELECT COUNT(*) FROM reviews WHERE buyer_id = ? AND product_id = ? AND order_item_id = ?";
        
        try (PreparedStatement stmt = connection.prepareStatement(sql)) {
            stmt.setInt(1, buyerId);
            stmt.setInt(2, productId);
            stmt.setInt(3, orderItemId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            System.err.println("Error checking if reviewed: " + e.getMessage());
            e.printStackTrace();
        } catch (Exception e) {
            System.err.println("Unexpected error checking if reviewed: " + e.getMessage());
            e.printStackTrace();
        }
        
        return false;
    }
}