package com.ecommerce.controller.buyer;

import com.ecommerce.dao.CartDAO;
import com.ecommerce.model.CartItem;
import com.ecommerce.model.User;
import com.ecommerce.util.Pagination;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/buyer/cart")
public class CartServlet extends HttpServlet {
    
    private CartDAO cartDAO = new CartDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        // 分页参数
        int currentPage = 1;
        int pageSize = 10; // 每页10条记录
        
        try {
            String pageParam = request.getParameter("page");
            if (pageParam != null && !pageParam.isEmpty()) {
                currentPage = Integer.parseInt(pageParam);
            }
        } catch (NumberFormatException e) {
            currentPage = 1;
        }
        
        List<CartItem> cartItems = cartDAO.findCartItemsByBuyerId(user.getId(), currentPage, pageSize);
        int totalCartItems = cartDAO.getCartItemCount(user.getId());
        
        // 计算总金额
        double totalAmount = 0;
        for (CartItem item : cartItems) {
            totalAmount += item.getSubtotal();
        }
        
        // 创建分页对象
        Pagination pagination = new Pagination(currentPage, pageSize, totalCartItems);
        
        request.setAttribute("cartItems", cartItems);
        request.setAttribute("totalAmount", totalAmount);
        request.setAttribute("pagination", pagination);
        request.getRequestDispatcher("/buyer/cart.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        if ("add".equals(action)) {
            // 添加商品到购物车
            int productId = Integer.parseInt(request.getParameter("productId"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            
            cartDAO.addProductToCart(user.getId(), productId, quantity);
            response.sendRedirect(request.getContextPath() + "/product-detail?id=" + productId);
        } else if ("update".equals(action)) {
            // 更新购物车商品数量
            int productId = Integer.parseInt(request.getParameter("productId"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            
            if (quantity <= 0) {
                cartDAO.removeCartItem(user.getId(), productId);
            } else {
                cartDAO.updateCartItemQuantity(user.getId(), productId, quantity);
            }
            response.sendRedirect(request.getContextPath() + "/buyer/cart");
        } else if ("remove".equals(action)) {
            // 从购物车移除商品
            int productId = Integer.parseInt(request.getParameter("productId"));
            cartDAO.removeCartItem(user.getId(), productId);
            response.sendRedirect(request.getContextPath() + "/buyer/cart");
        } else if ("clear".equals(action)) {
            // 清空购物车
            cartDAO.clearCart(user.getId());
            response.sendRedirect(request.getContextPath() + "/buyer/cart");
        } else if ("checkoutSelected".equals(action)) {
            // 结算选中的商品
            checkoutSelected(request, response, user);
        }
    }
    
    // 处理选中商品结算
    private void checkoutSelected(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        try {
            // 获取选中的商品ID
            String[] selectedProductIds = request.getParameterValues("selectedProducts");
            
            if (selectedProductIds == null || selectedProductIds.length == 0) {
                response.sendRedirect(request.getContextPath() + "/buyer/cart?error=no_selected_products");
                return;
            }
            
            // 获取选中的商品项
            List<CartItem> selectedCartItems = getSelectedCartItems(user.getId(), selectedProductIds);
            
            if (selectedCartItems.isEmpty()) {
                response.sendRedirect(request.getContextPath() + "/buyer/cart?error=no_valid_products");
                return;
            }
            
            // 将选中的商品存储到session中
            HttpSession session = request.getSession();
            session.setAttribute("selectedCartItems", selectedCartItems);
            
            // 重定向到订单页面
            response.sendRedirect(request.getContextPath() + "/buyer/order");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/buyer/cart?error=checkout_failed");
        }
    }
    
    // 获取选中商品的购物车项
    private List<CartItem> getSelectedCartItems(int buyerId, String[] selectedProductIds) {
        List<CartItem> selectedItems = new ArrayList<>();
        // 获取所有购物车项（不分页）
        List<CartItem> allCartItems = cartDAO.findCartItemsByBuyerId(buyerId, 1, Integer.MAX_VALUE);
        
        // 将选中的商品ID转换为整数列表
        List<Integer> selectedIds = new ArrayList<>();
        for (String idStr : selectedProductIds) {
            try {
                selectedIds.add(Integer.parseInt(idStr));
            } catch (NumberFormatException e) {
                // 忽略无效的ID
            }
        }
        
        // 筛选出选中的商品
        for (CartItem item : allCartItems) {
            if (selectedIds.contains(item.getProduct().getId())) {
                selectedItems.add(item);
            }
        }
        
        return selectedItems;
    }
}