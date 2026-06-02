package com.ecommerce.dao;

import com.ecommerce.model.Buyer;
import com.ecommerce.util.DBConnection;

import java.sql.*;

public class BuyerDAO {
    
    public Buyer findById(int id) {
        String sql = "SELECT * FROM buyers WHERE user_id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                Buyer buyer = new Buyer();
                buyer.setId(rs.getInt("id"));
                buyer.setUserId(rs.getInt("user_id"));
                buyer.setRealName(rs.getString("real_name"));
                buyer.setPhone(rs.getString("phone"));
                buyer.setGender(rs.getInt("gender"));
                buyer.setBirthday(rs.getDate("birthday") != null ? rs.getDate("birthday").toLocalDate() : null);
                buyer.setAvatar(rs.getString("avatar"));
                return buyer;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return null;
    }
    
    public boolean create(Buyer buyer) {
        String sql = "INSERT INTO buyers (user_id, real_name, phone, gender, birthday, avatar) VALUES (?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, buyer.getUserId());
            stmt.setString(2, buyer.getRealName());
            stmt.setString(3, buyer.getPhone());
            stmt.setInt(4, buyer.getGender());
            stmt.setDate(5, buyer.getBirthday() != null ? java.sql.Date.valueOf(buyer.getBirthday()) : null);
            stmt.setString(6, buyer.getAvatar());
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean update(Buyer buyer) {
        String sql = "UPDATE buyers SET real_name = ?, phone = ?, gender = ?, birthday = ?, avatar = ? WHERE user_id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, buyer.getRealName());
            stmt.setString(2, buyer.getPhone());
            stmt.setInt(3, buyer.getGender());
            stmt.setDate(4, buyer.getBirthday() != null ? java.sql.Date.valueOf(buyer.getBirthday()) : null);
            stmt.setString(5, buyer.getAvatar());
            stmt.setInt(6, buyer.getUserId());
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // 确保买家记录存在
    public void ensureBuyerExists(int userId) {
        Buyer buyer = findById(userId);
        if (buyer == null) {
            buyer = new Buyer(userId, "", "");
            create(buyer);
        }
    }
    
    // 修改：注销买家账户（保留订单流水，但去除个人敏感信息）
    public boolean closeAccount(int userId) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // 开启事务
            
            // 删除买家相关的申诉信息（解决外键约束问题）
            // 删除作为申请人发起的申诉
            String deleteAppealsAsApplicantSql = "DELETE FROM appeals WHERE user_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(deleteAppealsAsApplicantSql)) {
                stmt.setInt(1, userId);
                stmt.executeUpdate();
            }
            
            // 删除作为处理人处理的申诉（解决外键约束问题）
            String deleteAppealsAsProcessorSql = "DELETE FROM appeals WHERE processed_by = ?";
            try (PreparedStatement stmt = conn.prepareStatement(deleteAppealsAsProcessorSql)) {
                stmt.setInt(1, userId);
                stmt.executeUpdate();
            }
            
            // 删除买家相关的地址信息
            String deleteAddressesSql = "DELETE FROM addresses WHERE buyer_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(deleteAddressesSql)) {
                stmt.setInt(1, userId);
                stmt.executeUpdate();
            }
            
            // 删除买家相关的购物车信息
            String deleteCartItemsSql = "DELETE FROM cart WHERE buyer_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(deleteCartItemsSql)) {
                stmt.setInt(1, userId);
                stmt.executeUpdate();
            }
            
            // 删除买家相关的评价信息
            String deleteReviewsSql = "DELETE FROM reviews WHERE buyer_id IN (SELECT id FROM buyers WHERE user_id = ?)";
            try (PreparedStatement stmt = conn.prepareStatement(deleteReviewsSql)) {
                stmt.setInt(1, userId);
                stmt.executeUpdate();
            }
            
            // 匿名化订单信息（保留订单流水，但去除个人敏感信息）
            String anonymizeOrdersSql = "UPDATE orders SET buyer_id = NULL, shipping_address = '用户已注销' WHERE buyer_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(anonymizeOrdersSql)) {
                stmt.setInt(1, userId);
                stmt.executeUpdate();
            }
            
            // 删除买家信息
            String deleteBuyerSql = "DELETE FROM buyers WHERE user_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(deleteBuyerSql)) {
                stmt.setInt(1, userId);
                stmt.executeUpdate();
            }
            
            // 删除用户信息
            String deleteUserSql = "DELETE FROM users WHERE id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(deleteUserSql)) {
                stmt.setInt(1, userId);
                stmt.executeUpdate();
            }
            
            conn.commit(); // 提交事务
            return true;
        } catch (SQLException e) {
            e.printStackTrace();
            if (conn != null) {
                try {
                    conn.rollback(); // 回滚事务
                } catch (SQLException ex) {
                    ex.printStackTrace();
                }
            }
            return false;
        } finally {
            if (conn != null) {
                try {
                    conn.setAutoCommit(true); // 恢复自动提交
                    conn.close();
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            }
        }
    }
}