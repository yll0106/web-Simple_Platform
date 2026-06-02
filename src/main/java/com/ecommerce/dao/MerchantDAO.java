package com.ecommerce.dao;

import com.ecommerce.model.Merchant;
import com.ecommerce.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class MerchantDAO {
    
    public Merchant findById(int id) {
        String sql = "SELECT * FROM merchants WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                Merchant merchant = new Merchant();
                merchant.setId(rs.getInt("id"));
                merchant.setUserId(rs.getInt("user_id"));
                merchant.setShopName(rs.getString("shop_name"));
                merchant.setContactInfo(rs.getString("contact_info"));
                merchant.setStatus(rs.getInt("status"));
                return merchant;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return null;
    }
    
    public Merchant findByUserId(int userId) {
        String sql = "SELECT * FROM merchants WHERE user_id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, userId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                Merchant merchant = new Merchant();
                merchant.setId(rs.getInt("id"));
                merchant.setUserId(rs.getInt("user_id"));
                merchant.setShopName(rs.getString("shop_name"));
                merchant.setContactInfo(rs.getString("contact_info"));
                merchant.setStatus(rs.getInt("status"));
                return merchant;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return null;
    }
    
    public boolean create(Merchant merchant) {
        String sql = "INSERT INTO merchants (user_id, shop_name, contact_info, status) VALUES (?, ?, ?, ?)";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, merchant.getUserId());
            stmt.setString(2, merchant.getShopName());
            stmt.setString(3, merchant.getContactInfo());
            stmt.setInt(4, merchant.getStatus());
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean update(Merchant merchant) {
        String sql = "UPDATE merchants SET shop_name = ?, contact_info = ?, status = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, merchant.getShopName());
            stmt.setString(2, merchant.getContactInfo());
            stmt.setInt(3, merchant.getStatus());
            stmt.setInt(4, merchant.getId());
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean ensureMerchantExists(int userId) {
        Merchant merchant = findByUserId(userId);
        if (merchant == null) {
            merchant = new Merchant();
            merchant.setUserId(userId);
            merchant.setShopName("默认店铺");
            merchant.setContactInfo("");
            merchant.setStatus(0); // 默认未激活状态
            return create(merchant);
        }
        return true;
    }
    // 新增：为新注册的商家创建申诉记录
    public boolean createMerchantAppeal(int userId) {
        String sql = "INSERT INTO appeals (user_id, reason, status) VALUES (?, ?, ?)";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, userId);
            stmt.setString(2, "商家注册资质审核");
            stmt.setString(3, "pending");
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // 新增：获取所有商家列表（带分页）
    public List<Merchant> findAllMerchants(int pageNumber, int pageSize) {
        List<Merchant> merchants = new ArrayList<>();
        String sql = "SELECT m.*, u.username, u.email FROM merchants m JOIN users u ON m.user_id = u.id ORDER BY m.id LIMIT ? OFFSET ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, pageSize);
            stmt.setInt(2, (pageNumber - 1) * pageSize);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Merchant merchant = new Merchant();
                merchant.setId(rs.getInt("id"));
                merchant.setUserId(rs.getInt("user_id"));
                merchant.setShopName(rs.getString("shop_name"));
                merchant.setContactInfo(rs.getString("contact_info"));
                merchant.setStatus(rs.getInt("status"));
                
                merchants.add(merchant);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return merchants;
    }
    
    // 新增：获取商家总数
    public int getTotalMerchantCount() {
        String sql = "SELECT COUNT(*) as count FROM merchants";
        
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
    
    // 新增：根据状态获取商家列表（带分页）
    public List<Merchant> findMerchantsByStatus(int status, int pageNumber, int pageSize) {
        List<Merchant> merchants = new ArrayList<>();
        String sql = "SELECT m.*, u.username, u.email FROM merchants m JOIN users u ON m.user_id = u.id WHERE m.status = ? ORDER BY m.id LIMIT ? OFFSET ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, status);
            stmt.setInt(2, pageSize);
            stmt.setInt(3, (pageNumber - 1) * pageSize);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Merchant merchant = new Merchant();
                merchant.setId(rs.getInt("id"));
                merchant.setUserId(rs.getInt("user_id"));
                merchant.setShopName(rs.getString("shop_name"));
                merchant.setContactInfo(rs.getString("contact_info"));
                merchant.setStatus(rs.getInt("status"));
                
                merchants.add(merchant);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return merchants;
    }
    
    // 新增：根据状态获取商家数量
    public int getMerchantCountByStatus(int status) {
        String sql = "SELECT COUNT(*) as count FROM merchants WHERE status = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, status);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0;
    }
    
    // 新增：更新商家状态
    public boolean updateMerchantStatus(int merchantId, int status) {
        String sql = "UPDATE merchants SET status = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, status);
            stmt.setInt(2, merchantId);
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // 修改：注销商家账户（保留订单流水，但去除个人敏感信息）
    public boolean closeAccount(int userId) {
        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false); // 开启事务
            
            // 删除商家相关的申诉信息（解决外键约束问题）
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
            
            // 删除商家相关的商品评价信息
            String deleteProductReviewsSql = "DELETE FROM reviews WHERE product_id IN (SELECT id FROM products WHERE merchant_id IN (SELECT id FROM merchants WHERE user_id = ?))";
            try (PreparedStatement stmt = conn.prepareStatement(deleteProductReviewsSql)) {
                stmt.setInt(1, userId);
                stmt.executeUpdate();
            }
            
            // 匿名化订单项信息（保留订单流水，但去除商家信息）
            String anonymizeOrderItemsSql = "UPDATE order_items SET product_id = NULL WHERE product_id IN (SELECT id FROM products WHERE merchant_id IN (SELECT id FROM merchants WHERE user_id = ?))";
            try (PreparedStatement stmt = conn.prepareStatement(anonymizeOrderItemsSql)) {
                stmt.setInt(1, userId);
                stmt.executeUpdate();
            }
            
            // 删除商家相关的商品信息
            String deleteProductsSql = "DELETE FROM products WHERE merchant_id IN (SELECT id FROM merchants WHERE user_id = ?)";
            try (PreparedStatement stmt = conn.prepareStatement(deleteProductsSql)) {
                stmt.setInt(1, userId);
                stmt.executeUpdate();
            }
            
            // 删除商家信息
            String deleteMerchantSql = "DELETE FROM merchants WHERE user_id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(deleteMerchantSql)) {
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