package com.ecommerce.model;

import java.time.LocalDate;

public class Buyer {
    private int id;
    private int userId;
    private String realName;
    private String phone;
    private int gender; // 0:未知, 1:男, 2:女
    private LocalDate birthday;
    private String avatar;
    
    public Buyer() {}
    
    public Buyer(int userId, String realName, String phone) {
        this.userId = userId;
        this.realName = realName;
        this.phone = phone;
        this.gender = 0;
    }
    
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
    
    public String getRealName() {
        return realName;
    }
    
    public void setRealName(String realName) {
        this.realName = realName;
    }
    
    public String getPhone() {
        return phone;
    }
    
    public void setPhone(String phone) {
        this.phone = phone;
    }
    
    public int getGender() {
        return gender;
    }
    
    public void setGender(int gender) {
        this.gender = gender;
    }
    
    public LocalDate getBirthday() {
        return birthday;
    }
    
    public void setBirthday(LocalDate birthday) {
        this.birthday = birthday;
    }
    
    public String getAvatar() {
        return avatar;
    }
    
    public void setAvatar(String avatar) {
        this.avatar = avatar;
    }
}