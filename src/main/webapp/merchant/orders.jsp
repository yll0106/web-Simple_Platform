<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>订单管理 - 简易电商平台</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <!-- 导航栏 -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-success">
        <div class="container">
            <a class="navbar-brand" href="${pageContext.request.contextPath}/merchant/dashboard">商家后台</a>
            <div class="navbar-nav ms-auto">
                <c:if test="${not empty user}">
                    <span class="navbar-text me-3">欢迎, ${user.username}!</span>
                    <a class="btn btn-outline-light" href="#" onclick="logout()">退出</a>
                </c:if>
            </div>
        </div>
    </nav>

    <div class="container-fluid mt-4">
        <div class="row">
            <!-- 侧边栏，已使用统一导航菜单 -->
            <%@ include file="merchant-sidebar.jsp" %>
            <!-- 主内容区 -->
            <div class="col-md-9">
                <!-- 账户冻结提示 -->
                <c:if test="${not empty user and user.status == 0}">
                    <div class="alert alert-warning">
                        <p><strong>账户冻结提醒：</strong>您的账户已被冻结，无法进行订单管理等操作。</p>
                        <p>您可以前往<a href="${pageContext.request.contextPath}/merchant/profile">商家信息页面</a>查看详细信息并提交解冻申诉。</p>
                    </div>
                </c:if>
                
                <div class="card">
                    <div class="card-header">
                        <h4>订单管理</h4>
                    </div>
                    <div class="card-body">
                        <c:if test="${not empty param.success}">
                            <div class="alert alert-success">${param.success}</div>
                        </c:if>
                        
                        <c:if test="${not empty param.error}">
                            <div class="alert alert-danger">${param.error}</div>
                        </c:if>
                        
                        <!-- 订单状态分类标签 -->
                        <div class="mb-3">
                            <ul class="nav nav-tabs">
                                <li class="nav-item">
                                    <a class="nav-link ${param.status == 'paid' ? 'active' : ''}" 
                                       href="?status=paid">待发货<c:if test="${pendingOrderCount > 0}"><span class="badge bg-danger ms-1">${pendingOrderCount}</span></c:if></a>
                                </li>
                                <li class="nav-item">
                                    <a class="nav-link ${param.status == 'shipped' ? 'active' : ''}" 
                                       href="?status=shipped">已发货</a>
                                </li>
                            </ul>
                        </div>
                        
                        <c:if test="${empty orders}">
                            <div class="alert alert-info">暂无订单。</div>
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
                                                                ${item.product.name} × ${item.quantity}
                                                                <c:if test="${!loop.last}"><br></c:if>
                                                            </div>
                                                        </c:forEach>
                                                    </div>
                                                </td>
                                                <td>¥${order.totalAmount}</td>
                                                <td>${order.formattedCreatedAt}</td>
                                                <td>
                                                    <c:if test="${order.status == 'paid' and user.status != 0}">
                                                        <form action="${pageContext.request.contextPath}/merchant/orders" method="post" class="d-inline">
                                                            <input type="hidden" name="action" value="ship">
                                                            <input type="hidden" name="orderId" value="${order.id}">
                                                            <button type="submit" class="btn btn-sm btn-success" 
                                                                    onclick="return confirm('确定要标记为已发货吗？')">发货</button>
                                                        </form>
                                                    </c:if>
                                                    <c:if test="${order.status == 'paid' and user.status == 0}">
                                                        <button type="button" class="btn btn-sm btn-success" disabled>发货</button>
                                                    </c:if>
                                                    <a href="${pageContext.request.contextPath}/merchant/order-detail?id=${order.id}&status=${param.status}&page=${pagination.currentPage}" class="btn btn-sm btn-info">查看详情</a>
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
                                            <c:if test="${pagination.hasPrevious()}">
                                                <li class="page-item">
                                                    <a class="page-link" href="?page=${pagination.previousPage}&status=${param.status}" aria-label="上一页">
                                                        <span aria-hidden="true">上一页</span>
                                                    </a>
                                                </li>
                                            </c:if>
                                            
                                            <!-- 页码 -->
                                            <c:forEach var="pageNum" items="${pagination.pageRange}">
                                                <li class="page-item ${pageNum eq pagination.currentPage ? 'active' : ''}">
                                                    <a class="page-link" href="?page=${pageNum}&status=${param.status}">${pageNum}</a>
                                                </li>
                                            </c:forEach>
                                            
                                            <!-- 下一页 -->
                                            <c:if test="${pagination.hasNext()}">
                                                <li class="page-item">
                                                    <a class="page-link" href="?page=${pagination.nextPage}&status=${param.status}" aria-label="下一页">
                                                        <span aria-hidden="true">下一页</span>
                                                    </a>
                                                </li>
                                            </c:if>
                                            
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
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    
    <script>
        function logout() {
            if (confirm('确定要退出登录吗？')) {
                window.location.href = '${pageContext.request.contextPath}/logout';
            }
        }
    </script>
</body>
</html>