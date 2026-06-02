package com.ecommerce.model;

import java.time.LocalDateTime;
import java.util.Date;
import java.sql.Timestamp;
import java.time.format.DateTimeFormatter;

public class Appeal {
    private int id;
    private int userId;
    private String reason;
    private String status; // pending, approved, rejected
    private LocalDateTime createdAt;
    private LocalDateTime processedAt;
    private Integer processedBy; // 管理员ID
    private String adminRemarks; // 管理员处理备注
    
    // 用户名（用于显示）
    private String username;
    
    public Appeal() {}
    
    // Getters and Setters
    public int getId() {
        return id;
    }
    
    public void setId(int id) {
        this.id = id;
    }
    
    public int getUserId() {
        return userId;
    }
    
    public void setUserId(int userId) {
        this.userId = userId;
    }
    
    public String getReason() {
        return reason;
    }
    
    public void setReason(String reason) {
        this.reason = reason;
    }
    
    public String getStatus() {
        return status;
    }
    
    public void setStatus(String status) {
        this.status = status;
    }
    
    public LocalDateTime getCreatedAt() {
        return createdAt;
    }
    
    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }
    
    public LocalDateTime getProcessedAt() {
        return processedAt;
    }
    
    public void setProcessedAt(LocalDateTime processedAt) {
        this.processedAt = processedAt;
    }
    
    public Integer getProcessedBy() {
        return processedBy;
    }
    
    public void setProcessedBy(Integer processedBy) {
        this.processedBy = processedBy;
    }
    
    public String getUsername() {
        return username;
    }
    
    public void setUsername(String username) {
        this.username = username;
    }
    
    public String getAdminRemarks() {
        return adminRemarks;
    }
    
    public void setAdminRemarks(String adminRemarks) {
        this.adminRemarks = adminRemarks;
    }
    
    // 为JSP页面提供兼容Date类型的方法
    public Date getCreatedTime() {
        if (createdAt != null) {
            return Timestamp.valueOf(createdAt);
        }
        return null;
    }
    
    public Date getProcessedTime() {
        if (processedAt != null) {
            return Timestamp.valueOf(processedAt);
        }
        return null;
    }
    
    // 获取格式化的处理时间字符串，去除T字符
    public String getFormattedProcessedAt() {
        if (processedAt != null) {
            return processedAt.format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss"));
        }
        return null;
    }
}