package com.ecommerce.model;

public class CartItem {
    private Product product;
    private int quantity;
    private double subtotal;
    
    public CartItem() {}
    
    public CartItem(Product product, int quantity) {
        this.product = product;
        this.quantity = quantity;
        this.subtotal = product.getPrice() * quantity;
    }
    
    // Getters and Setters
    public Product getProduct() {
        return product;
    }
    
    public void setProduct(Product product) {
        this.product = product;
    }
    
    public int getQuantity() {
        return quantity;
    }
    
    public void setQuantity(int quantity) {
        this.quantity = quantity;
        // 同时更新小计
        if (product != null) {
            this.subtotal = product.getPrice() * quantity;
        }
    }
    
    public double getSubtotal() {
        return subtotal;
    }
    
    public void setSubtotal(double subtotal) {
        this.subtotal = subtotal;
    }
    
    // 计算小计
    public void calculateSubtotal() {
        if (product != null && quantity > 0) {
            this.subtotal = product.getPrice() * quantity;
        }
    }
}