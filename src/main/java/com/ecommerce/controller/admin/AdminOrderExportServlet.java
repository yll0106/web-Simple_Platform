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
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/admin/order-export")
public class AdminOrderExportServlet extends HttpServlet {
    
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
        
        // 设置响应头，指定文件类型和名称
        response.setContentType("text/csv;charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=\"orders.csv\"");
        
        // 获取所有订单
        List<Order> orders = orderDAO.findAllOrders(1, Integer.MAX_VALUE);
        
        // 写入CSV文件头
        PrintWriter writer = response.getWriter();
        writer.println("订单ID,买家用户名,订单金额,订单状态,支付方式,配送地址,下单时间,备注");
        
        // 写入订单数据
        for (Order order : orders) {
            // 将订单状态转换为中文
            String statusChinese = convertStatusToChinese(order.getStatus());
            // 将支付方式转换为中文
            String paymentMethodChinese = convertPaymentMethodToChinese(order.getPaymentMethod());
            
            writer.printf("%d,%s,%.2f,%s,%s,\"%s\",\"%s\",\"%s\"%n",
                    order.getId(),
                    order.getBuyerUsername(),
                    order.getTotalAmount(),
                    statusChinese,
                    paymentMethodChinese,
                    order.getShippingAddress().replace("\"", "\"\""), // 转义引号
                    order.getFormattedCreatedAt(),
                    order.getNote() != null ? order.getNote().replace("\"", "\"\"") : "" // 转义引号
            );
        }
        
        writer.flush();
    }
    
    // 将订单状态转换为中文
    private String convertStatusToChinese(String status) {
        switch (status) {
            case "pending":
                return "待支付";
            case "paid":
                return "已支付";
            case "shipped":
                return "已发货";
            case "completed":
                return "已完成";
            case "cancelled":
                return "已取消";
            default:
                return status;
        }
    }
    
    // 将支付方式转换为中文
    private String convertPaymentMethodToChinese(String paymentMethod) {
        switch (paymentMethod) {
            case "alipay":
                return "支付宝";
            case "wechat":
                return "微信支付";
            default:
                return paymentMethod;
        }
    }
}