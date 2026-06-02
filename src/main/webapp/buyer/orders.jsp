<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>我的订单 - 简易电商平台</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .product-image {
            width: 50px;
            height: 50px;
            object-fit: cover;
        }
        .product-info {
            display: flex;
            align-items: center;
        }
        .order-products {
            max-height: 100px;
            overflow-y: auto;
        }
        .btn-sm {
            padding: 0.25rem 0.5rem;
            font-size: 0.875rem;
            border-radius: 0.2rem;
        }
    </style>
</head>
<body>
    <!-- 导航栏 -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container">
            <a class="navbar-brand" href="${pageContext.request.contextPath}/products">简易电商平台</a>
            <div class="navbar-nav ms-auto">
                <c:if test="${not empty user}">
                    <span class="navbar-text me-3">欢迎, ${user.username}!</span>
                    <a class="btn btn-outline-light" href="#" onclick="logout()">退出</a>
                </c:if>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <div class="row">
            <!-- 侧边栏，已使用统一导航菜单 -->
            <%@ include file="buyer-sidebar.jsp" %>
            <!-- 主内容区 -->
            <div class="col-md-9">
                <!-- 账户冻结提示 -->
                <c:if test="${not empty user and user.status == 0}">
                    <div class="alert alert-warning">
                        <p><strong>账户冻结提醒：</strong>您的账户已被冻结，无法进行购物等操作。</p>
                        <p>您可以前往<a href="${pageContext.request.contextPath}/buyer/profile">个人信息页面</a>查看详细信息并提交解冻申诉。</p>
                    </div>
                </c:if>
                
                <div class="card">
                    <div class="card-header">
                        <h4>我的订单</h4>
                    </div>
                    <div class="card-body">
                        <!-- 显示成功消息 -->
                        <c:if test="${not empty param.message}">
                            <div class="alert alert-success alert-dismissible fade show" role="alert">
                                ${param.message}
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                        </c:if>
                        
                        <!-- 显示错误消息 -->
                        <c:if test="${not empty param.error}">
                            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                ${param.error}
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                        </c:if>
                        
                        <!-- 订单状态分类标签 -->
                        <div class="mb-3">
                            <ul class="nav nav-tabs">
                                <li class="nav-item">
                                    <a class="nav-link ${param.status == 'pending' ? 'active' : ''}" 
                                       href="?status=pending">待支付</a>
                                </li>
                                <li class="nav-item">
                                    <a class="nav-link ${param.status == 'paid' ? 'active' : ''}" 
                                       href="?status=paid">已支付</a>
                                </li>
                                <li class="nav-item">
                                    <a class="nav-link ${param.status == 'shipped' ? 'active' : ''}" 
                                       href="?status=shipped">已发货</a>
                                </li>
                                <li class="nav-item">
                                    <a class="nav-link ${param.status == 'completed' ? 'active' : ''}" 
                                       href="?status=completed">已完成</a>
                                </li>
                            </ul>
                        </div>
                        
                        <c:if test="${empty orders}">
                            <div class="alert alert-info">
                                <p>您还没有订单。</p>
                                <a href="${pageContext.request.contextPath}/products" class="btn btn-primary">去购物</a>
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty orders}">
                            <div class="table-responsive">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>订单号</th>
                                            <th>商品信息</th>
                                            <th>订单金额</th>
                                            <th>下单时间</th>
                                            <th>操作</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="order" items="${orders}">
                                            <tr>
                                                <td>${order.id}</td>
                                                <td>
                                                    <div class="order-products">
                                                        <c:forEach var="item" items="${order.orderItems}" varStatus="loop">
                                                            <div class="product-info mb-1">
                                                                <c:if test="${not empty item.product.imageUrl}">
                                                                    <img src="${pageContext.request.contextPath}/${item.product.imageUrl}" 
                                                                         alt="${item.product.name}" class="product-image me-2">
                                                                </c:if>
                                                                <c:if test="${empty item.product.imageUrl}">
                                                                    <div class="placeholder-image me-2" style="width: 50px; height: 50px; background-color: #ddd; display: inline-block;"></div>
                                                                </c:if>
                                                                <span>${item.product.name} × ${item.quantity}</span>
                                                                <c:if test="${param.status == 'completed'}">
                                                                    <c:choose>
                                                                        <c:when test="${item.reviewed}">
                                                                            <span class="badge bg-success ms-2">已评价</span>
                                                                        </c:when>
                                                                        <c:otherwise>
                                                                            <span class="badge bg-warning ms-2">未评价</span>
                                                                        </c:otherwise>
                                                                    </c:choose>
                                                                </c:if>
                                                            </div>
                                                            <c:if test="${!loop.last}"><hr></c:if>
                                                        </c:forEach>
                                                    </div>
                                                </td>
                                                <td>¥${order.totalAmount}</td>
                                                <td>${order.formattedCreatedAt}</td>
                                                <td>
                                                    <a href="${pageContext.request.contextPath}/buyer/order-detail?id=${order.id}&status=${param.status}&page=${pagination.currentPage}" 
                                                       class="btn btn-sm btn-outline-primary">查看详情</a>
                                                    <c:if test="${order.status == 'pending' and user.status != 0}">
                                                        <a href="${pageContext.request.contextPath}/buyer/payment?orderId=${order.id}" 
                                                           class="btn btn-sm btn-success">立即支付</a>
                                                    </c:if>
                                                    <c:if test="${order.status == 'pending' and user.status == 0}">
                                                        <button type="button" class="btn btn-sm btn-success" disabled>立即支付</button>
                                                    </c:if>
                                                    <c:if test="${order.status == 'shipped' and user.status != 0}">
                                                        <a href="${pageContext.request.contextPath}/buyer/review?action=confirmReceipt&id=${order.id}&page=${pagination.currentPage}" 
                                                           class="btn btn-sm btn-primary">确认收货</a>
                                                    </c:if>
                                                    <c:if test="${order.status == 'shipped' and user.status == 0}">
                                                        <button type="button" class="btn btn-sm btn-primary" disabled>确认收货</button>
                                                    </c:if>
                                                    <c:if test="${order.status == 'completed'}">
                                                        <c:set var="allReviewed" value="true"/>
                                                        <c:forEach var="item" items="${order.orderItems}">
                                                            <c:if test="${!item.reviewed}">
                                                                <c:set var="allReviewed" value="false"/>
                                                            </c:if>
                                                        </c:forEach>
                                                        
                                                        <c:if test="${allReviewed}">
                                                            <span class="text-success">已全部评价</span>
                                                        </c:if>
                                                        <c:if test="${!allReviewed and user.status != 0}">
                                                            <a href="${pageContext.request.contextPath}/buyer/review?action=writeReview&orderId=${order.id}&page=${pagination.currentPage}" 
                                                               class="btn btn-sm btn-info">评价</a>
                                                        </c:if>
                                                        <c:if test="${!allReviewed and user.status == 0}">
                                                            <button type="button" class="btn btn-sm btn-info" disabled>评价</button>
                                                        </c:if>
                                                    </c:if>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                                
                                <!-- 分页控件 -->
                                <c:if test="${not empty pagination and pagination.totalPages > 1}">
                                    <nav aria-label="订单分页导航">
                                        <ul class="pagination justify-content-center">
                                            <!-- 首页 -->
                                            <c:if test="${pagination.currentPage > 1}">
                                                <li class="page-item">
                                                    <a class="page-link" href="?page=1&status=${param.status}" aria-label="首页">
                                                        <span aria-hidden="true">首页</span>
                                                    </a>
                                                </li>
                                            </c:if>
                                            
                                            <!-- 上一页 -->
                                            <li class="page-item ${!pagination.hasPrevious() ? 'disabled' : ''}">
                                                <a class="page-link ${!pagination.hasPrevious() ? 'disabled' : ''}" 
                                                   href="?page=${pagination.previousPage}&status=${param.status}" 
                                                   aria-label="上一页"
                                                   ${!pagination.hasPrevious() ? 'tabindex="-1" aria-disabled="true"' : ''}>
                                                    <span aria-hidden="true">上一页</span>
                                                </a>
                                            </li>
                                            
                                            <!-- 页码 -->
                                            <c:forEach var="pageNum" items="${pagination.pageRange}">
                                                <li class="page-item ${pageNum == pagination.currentPage ? 'active' : ''}">
                                                    <a class="page-link" href="?page=${pageNum}&status=${param.status}">${pageNum}</a>
                                                </li>
                                            </c:forEach>
                                            
                                            <!-- 下一页 -->
                                            <li class="page-item ${!pagination.hasNext() ? 'disabled' : ''}">
                                                <a class="page-link ${!pagination.hasNext() ? 'disabled' : ''}" 
                                                   href="?page=${pagination.nextPage}&status=${param.status}" 
                                                   aria-label="下一页"
                                                   ${!pagination.hasNext() ? 'tabindex="-1" aria-disabled="true"' : ''}>
                                                    <span aria-hidden="true">下一页</span>
                                                </a>
                                            </li>
                                            
                                            <!-- 末页 -->
                                            <c:if test="${pagination.currentPage < pagination.totalPages}">
                                                <li class="page-item">
                                                    <a class="page-link" href="?page=${pagination.totalPages}&status=${param.status}" aria-label="末页">
                                                        <span aria-hidden="true">末页</span>
                                                    </a>
                                                </li>
                                            </c:if>
                                        </ul>
                                    </nav>
                                </c:if>
                            </div>
                        </c:if>
                        
                        <c:if test="${empty orders and pagination.totalPages <= 0}">
                            <div class="alert alert-info">
                                <p>暂无订单</p>
                            </div>
                        </c:if>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    
    <script>
        function logout() {
            if (confirm("确定要退出登录吗？")) {
                window.location.href = "${pageContext.request.contextPath}/logout";
            }
        }
    </script>
</body>
</html>