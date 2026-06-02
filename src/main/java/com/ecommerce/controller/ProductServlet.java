package com.ecommerce.controller;

import com.ecommerce.dao.CategoryDAO;
import com.ecommerce.dao.ProductDAO;
import com.ecommerce.model.Category;
import com.ecommerce.model.Product;
import com.ecommerce.model.User;
import com.ecommerce.util.Pagination;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/products")
public class ProductServlet extends HttpServlet {
    
    private ProductDAO productDAO = new ProductDAO();
    private CategoryDAO categoryDAO = new CategoryDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        request.setAttribute("user", user); // 确保在JSP中可以访问用户信息
        
        // 获取所有分类
        List<Category> categories = categoryDAO.findAllCategories();
        request.setAttribute("categories", categories);
        
        // 分页参数
        int currentPage = 1;
        int pageSize = 6; // 每页显示6个商品
        
        try {
            String pageParam = request.getParameter("page");
            if (pageParam != null && !pageParam.isEmpty()) {
                currentPage = Integer.parseInt(pageParam);
            }
        } catch (NumberFormatException e) {
            currentPage = 1;
        }
        
        String categoryIdStr = request.getParameter("categoryId");
        String keyword = request.getParameter("keyword");
        
        List<Product> products;
        Category selectedCategory = null;
        int totalProducts = 0;
        
        if (keyword != null && !keyword.trim().isEmpty()) {
            // 根据关键词搜索商品（分页）
            products = productDAO.searchActiveProducts(keyword.trim(), currentPage, pageSize);
            totalProducts = productDAO.getTotalActiveProductsCountByKeyword(keyword.trim());
            request.setAttribute("keyword", keyword.trim());
        } else if (categoryIdStr != null && !categoryIdStr.isEmpty()) {
            // 根据分类筛选商品（分页）
            try {
                int categoryId = Integer.parseInt(categoryIdStr);
                products = productDAO.findActiveProductsByCategory(categoryId, currentPage, pageSize);
                totalProducts = productDAO.getTotalActiveProductsCountByCategory(categoryId);
                selectedCategory = categoryDAO.findCategoryById(categoryId);
            } catch (NumberFormatException e) {
                // 如果分类ID无效，则显示所有商品（分页）
                products = productDAO.findAllActiveProducts(currentPage, pageSize);
                totalProducts = productDAO.getTotalActiveProductsCount();
            }
        } else {
            // 显示所有商品（分页）
            products = productDAO.findAllActiveProducts(currentPage, pageSize);
            totalProducts = productDAO.getTotalActiveProductsCount();
        }
        
        // 创建分页对象
        Pagination pagination = new Pagination(currentPage, pageSize, totalProducts);
        
        request.setAttribute("products", products);
        request.setAttribute("selectedCategory", selectedCategory);
        request.setAttribute("pagination", pagination);
        
        request.getRequestDispatcher("/products.jsp").forward(request, response);
    }
}