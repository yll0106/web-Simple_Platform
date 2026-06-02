package com.ecommerce.controller.admin;

import com.ecommerce.dao.OrderDAO;
import com.ecommerce.model.Order;
import com.ecommerce.model.OrderItem;
import com.ecommerce.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin/order-detail")
public class AdminOrderDetailServlet extends HttpServlet {
    
    private OrderDAO orderDAO = new OrderDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");
        
        // 检查是否为管理员
        if (currentUser == null || !"admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        // 获取页面参数，用于返回时保持分页状态
        String page = request.getParameter("page");
        if (page == null || page.isEmpty()) {
            page = "1";
        }
        
        // 获取筛选参数，用于返回时保持筛选状态
        String status = request.getParameter("status");
        String keyword = request.getParameter("keyword");
        
        request.setAttribute("page", page);
        request.setAttribute("status", status);
        request.setAttribute("keyword", keyword);
        
        try {
            int orderId = Integer.parseInt(request.getParameter("id"));
            
            // 获取订单信息
            Order order = orderDAO.findOrderById(orderId);
            
            if (order == null) {
                request.setAttribute("errorMessage", "订单不存在或已被删除。");
                request.getRequestDispatcher("/admin/orders.jsp").forward(request, response);
                return;
            }
            
            // 获取订单项
            List<OrderItem> orderItems = orderDAO.findOrderItemsByOrderId(orderId);
            
            request.setAttribute("order", order);
            request.setAttribute("orderItems", orderItems);
            request.getRequestDispatcher("/admin/order-detail.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "订单不存在或已被删除。");
            request.getRequestDispatcher("/admin/orders.jsp").forward(request, response);
        }
    }
}