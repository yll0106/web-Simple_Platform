package com.ecommerce.controller.buyer;

import com.ecommerce.dao.CartDAO;
import com.ecommerce.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/buyer/cart-item-count")
public class CartItemCountServlet extends HttpServlet {
    
    private CartDAO cartDAO = new CartDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        if (user == null) {
            response.getWriter().write("{\"count\": 0}");
            return;
        }
        
        try {
            int count = cartDAO.getCartItemCount(user.getId());
            response.getWriter().write("{\"count\": " + count + "}");
        } catch (Exception e) {
            e.printStackTrace();
            response.getWriter().write("{\"count\": 0}");
        }
    }
}