<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>订单管理 - 管理员后台</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <div class="container-fluid">
        <!-- 导航栏 -->
        <nav class="navbar navbar-expand-lg navbar-dark bg-dark">
            <div class="container-fluid">
                <a class="navbar-brand" href="${pageContext.request.contextPath}/admin/users">管理员后台</a>
                <div class="navbar-nav ms-auto">
                    <span class="navbar-text me-3">欢迎, ${user.username}!</span>
                    <a class="btn btn-outline-light" href="${pageContext.request.contextPath}/logout">退出</a>
                </div>
            </div>
        </nav>
        
        <div class="row mt-4">
            <%@ include file="admin-sidebar.jsp" %>
            
            <!-- 主内容区 -->
            <div class="col-md-9">
                <div class="card">
                    <div class="card-header d-flex justify-content-between align-items-center">
                        <h4 class="mb-0">订单管理</h4>
                        <a href="${pageContext.request.contextPath}/admin/order-export" class="btn btn-success">导出订单</a>
                    </div>
                    <div class="card-body">
                        <!-- 统计信息 -->
                        <div class="row mb-4">
                            <div class="col-md-4">
                                <div class="card text-white bg-primary">
                                    <div class="card-body">
                                        <h5 class="card-title">总订单数</h5>
                                        <p class="card-text display-6">${totalOrders}</p>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="card text-white bg-success">
                                    <div class="card-body">
                                        <h5 class="card-title">总销售额</h5>
                                        <p class="card-text display-6">¥${totalRevenue}</p>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="card text-white bg-info">
                                    <div class="card-body">
                                        <h5 class="card-title">待处理订单</h5>
                                        <p class="card-text display-6">${statusCountMap['pending'] != null ? statusCountMap['pending'] : 0}</p>
                                    </div>
                                </div>
                            </div>
                        </div>
                        
                        <!-- 状态统计卡片 -->
                        <div class="row mb-4">
                            <div class="col-md-2">
                                <div class="card border-primary">
                                    <div class="card-body text-center">
                                        <h6 class="card-title">待支付</h6>
                                        <p class="card-text fw-bold">${statusCountMap['pending'] != null ? statusCountMap['pending'] : 0}</p>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-2">
                                <div class="card border-success">
                                    <div class="card-body text-center">
                                        <h6 class="card-title">已支付</h6>
                                        <p class="card-text fw-bold">${statusCountMap['paid'] != null ? statusCountMap['paid'] : 0}</p>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-2">
                                <div class="card border-info">
                                    <div class="card-body text-center">
                                        <h6 class="card-title">已发货</h6>
                                        <p class="card-text fw-bold">${statusCountMap['shipped'] != null ? statusCountMap['shipped'] : 0}</p>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-2">
                                <div class="card border-secondary">
                                    <div class="card-body text-center">
                                        <h6 class="card-title">已完成</h6>
                                        <p class="card-text fw-bold">${statusCountMap['completed'] != null ? statusCountMap['completed'] : 0}</p>
                                    </div>
                                </div>
                            </div>
                            <div class="col-md-2">
                                <div class="card border-danger">
                                    <div class="card-body text-center">
                                        <h6 class="card-title">已取消</h6>
                                        <p class="card-text fw-bold">${statusCountMap['cancelled'] != null ? statusCountMap['cancelled'] : 0}</p>
                                    </div>
                                </div>
                            </div>
                        </div>
                        
                        <!-- 搜索表单 -->
                        <form class="row g-3 mb-4" method="get" action="${pageContext.request.contextPath}/admin/orders">
                            <div class="col-md-4">
                                <input type="text" class="form-control" name="keyword" placeholder="订单号或买家用户名" value="${keyword}">
                            </div>
                            <div class="col-md-3">
                                <select class="form-select" name="status">
                                    <option value="">所有状态</option>
                                    <option value="pending" ${status == 'pending' ? 'selected' : ''}>待支付</option>
                                    <option value="paid" ${status == 'paid' ? 'selected' : ''}>已支付</option>
                                    <option value="shipped" ${status == 'shipped' ? 'selected' : ''}>已发货</option>
                                    <option value="completed" ${status == 'completed' ? 'selected' : ''}>已完成</option>
                                    <option value="cancelled" ${status == 'cancelled' ? 'selected' : ''}>已取消</option>
                                </select>
                            </div>
                            <div class="col-md-3">
                                <button type="submit" class="btn btn-primary">搜索</button>
                                <a href="${pageContext.request.contextPath}/admin/orders" class="btn btn-secondary">重置</a>
                            </div>
                        </form>
                        
                        <c:if test="${empty orders}">
                            <div class="alert alert-info">暂无订单。</div>
                        </c:if>
                        
                        <c:if test="${not empty orders}">
                            <div class="table-responsive">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>订单ID</th>
                                            <th>买家用户名</th>
                                            <th>订单金额</th>
                                            <th>订单状态</th>
                                            <th>支付方式</th>
                                            <th>下单时间</th>
                                            <th>操作</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="order" items="${orders}">
                                            <tr>
                                                <td>${order.id}</td>
                                                <td>${order.buyerUsername}</td>
                                                <td>¥${order.totalAmount}</td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${order.status == 'pending'}">待支付</c:when>
                                                        <c:when test="${order.status == 'paid'}">已支付</c:when>
                                                        <c:when test="${order.status == 'shipped'}">已发货</c:when>
                                                        <c:when test="${order.status == 'completed'}">已完成</c:when>
                                                        <c:when test="${order.status == 'cancelled'}">已取消</c:when>
                                                        <c:otherwise>${order.status}</c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${order.paymentMethod == 'alipay'}">支付宝</c:when>
                                                        <c:when test="${order.paymentMethod == 'wechat'}">微信支付</c:when>
                                                        <c:otherwise>${order.paymentMethod}</c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>${order.formattedCreatedAt}</td>
                                                <td>
                                                    <a href="${pageContext.request.contextPath}/admin/order-detail?id=${order.id}&page=${pagination.currentPage}&status=${status}&keyword=${keyword}" 
                                                       class="btn btn-sm btn-info">查看详情</a>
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
                                                    <a class="page-link" href="?page=1&status=${status}&keyword=${keyword}" aria-label="首页">
                                                        <span aria-hidden="true">首页</span>
                                                    </a>
                                                </li>
                                            </c:if>
                                            
                                            <!-- 上一页 -->
                                            <li class="page-item ${!pagination.hasPrevious() ? 'disabled' : ''}">
                                                <a class="page-link ${!pagination.hasPrevious() ? 'disabled' : ''}" 
                                                   href="?page=${pagination.previousPage}&status=${status}&keyword=${keyword}" 
                                                   aria-label="上一页"
                                                   ${!pagination.hasPrevious() ? 'tabindex="-1" aria-disabled="true"' : ''}>
                                                    <span aria-hidden="true">上一页</span>
                                                </a>
                                            </li>
                                            
                                            <!-- 页码 -->
                                            <c:forEach var="pageNum" items="${pagination.pageRange}">
                                                <li class="page-item ${pageNum == pagination.currentPage ? 'active' : ''}">
                                                    <a class="page-link" href="?page=${pageNum}&status=${status}&keyword=${keyword}">${pageNum}</a>
                                                </li>
                                            </c:forEach>
                                            
                                            <!-- 下一页 -->
                                            <li class="page-item ${!pagination.hasNext() ? 'disabled' : ''}">
                                                <a class="page-link ${!pagination.hasNext() ? 'disabled' : ''}" 
                                                   href="?page=${pagination.nextPage}&status=${status}&keyword=${keyword}" 
                                                   aria-label="下一页"
                                                   ${!pagination.hasNext() ? 'tabindex="-1" aria-disabled="true"' : ''}>
                                                    <span aria-hidden="true">下一页</span>
                                                </a>
                                            </li>
                                            
                                            <!-- 末页 -->
                                            <c:if test="${pagination.currentPage < pagination.totalPages}">
                                                <li class="page-item">
                                                    <a class="page-link" href="?page=${pagination.totalPages}&status=${status}&keyword=${keyword}" aria-label="末页">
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
</body>
</html>