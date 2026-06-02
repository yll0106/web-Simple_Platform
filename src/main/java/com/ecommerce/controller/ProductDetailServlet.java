package com.ecommerce.controller;

import com.ecommerce.dao.ProductDAO;
import com.ecommerce.dao.ReviewDAO;
import com.ecommerce.model.Product;
import com.ecommerce.model.Review;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/product-detail")
public class ProductDetailServlet extends HttpServlet {
    
    private ProductDAO productDAO = new ProductDAO();
    private ReviewDAO reviewDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        try {
            reviewDAO = new ReviewDAO();
        } catch (Exception e) {
            System.err.println("Failed to initialize ReviewDAO: " + e.getMessage());
            reviewDAO = null;
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        try {
            int productId = Integer.parseInt(request.getParameter("id"));
            Product product = productDAO.findProductById(productId);
            
            if (product != null) {
                // 获取商品的评分信息
                double averageRating = 0.0;
                int reviewCount = 0;
                
                try {
                    averageRating = productDAO.getAverageRating(productId);
                    reviewCount = productDAO.getReviewCount(productId);
                } catch (Exception e) {
                    System.err.println("Error getting product ratings: " + e.getMessage());
                }
                
                product.setAverageRating(averageRating);
                product.setReviewCount(reviewCount);
                
                // 获取评价列表
                List<Review> reviews = new ArrayList<>();
                try {
                    if (reviewDAO != null) {
                        reviews = reviewDAO.getReviewsByProductId(productId);
                    }
                } catch (Exception e) {
                    System.err.println("Error getting product reviews: " + e.getMessage());
                }
                
                request.setAttribute("product", product);
                request.setAttribute("reviews", reviews);
                request.getRequestDispatcher("/product-detail.jsp").forward(request, response);
            } else {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
            }
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        } catch (Exception e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }
}