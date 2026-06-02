package com.ecommerce.controller.admin;

import com.ecommerce.dao.OrderDAO;
import com.ecommerce.model.Order;
import com.ecommerce.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/admin/order-action")
public class AdminOrderActionServlet extends HttpServlet {
    
    private OrderDAO orderDAO = new OrderDAO();
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");
        
        // 检查是否为管理员
        if (currentUser == null || !"admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        try {
            String action = request.getParameter("action");
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            
            boolean result = false;
            String message = "";
            
            switch (action) {
                case "updateStatus":
                    String status = request.getParameter("status");
                    result = orderDAO.updateOrderStatus(orderId, status);
                    if (!result) {
                        // 检查是否是因为订单属于已注销用户
                        Order order = orderDAO.findOrderById(orderId);
                        if (order != null && "已注销用户".equals(order.getBuyerUsername())) {
                            message = "无法修改已注销用户的订单状态";
                        } else {
                            message = "订单状态更新失败";
                        }
                    } else {
                        message = "订单状态更新成功";
                    }
                    break;
                    
                case "updateNote":
                    String note = request.getParameter("note");
                    result = orderDAO.updateOrderNote(orderId, note);
                    if (!result) {
                        // 检查是否是因为订单属于已注销用户
                        Order order = orderDAO.findOrderById(orderId);
                        if (order != null && "已注销用户".equals(order.getBuyerUsername())) {
                            message = "无法更新已注销用户的订单备注";
                        } else {
                            message = "订单备注更新失败";
                        }
                    } else {
                        message = "订单备注更新成功";
                    }
                    break;
                    
                case "cancelOrder":
                    result = orderDAO.cancelOrder(orderId);
                    if (!result) {
                        // 检查是否是因为订单属于已注销用户
                        Order cancelOrder = orderDAO.findOrderById(orderId);
                        if (cancelOrder != null && "已注销用户".equals(cancelOrder.getBuyerUsername())) {
                            message = "无法取消已注销用户的订单";
                        } else {
                            message = "订单取消失败，只有待支付或已支付的订单才能取消";
                        }
                    } else {
                        message = "订单取消成功";
                    }
                    break;
                    
                default:
                    message = "无效的操作";
                    break;
            }
            
            // 重定向回订单详情页并携带消息
            response.sendRedirect(request.getContextPath() + "/admin/order-detail?id=" + orderId + "&message=" + 
                               java.net.URLEncoder.encode(message, "UTF-8"));
        } catch (NumberFormatException e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/admin/orders?error=" + 
                               java.net.URLEncoder.encode("订单ID格式不正确", "UTF-8"));
        }
    }
}