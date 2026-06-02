package com.ecommerce.dao;

import com.ecommerce.model.Address;
import com.ecommerce.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class AddressDAO {
    
    public List<Address> findAddressesByBuyerId(int buyerId) {
        List<Address> addresses = new ArrayList<>();
        String sql = "SELECT * FROM addresses WHERE buyer_id = ? ORDER BY is_default DESC, id";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, buyerId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Address address = new Address();
                address.setId(rs.getInt("id"));
                address.setBuyerId(rs.getInt("buyer_id"));
                address.setReceiverName(rs.getString("receiver_name"));
                address.setPhone(rs.getString("phone"));
                address.setProvince(rs.getString("province"));
                address.setCity(rs.getString("city"));
                address.setDistrict(rs.getString("district"));
                address.setDetailAddress(rs.getString("detail_address"));
                address.setIsDefault(rs.getInt("is_default"));
                addresses.add(address);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return addresses;
    }
    
    public Address findById(int id) {
        String sql = "SELECT * FROM addresses WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                Address address = new Address();
                address.setId(rs.getInt("id"));
                address.setBuyerId(rs.getInt("buyer_id"));
                address.setReceiverName(rs.getString("receiver_name"));
                address.setPhone(rs.getString("phone"));
                address.setProvince(rs.getString("province"));
                address.setCity(rs.getString("city"));
                address.setDistrict(rs.getString("district"));
                address.setDetailAddress(rs.getString("detail_address"));
                address.setIsDefault(rs.getInt("is_default"));
                return address;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return null;
    }
    
    public Address findDefaultAddressByBuyerId(int buyerId) {
        String sql = "SELECT * FROM addresses WHERE buyer_id = ? AND is_default = 1";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, buyerId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                Address address = new Address();
                address.setId(rs.getInt("id"));
                address.setBuyerId(rs.getInt("buyer_id"));
                address.setReceiverName(rs.getString("receiver_name"));
                address.setPhone(rs.getString("phone"));
                address.setProvince(rs.getString("province"));
                address.setCity(rs.getString("city"));
                address.setDistrict(rs.getString("district"));
                address.setDetailAddress(rs.getString("detail_address"));
                address.setIsDefault(rs.getInt("is_default"));
                return address;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return null;
    }
    
    public boolean addAddress(Address address) {
        String sql = "INSERT INTO addresses (buyer_id, receiver_name, phone, province, city, district, detail_address, is_default) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, address.getBuyerId());
            stmt.setString(2, address.getReceiverName());
            stmt.setString(3, address.getPhone());
            stmt.setString(4, address.getProvince());
            stmt.setString(5, address.getCity());
            stmt.setString(6, address.getDistrict());
            stmt.setString(7, address.getDetailAddress());
            stmt.setInt(8, address.getIsDefault());
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean updateAddress(Address address) {
        String sql = "UPDATE addresses SET receiver_name = ?, phone = ?, province = ?, city = ?, district = ?, detail_address = ?, is_default = ? WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, address.getReceiverName());
            stmt.setString(2, address.getPhone());
            stmt.setString(3, address.getProvince());
            stmt.setString(4, address.getCity());
            stmt.setString(5, address.getDistrict());
            stmt.setString(6, address.getDetailAddress());
            stmt.setInt(7, address.getIsDefault());
            stmt.setInt(8, address.getId());
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    public boolean deleteAddress(int addressId) {
        String sql = "DELETE FROM addresses WHERE id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, addressId);
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    /**
     * 确保买家有默认地址，如果没有则创建一个
     */
    public Address ensureDefaultAddressExists(int buyerId, String receiverName, String phone) {
        Address defaultAddress = findDefaultAddressByBuyerId(buyerId);
        if (defaultAddress == null) {
            // 创建默认地址
            defaultAddress = new Address();
            defaultAddress.setBuyerId(buyerId);
            defaultAddress.setReceiverName(receiverName);
            defaultAddress.setPhone(phone);
            defaultAddress.setProvince("北京市");
            defaultAddress.setCity("北京市");
            defaultAddress.setDistrict("朝阳区");
            defaultAddress.setDetailAddress("默认地址");
            defaultAddress.setIsDefault(1);
            
            if (addAddress(defaultAddress)) {
                defaultAddress = findDefaultAddressByBuyerId(buyerId);
            }
        }
        return defaultAddress;
    }
}