package com.ecommerce.dao;

import com.ecommerce.model.Product;
import com.ecommerce.util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class ProductDAO {
    
    // 添加分页查询所有激活商品的方法
    public List<Product> findAllActiveProducts(int pageNumber, int pageSize) {
        List<Product> products = new ArrayList<>();
        String sql = "SELECT p.*, m.shop_name AS merchant_name FROM products p " +
                     "LEFT JOIN merchants m ON p.merchant_id = m.id " +
                     "WHERE p.status = 1 LIMIT ? OFFSET ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, pageSize);
            stmt.setInt(2, (pageNumber - 1) * pageSize);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Product product = new Product();
                product.setId(rs.getInt("id"));
                product.setMerchantId(rs.getInt("merchant_id"));
                product.setCategoryId(rs.getInt("category_id"));
                product.setName(rs.getString("name"));
                product.setDescription(rs.getString("description"));
                product.setPrice(rs.getDouble("price"));
                product.setStock(rs.getInt("stock"));
                product.setImageUrl(rs.getString("image_url"));
                product.setStatus(rs.getInt("status"));
                product.setMerchantName(rs.getString("merchant_name")); // 设置商家名称
                products.add(product);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return products;
    }
    
    // 添加按分类分页查询激活商品的方法
    public List<Product> findActiveProductsByCategory(int categoryId, int pageNumber, int pageSize) {
        List<Product> products = new ArrayList<>();
        String sql = "SELECT p.*, m.shop_name AS merchant_name FROM products p " +
                     "LEFT JOIN merchants m ON p.merchant_id = m.id " +
                     "WHERE p.category_id = ? AND p.status = 1 LIMIT ? OFFSET ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, categoryId);
            stmt.setInt(2, pageSize);
            stmt.setInt(3, (pageNumber - 1) * pageSize);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Product product = new Product();
                product.setId(rs.getInt("id"));
                product.setMerchantId(rs.getInt("merchant_id"));
                product.setCategoryId(rs.getInt("category_id"));
                product.setName(rs.getString("name"));
                product.setDescription(rs.getString("description"));
                product.setPrice(rs.getDouble("price"));
                product.setStock(rs.getInt("stock"));
                product.setImageUrl(rs.getString("image_url"));
                product.setStatus(rs.getInt("status"));
                product.setMerchantName(rs.getString("merchant_name")); // 设置商家名称
                products.add(product);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return products;
    }
    
    // 添加按关键词分页搜索激活商品的方法
    public List<Product> searchActiveProducts(String keyword, int pageNumber, int pageSize) {
        List<Product> products = new ArrayList<>();
        String sql = "SELECT p.*, m.shop_name AS merchant_name FROM products p " +
                     "LEFT JOIN merchants m ON p.merchant_id = m.id " +
                     "WHERE (p.name LIKE ? OR p.description LIKE ?) AND p.status = 1 LIMIT ? OFFSET ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            String searchKeyword = "%" + keyword + "%";
            stmt.setString(1, searchKeyword);
            stmt.setString(2, searchKeyword);
            stmt.setInt(3, pageSize);
            stmt.setInt(4, (pageNumber - 1) * pageSize);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Product product = new Product();
                product.setId(rs.getInt("id"));
                product.setMerchantId(rs.getInt("merchant_id"));
                product.setCategoryId(rs.getInt("category_id"));
                product.setName(rs.getString("name"));
                product.setDescription(rs.getString("description"));
                product.setPrice(rs.getDouble("price"));
                product.setStock(rs.getInt("stock"));
                product.setImageUrl(rs.getString("image_url"));
                product.setStatus(rs.getInt("status"));
                product.setMerchantName(rs.getString("merchant_name")); // 设置商家名称
                products.add(product);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return products;
    }
    
    // 获取激活商品总数的方法
    public int getTotalActiveProductsCount() {
        String sql = "SELECT COUNT(*) as count FROM products WHERE status = 1";
        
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
    
    // 获取指定分类下的激活商品总数的方法
    public int getTotalActiveProductsCountByCategory(int categoryId) {
        String sql = "SELECT COUNT(*) as count FROM products WHERE category_id = ? AND status = 1";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, categoryId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0;
    }
    
    // 获取关键词搜索结果的商品总数的方法
    public int getTotalActiveProductsCountByKeyword(String keyword) {
        String sql = "SELECT COUNT(*) as count FROM products WHERE (name LIKE ? OR description LIKE ?) AND status = 1";
        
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
    
    public List<Product> findAllActiveProducts() {
        List<Product> products = new ArrayList<>();
        String sql = "SELECT p.*, m.shop_name AS merchant_name FROM products p " +
                     "LEFT JOIN merchants m ON p.merchant_id = m.id " +
                     "WHERE p.status = 1";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                Product product = new Product();
                product.setId(rs.getInt("id"));
                product.setMerchantId(rs.getInt("merchant_id"));
                product.setCategoryId(rs.getInt("category_id"));
                product.setName(rs.getString("name"));
                product.setDescription(rs.getString("description"));
                product.setPrice(rs.getDouble("price"));
                product.setStock(rs.getInt("stock"));
                product.setImageUrl(rs.getString("image_url"));
                product.setStatus(rs.getInt("status"));
                product.setMerchantName(rs.getString("merchant_name")); // 设置商家名称
                products.add(product);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return products;
    }
    
    public List<Product> findActiveProductsByCategory(int categoryId) {
        List<Product> products = new ArrayList<>();
        String sql = "SELECT p.*, m.shop_name AS merchant_name FROM products p " +
                     "LEFT JOIN merchants m ON p.merchant_id = m.id " +
                     "WHERE p.category_id = ? AND p.status = 1";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, categoryId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Product product = new Product();
                product.setId(rs.getInt("id"));
                product.setMerchantId(rs.getInt("merchant_id"));
                product.setCategoryId(rs.getInt("category_id"));
                product.setName(rs.getString("name"));
                product.setDescription(rs.getString("description"));
                product.setPrice(rs.getDouble("price"));
                product.setStock(rs.getInt("stock"));
                product.setImageUrl(rs.getString("image_url"));
                product.setStatus(rs.getInt("status"));
                product.setMerchantName(rs.getString("merchant_name")); // 设置商家名称
                products.add(product);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return products;
    }
    
    public List<Product> searchActiveProducts(String keyword) {
        List<Product> products = new ArrayList<>();
        String sql = "SELECT p.*, m.shop_name AS merchant_name FROM products p " +
                     "LEFT JOIN merchants m ON p.merchant_id = m.id " +
                     "WHERE (p.name LIKE ? OR p.description LIKE ?) AND p.status = 1";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            String searchKeyword = "%" + keyword + "%";
            stmt.setString(1, searchKeyword);
            stmt.setString(2, searchKeyword);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Product product = new Product();
                product.setId(rs.getInt("id"));
                product.setMerchantId(rs.getInt("merchant_id"));
                product.setCategoryId(rs.getInt("category_id"));
                product.setName(rs.getString("name"));
                product.setDescription(rs.getString("description"));
                product.setPrice(rs.getDouble("price"));
                product.setStock(rs.getInt("stock"));
                product.setImageUrl(rs.getString("image_url"));
                product.setStatus(rs.getInt("status"));
                product.setMerchantName(rs.getString("merchant_name")); // 设置商家名称
                products.add(product);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return products;
    }
    
    public Product findProductById(int productId) {
        String sql = "SELECT p.*, m.shop_name AS merchant_name FROM products p " +
                     "LEFT JOIN merchants m ON p.merchant_id = m.id " +
                     "WHERE p.id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, productId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                Product product = new Product();
                product.setId(rs.getInt("id"));
                product.setMerchantId(rs.getInt("merchant_id"));
                product.setCategoryId(rs.getInt("category_id"));
                product.setName(rs.getString("name"));
                product.setDescription(rs.getString("description"));
                product.setPrice(rs.getDouble("price"));
                product.setStock(rs.getInt("stock"));
                product.setImageUrl(rs.getString("image_url"));
                product.setStatus(rs.getInt("status"));
                product.setMerchantName(rs.getString("merchant_name")); // 设置商家名称
                return product;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return null;
    }
    
    // 新增：根据商家ID和商品ID查找商品（用于商家操作验证）
    public Product findProductByIdAndMerchantId(int productId, int merchantId) {
        String sql = "SELECT p.*, m.shop_name AS merchant_name FROM products p " +
                     "LEFT JOIN merchants m ON p.merchant_id = m.id " +
                     "WHERE p.id = ? AND p.merchant_id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, productId);
            stmt.setInt(2, merchantId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                Product product = new Product();
                product.setId(rs.getInt("id"));
                product.setMerchantId(rs.getInt("merchant_id"));
                product.setCategoryId(rs.getInt("category_id"));
                product.setName(rs.getString("name"));
                product.setDescription(rs.getString("description"));
                product.setPrice(rs.getDouble("price"));
                product.setStock(rs.getInt("stock"));
                product.setImageUrl(rs.getString("image_url"));
                product.setStatus(rs.getInt("status"));
                product.setMerchantName(rs.getString("merchant_name")); // 设置商家名称
                return product;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return null;
    }
    // 新增：根据商家ID查找商品（带分页）
    public List<Product> findProductsByMerchantId(int merchantId, int pageNumber, int pageSize) {
        List<Product> products = new ArrayList<>();
        String sql = "SELECT p.*, m.shop_name AS merchant_name FROM products p " +
                     "LEFT JOIN merchants m ON p.merchant_id = m.id " +
                     "WHERE p.merchant_id = ? ORDER BY p.id DESC LIMIT ? OFFSET ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, merchantId);
            stmt.setInt(2, pageSize);
            stmt.setInt(3, (pageNumber - 1) * pageSize);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Product product = new Product();
                product.setId(rs.getInt("id"));
                product.setMerchantId(rs.getInt("merchant_id"));
                product.setCategoryId(rs.getInt("category_id"));
                product.setName(rs.getString("name"));
                product.setDescription(rs.getString("description"));
                product.setPrice(rs.getDouble("price"));
                product.setStock(rs.getInt("stock"));
                product.setImageUrl(rs.getString("image_url"));
                product.setStatus(rs.getInt("status"));
                product.setMerchantName(rs.getString("merchant_name")); // 设置商家名称
                products.add(product);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return products;
    }
    
    // 新增：获取商家商品总数
    public int getProductCountByMerchantId(int merchantId) {
        String sql = "SELECT COUNT(*) as count FROM products WHERE merchant_id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, merchantId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("count");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return 0;
    }
    
    // 新增：根据商家ID和关键字搜索商品（仅匹配商品名称）
    public List<Product> searchProductsByMerchantIdAndKeyword(int merchantId, String keyword) {
        List<Product> products = new ArrayList<>();
        String sql = "SELECT p.*, m.shop_name AS merchant_name FROM products p " +
                     "LEFT JOIN merchants m ON p.merchant_id = m.id " +
                     "WHERE p.merchant_id = ? AND p.name LIKE ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            String searchKeyword = "%" + keyword + "%";
            stmt.setInt(1, merchantId);
            stmt.setString(2, searchKeyword);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Product product = new Product();
                product.setId(rs.getInt("id"));
                product.setMerchantId(rs.getInt("merchant_id"));
                product.setCategoryId(rs.getInt("category_id"));
                product.setName(rs.getString("name"));
                product.setDescription(rs.getString("description"));
                product.setPrice(rs.getDouble("price"));
                product.setStock(rs.getInt("stock"));
                product.setImageUrl(rs.getString("image_url"));
                product.setStatus(rs.getInt("status"));
                product.setMerchantName(rs.getString("merchant_name")); // 设置商家名称
                products.add(product);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        
        return products;
    }
    
    // 新增：创建商品
    public boolean create(Product product) {
        String sql = "INSERT INTO products (merchant_id, category_id, name, description, price, stock, image_url, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, product.getMerchantId());
            stmt.setInt(2, product.getCategoryId());
            stmt.setString(3, product.getName());
            stmt.setString(4, product.getDescription());
            stmt.setDouble(5, product.getPrice());
            stmt.setInt(6, product.getStock());
            stmt.setString(7, product.getImageUrl());
            stmt.setInt(8, product.getStatus());
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // 新增：更新商品
    public boolean update(Product product) {
        String sql = "UPDATE products SET category_id = ?, name = ?, description = ?, price = ?, stock = ?, image_url = ?, status = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, product.getCategoryId());
            stmt.setString(2, product.getName());
            stmt.setString(3, product.getDescription());
            stmt.setDouble(4, product.getPrice());
            stmt.setInt(5, product.getStock());
            stmt.setString(6, product.getImageUrl());
            stmt.setInt(7, product.getStatus());
            stmt.setInt(8, product.getId());
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // 新增：更新商品状态
    public boolean updateStatus(int productId, int status) {
        String sql = "UPDATE products SET status = ? WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, status);
            stmt.setInt(2, productId);
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // 新增：删除商品（软删除）
    public boolean delete(int productId) {
        String sql = "DELETE FROM products WHERE id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, productId);
            
            int rowsAffected = stmt.executeUpdate();
            return rowsAffected > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
    
    // 获取商品的平均评分
    public double getAverageRating(int productId) {
        String sql = "SELECT AVG(rating) as avg_rating FROM reviews WHERE product_id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, productId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getDouble("avg_rating");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        return 0.0;
    }
    
    // 获取商品的评价数
    public int getReviewCount(int productId) {
        String sql = "SELECT COUNT(*) as review_count FROM reviews WHERE product_id = ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, productId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return rs.getInt("review_count");
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        
        return 0;
    }
}