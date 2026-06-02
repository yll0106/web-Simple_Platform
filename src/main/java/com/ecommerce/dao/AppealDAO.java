package com.ecommerce.dao;

import com.ecommerce.model.Appeal;
import com.ecommerce.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

public class AppealDAO {
    
    // 创建申诉
    public boolean createAppeal(Appeal appeal) {
        String sql = "INSERT INTO appeals (user_id, reason) VALUES (?, ?)";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, appeal.getUserId());
            stmt.setString(2, appeal.getReason());
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // 获取所有待处理的申诉
    public List<Appeal> getPendingAppeals() {
        List<Appeal> appeals = new ArrayList<>();
        String sql = "SELECT a.*, u.username FROM appeals a JOIN users u ON a.user_id = u.id WHERE a.status = 'pending' ORDER BY a.created_at ASC";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                Appeal appeal = new Appeal();
                appeal.setId(rs.getInt("id"));
                appeal.setUserId(rs.getInt("user_id"));
                appeal.setReason(rs.getString("reason"));
                appeal.setStatus(rs.getString("status"));
                appeal.setAdminRemarks(rs.getString("admin_remarks"));
                // 处理时间戳转换
                Timestamp createdAt = rs.getTimestamp("created_at");
                if (createdAt != null) {
                    appeal.setCreatedAt(createdAt.toLocalDateTime());
                }
                
                Timestamp processedAt = rs.getTimestamp("processed_at");
                if (processedAt != null) {
                    appeal.setProcessedAt(processedAt.toLocalDateTime());
                }
                
                if (rs.getObject("processed_by") != null) {
                    appeal.setProcessedBy(rs.getInt("processed_by"));
                }
                appeal.setUsername(rs.getString("username"));
                appeals.add(appeal);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return appeals;
    }

    // 更新申诉状态（带管理员备注）
    public boolean updateAppealStatus(int appealId, String status, int processedBy, String adminRemarks) {
        String sql = "UPDATE appeals SET status = ?, processed_at = ?, processed_by = ?, admin_remarks = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, status);
            stmt.setTimestamp(2, Timestamp.valueOf(java.time.LocalDateTime.now()));
            stmt.setInt(3, processedBy);
            stmt.setString(4, adminRemarks);
            stmt.setInt(5, appealId);
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // 标记申诉为已查看
    public boolean markAppealAsViewed(int appealId) {
        String sql = "UPDATE appeals SET status = 'viewed' WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, appealId);
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // 检查用户是否有未处理的申诉
    public boolean hasPendingAppeal(int userId) {
        String sql = "SELECT COUNT(*) as count FROM appeals WHERE user_id = ? AND status = 'pending'";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, userId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count") > 0;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return false;
    }
    
    // 获取用户最新的已处理申诉
    public Appeal getLatestProcessedAppealByUserId(int userId) {
        String sql = "SELECT * FROM appeals WHERE user_id = ? AND status IN ('approved', 'rejected', 'viewed') ORDER BY processed_at DESC LIMIT 1";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, userId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                Appeal appeal = new Appeal();
                appeal.setId(rs.getInt("id"));
                appeal.setUserId(rs.getInt("user_id"));
                appeal.setReason(rs.getString("reason"));
                appeal.setStatus(rs.getString("status"));
                appeal.setAdminRemarks(rs.getString("admin_remarks"));
                
                // 处理时间戳转换
                Timestamp createdAt = rs.getTimestamp("created_at");
                if (createdAt != null) {
                    appeal.setCreatedAt(createdAt.toLocalDateTime());
                }
                
                Timestamp processedAt = rs.getTimestamp("processed_at");
                if (processedAt != null) {
                    appeal.setProcessedAt(processedAt.toLocalDateTime());
                }
                
                if (rs.getObject("processed_by") != null) {
                    appeal.setProcessedBy(rs.getInt("processed_by"));
                }
                
                return appeal;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return null;
    }
}