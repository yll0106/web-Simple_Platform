package com.ecommerce.controller.buyer;

import com.ecommerce.dao.OrderDAO;
import com.ecommerce.dao.ReviewDAO;
import com.ecommerce.dao.BuyerDAO;
import com.ecommerce.model.Buyer;
import com.ecommerce.model.Order;
import com.ecommerce.model.OrderItem;
import com.ecommerce.model.Review;
import com.ecommerce.model.User;
import com.ecommerce.util.Pagination;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/buyer/review")
public class ReviewServlet extends HttpServlet {
    private OrderDAO orderDAO;
    private ReviewDAO reviewDAO;
    
    @Override
    public void init() throws ServletException {
        super.init();
        try {
            orderDAO = new OrderDAO();
        } catch (Exception e) {
            throw new ServletException("Failed to initialize OrderDAO", e);
        }
        
        try {
            reviewDAO = new ReviewDAO();
        } catch (Exception e) {
            System.err.println("Failed to initialize ReviewDAO: " + e.getMessage());
            e.printStackTrace();
            // 不抛出异常，而是将reviewDAO设置为null并在使用时检查
            reviewDAO = null;
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            HttpSession session = request.getSession();
            Object userObj = session.getAttribute("user");
            
            if (userObj == null) {
                response.sendRedirect(request.getContextPath() + "/login.jsp");
                return;
            }
            
            // 检查用户对象是否为User类型
            if (!(userObj instanceof User)) {
                response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "用户未授权访问此功能");
                return;
            }
            
            User user = (User) userObj;
            
            // 检查用户角色是否为买家
            if (!"buyer".equals(user.getRole())) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "只有买家可以访问此功能");
                return;
            }
            
            // 检查DAO是否初始化成功
            if (orderDAO == null) {
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "系统内部错误：订单服务不可用");
                return;
            }
            
            if (reviewDAO == null) {
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "系统内部错误：评价服务不可用");
                return;
            }
            
            // 创建Buyer对象（从数据库获取完整买家信息）
            BuyerDAO buyerDAO = new BuyerDAO();
            Buyer buyer = buyerDAO.findById(user.getId());
            
            // 如果在buyers表中找不到对应的买家记录，则创建一个默认的
            if (buyer == null) {
                buyer = new Buyer();
                buyer.setUserId(user.getId());
                buyer.setRealName("");
                buyer.setPhone("");
                buyerDAO.create(buyer);
                
                // 重新获取买家对象以确保ID正确
                buyer = buyerDAO.findById(user.getId());
            }
            
            String action = request.getParameter("action");
            if ("confirmReceipt".equals(action)) {
                // 确认收货页面
                showConfirmReceiptPage(request, response, buyer);
            } else if ("writeReview".equals(action)) {
                // 写评价页面
                showWriteReviewPage(request, response, buyer);
            } else {
                // 默认显示买家的所有评价
                showMyReviewsPage(request, response, user, buyer);
            }
        } catch (Exception e) {
            System.err.println("Error in doGet: " + e.getMessage());
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "处理请求时发生错误");
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        try {
            HttpSession session = request.getSession();
            Object userObj = session.getAttribute("user");
            
            if (userObj == null) {
                response.sendRedirect(request.getContextPath() + "/login.jsp");
                return;
            }
            
            // 检查用户对象是否为User类型
            if (!(userObj instanceof User)) {
                response.sendError(HttpServletResponse.SC_UNAUTHORIZED, "用户未授权访问此功能");
                return;
            }
            
            User user = (User) userObj;
            
            // 检查用户角色是否为买家
            if (!"buyer".equals(user.getRole())) {
                response.sendError(HttpServletResponse.SC_FORBIDDEN, "只有买家可以访问此功能");
                return;
            }
            
            // 检查DAO是否初始化成功
            if (orderDAO == null) {
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "系统内部错误：订单服务不可用");
                return;
            }
            
            if (reviewDAO == null) {
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "系统内部错误：评价服务不可用");
                return;
            }
            
            // 创建Buyer对象（从数据库获取完整买家信息）
            BuyerDAO buyerDAO = new BuyerDAO();
            Buyer buyer = buyerDAO.findById(user.getId());
            
            // 如果在buyers表中找不到对应的买家记录，则创建一个默认的
            if (buyer == null) {
                buyer = new Buyer();
                buyer.setUserId(user.getId());
                buyer.setRealName("");
                buyer.setPhone("");
                buyerDAO.create(buyer);
                
                // 重新获取买家对象以确保ID正确
                buyer = buyerDAO.findById(user.getId());
            }
            
            String action = request.getParameter("action");
            if ("confirmReceipt".equals(action)) {
                // 处理确认收货
                handleConfirmReceipt(request, response, buyer);
            } else if ("writeReview".equals(action)) {
                // 处理写评价
                handleWriteReview(request, response, buyer);
            } else {
                // 如果没有指定action，则重定向到订单列表
                response.sendRedirect(request.getContextPath() + "/buyer/orders");
            }
        } catch (Exception e) {
            System.err.println("Error in doPost: " + e.getMessage());
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "处理请求时发生错误");
        }
    }
    
    // 显示确认收货页面
    private void showConfirmReceiptPage(HttpServletRequest request, HttpServletResponse response, Buyer buyer) 
            throws ServletException, IOException {
        try {
            int orderId = Integer.parseInt(request.getParameter("id")); // 注意这里从"id"参数获取订单ID
            
            // 检查订单是否存在且属于当前买家
            Order order = orderDAO.findOrderById(orderId);
            if (order == null || order.getBuyerId() != buyer.getUserId()) {
                // 如果订单不存在，重定向到订单列表
                response.sendRedirect(request.getContextPath() + "/buyer/orders");
                return;
            }
            
            // 检查订单状态是否为已发货
            if (!"shipped".equals(order.getStatus())) {
                // 如果订单状态不是已发货，重定向到订单详情页面
                response.sendRedirect(request.getContextPath() + "/buyer/order-detail?id=" + orderId);
                return;
            }
            
            // 获取订单项
            List<OrderItem> orderItems = orderDAO.findOrderItemsByOrderId(orderId);
            
            request.setAttribute("order", order);
            request.setAttribute("orderItems", orderItems);
            request.getRequestDispatcher("/buyer/confirm-receipt.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            System.err.println("Invalid order ID format: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/buyer/orders");
        } catch (Exception e) {
            System.err.println("Error showing confirm receipt page: " + e.getMessage());
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/buyer/orders");
        }
    }
    
    // 处理确认收货
    private void handleConfirmReceipt(HttpServletRequest request, HttpServletResponse response, Buyer buyer) 
            throws IOException {
        try {
            // 检查用户是否被冻结
            User user = (User) request.getSession().getAttribute("user");
            if (user != null && user.getStatus() == 0) {
                // 如果用户被冻结，重定向到订单列表并显示错误信息
                String errorMessage = URLEncoder.encode("您的账户已被冻结，无法进行此操作", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/buyer/orders?status=shipped&error=" + errorMessage);
                return;
            }
            
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            
            // 检查订单是否存在且属于当前买家
            Order order = orderDAO.findOrderById(orderId);
            if (order == null || order.getBuyerId() != buyer.getUserId()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            
            // 检查订单状态是否为已发货
            if (!"shipped".equals(order.getStatus())) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "订单状态不是已发货，无法确认收货");
                return;
            }
            
            // 确认收货
            boolean success = orderDAO.confirmReceipt(orderId);
            if (success) {
                response.sendRedirect(request.getContextPath() + "/buyer/review?action=writeReview&orderId=" + orderId);
            } else {
                response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "确认收货失败");
            }
        } catch (NumberFormatException e) {
            System.err.println("Invalid order ID format: " + e.getMessage());
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "订单ID格式不正确");
        } catch (Exception e) {
            System.err.println("Error confirming receipt: " + e.getMessage());
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "确认收货时发生错误");
        }
    }
    
    // 显示写评价页面
    private void showWriteReviewPage(HttpServletRequest request, HttpServletResponse response, Buyer buyer) 
            throws ServletException, IOException {
        try {
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            
            // 检查订单是否存在且属于当前买家
            Order order = orderDAO.findOrderById(orderId);
            if (order == null || order.getBuyerId() != buyer.getUserId()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            
            // 检查订单状态是否为已完成
            if (!"completed".equals(order.getStatus())) {
                response.sendError(HttpServletResponse.SC_BAD_REQUEST, "订单尚未完成，无法评价");
                return;
            }
            
            // 获取订单项
            List<OrderItem> orderItems = orderDAO.findOrderItemsByOrderId(orderId);
            
            // 检查哪些订单项已经被评价过
            if (reviewDAO != null) {
                for (OrderItem item : orderItems) {
                    boolean isReviewed = reviewDAO.hasReviewed(buyer.getId(), item.getProductId(), item.getId());
                    item.setReviewed(isReviewed);
                }
            }
            
            request.setAttribute("order", order);
            request.setAttribute("orderItems", orderItems);
            request.getRequestDispatcher("/buyer/write-review.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            System.err.println("Invalid order ID format: " + e.getMessage());
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "订单ID格式不正确");
        } catch (Exception e) {
            System.err.println("Error showing write review page: " + e.getMessage());
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "显示写评价页面时发生错误");
        }
    }
    
    // 处理写评价
    private void handleWriteReview(HttpServletRequest request, HttpServletResponse response, Buyer buyer) 
            throws IOException {
        try {
            // 检查用户是否被冻结
            User user = (User) request.getSession().getAttribute("user");
            if (user != null && user.getStatus() == 0) {
                // 如果用户被冻结，重定向到订单列表并显示错误信息
                String errorMessage = URLEncoder.encode("您的账户已被冻结，无法进行此操作", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/buyer/orders?status=completed&error=" + errorMessage);
                return;
            }
            
            int orderId = Integer.parseInt(request.getParameter("orderId"));
            int orderItemId = Integer.parseInt(request.getParameter("orderItemId"));
            int rating = Integer.parseInt(request.getParameter("rating"));
            String comment = request.getParameter("comment");
            
            // 检查订单是否存在且属于当前买家
            Order order = orderDAO.findOrderById(orderId);
            if (order == null || order.getBuyerId() != buyer.getUserId()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            
            // 检查订单状态是否为已完成
            if (!"completed".equals(order.getStatus())) {
                // 重定向回写评价页面并携带错误信息
                response.sendRedirect(request.getContextPath() + "/buyer/review?action=writeReview&orderId=" + orderId + "&error=订单尚未完成，无法评价");
                return;
            }
            
            // 获取商品ID
            int productId;
            try {
                productId = Integer.parseInt(request.getParameter("productId"));
            } catch (NumberFormatException e) {
                // 重定向回写评价页面并携带错误信息
                response.sendRedirect(request.getContextPath() + "/buyer/review?action=writeReview&orderId=" + orderId + "&error=商品ID格式不正确");
                return;
            }
            
            // 确保买家在buyers表中存在，并获取真实的买家ID
            BuyerDAO buyerDAO = new BuyerDAO();
            buyerDAO.ensureBuyerExists(buyer.getUserId());
            Buyer actualBuyer = buyerDAO.findById(buyer.getUserId());
            
            // 检查是否已经评价过该订单项（检查完整唯一性约束）
            if (reviewDAO != null && reviewDAO.hasReviewed(actualBuyer.getId(), productId, orderItemId)) {
                // 重定向回写评价页面并携带错误信息
                response.sendRedirect(request.getContextPath() + "/buyer/review?action=writeReview&orderId=" + orderId + "&error=您已经评价过该商品");
                return;
            }
            
            // 检查评分是否合法
            if (rating < 1 || rating > 5) {
                // 重定向回写评价页面并携带错误信息
                response.sendRedirect(request.getContextPath() + "/buyer/review?action=writeReview&orderId=" + orderId + "&error=评分必须在1-5之间");
                return;
            }
            
            // 创建评价对象
            Review review = new Review();
            review.setProductId(productId);
            review.setBuyerId(actualBuyer.getId()); // 使用buyers表中的真实ID
            review.setOrderItemId(orderItemId);
            review.setRating(rating);
            review.setComment(comment != null ? comment : "");
            
            // 保存评价
            boolean success = reviewDAO != null ? reviewDAO.addReview(review) : false;
            if (success) {
                response.sendRedirect(request.getContextPath() + "/buyer/review?success=true");
            } else {
                // 重定向回写评价页面并携带错误信息
                response.sendRedirect(request.getContextPath() + "/buyer/review?action=writeReview&orderId=" + orderId + "&error=评价提交失败");
            }
        } catch (NumberFormatException e) {
            System.err.println("Invalid parameter format: " + e.getMessage());
            e.printStackTrace();
            // 重定向回写评价页面并携带错误信息
            response.sendRedirect(request.getContextPath() + "/buyer/review?action=writeReview&orderId=" + request.getParameter("orderId") + "&error=参数格式不正确");
        } catch (Exception e) {
            System.err.println("Error handling write review: " + e.getMessage());
            e.printStackTrace();
            // 重定向回写评价页面并携带错误信息
            response.sendRedirect(request.getContextPath() + "/buyer/review?action=writeReview&orderId=" + request.getParameter("orderId") + "&error=处理评价时发生错误");
        }
    }
    
    // 显示我的评价页面
    private void showMyReviewsPage(HttpServletRequest request, HttpServletResponse response, User user, Buyer buyer) 
            throws ServletException, IOException {
        try {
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
            
            List<Review> reviews = new ArrayList<Review>();
            int totalReviews = 0;
            if (reviewDAO != null) {
                // 使用buyers表的ID来查询评价
                reviews = reviewDAO.getReviewsByBuyerId(buyer.getId(), currentPage, pageSize);
                totalReviews = reviewDAO.getReviewCountByBuyerId(buyer.getId());
            }
            
            // 创建分页对象
            Pagination pagination = new Pagination(currentPage, pageSize, totalReviews);
            
            request.setAttribute("reviews", reviews != null ? reviews : new ArrayList<Review>());
            request.setAttribute("pagination", pagination);
            request.getRequestDispatcher("/buyer/my-reviews.jsp").forward(request, response);
        } catch (Exception e) {
            System.err.println("Error showing my reviews page: " + e.getMessage());
            e.printStackTrace();
            throw new ServletException("显示我的评价页面时发生错误", e);
        }
    }
}