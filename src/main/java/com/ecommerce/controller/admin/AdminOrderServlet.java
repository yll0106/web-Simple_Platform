package com.ecommerce.controller.admin;

import com.ecommerce.dao.OrderDAO;
import com.ecommerce.model.Order;
import com.ecommerce.model.OrderItem;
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
import java.util.Map;

@WebServlet("/admin/orders")
public class AdminOrderServlet extends HttpServlet {
    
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
        
        // 获取统计信息
        int totalOrders = orderDAO.getTotalOrderCount();
        double totalRevenue = orderDAO.getTotalRevenue();
        Map<String, Integer> statusCountMap = orderDAO.getOrderCountByStatus();
        
        request.setAttribute("totalOrders", totalOrders);
        request.setAttribute("totalRevenue", totalRevenue);
        request.setAttribute("statusCountMap", statusCountMap);
        
        // 分页参数
        int currentPage = 1;
        int pageSize = 10; // 每页显示10条记录
        
        try {
            String pageParam = request.getParameter("page");
            if (pageParam != null && !pageParam.isEmpty()) {
                currentPage = Integer.parseInt(pageParam);
            }
        } catch (NumberFormatException e) {
            currentPage = 1;
        }
        
        // 获取筛选参数
        String status = request.getParameter("status");
        String keyword = request.getParameter("keyword");
        
        List<Order> orders;
        int orderCount;
        
        // 根据是否有筛选条件调用不同的方法
        if (status != null && !status.isEmpty()) {
            if (keyword != null && !keyword.isEmpty()) {
                // 既有状态筛选又有关键字搜索
                orders = orderDAO.findOrdersByStatusAndKeyword(status, keyword, currentPage, pageSize);
                orderCount = orderDAO.getOrderCountByStatusAndKeyword(status, keyword);
            } else {
                // 只有状态筛选
                orders = orderDAO.findOrdersByStatus(status, currentPage, pageSize);
                orderCount = orderDAO.getOrderCountByStatus(status);
            }
        } else {
            if (keyword != null && !keyword.isEmpty()) {
                // 只有关键字搜索
                orders = orderDAO.findOrdersByKeyword(keyword, currentPage, pageSize);
                orderCount = orderDAO.getOrderCountByKeyword(keyword);
            } else {
                // 无筛选条件，获取所有订单
                orders = orderDAO.findAllOrders(currentPage, pageSize);
                orderCount = orderDAO.getAllOrdersCount();
            }
        }
        
        // 创建分页对象
        Pagination pagination = new Pagination(currentPage, pageSize, orderCount);
        
        // 为每个订单获取订单项
        for (Order order : orders) {
            List<OrderItem> orderItems = orderDAO.findOrderItemsByOrderId(order.getId());
            order.setOrderItems(orderItems);
        }
        
        request.setAttribute("orders", orders);
        request.setAttribute("pagination", pagination);
        request.setAttribute("status", status);
        request.setAttribute("keyword", keyword);
        request.getRequestDispatcher("/admin/orders.jsp").forward(request, response);
    }
}