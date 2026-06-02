<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>我的评价 - 简易电商平台</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .star-rating {
            color: #f28500;
            font-size: 1.2em;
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
                <div class="card">
                    <div class="card-header">
                        <h4>我的评价</h4>
                    </div>
                    <div class="card-body">
                        <c:if test="${empty reviews and pagination.totalPages <= 0}">
                            <div class="alert alert-info">
                                <p>您还没有评价任何商品。</p>
                                <a href="${pageContext.request.contextPath}/buyer/orders" class="btn btn-primary">去查看订单</a>
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty reviews}">
                            <div class="table-responsive">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>商品</th>
                                            <th>评分</th>
                                            <th>评价内容</th>
                                            <th>评价时间</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="review" items="${reviews}">
                                            <tr>
                                                <td>
                                                    <div>${review.productName != null ? review.productName : ''}</div>
                                                    <small class="text-muted">订单号: ${review.orderItemId}</small>
                                                </td>
                                                <td>
                                                    <div class="star-rating">
                                                        <c:forEach var="i" begin="1" end="5">
                                                            <c:choose>
                                                                <c:when test="${review.rating >= i}">
                                                                    ★
                                                                </c:when>
                                                                <c:otherwise>
                                                                    ☆
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </c:forEach>
                                                    </div>
                                                    <div>${review.rating}分</div>
                                                </td>
                                                <td>${review.comment != null ? review.comment : ''}</td>
                                                <td>${review.formattedCreatedAt != null ? review.formattedCreatedAt : ''}</td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                                
                                <!-- 分页控件 -->
                                <c:if test="${not empty pagination and pagination.totalPages > 1}">
                                    <nav aria-label="评价分页导航">
                                        <ul class="pagination justify-content-center">
                                            <!-- 首页 -->
                                            <c:if test="${pagination.currentPage > 1}">
                                                <li class="page-item">
                                                    <a class="page-link" href="?page=1" aria-label="首页">
                                                        <span aria-hidden="true">首页</span>
                                                    </a>
                                                </li>
                                            </c:if>
                                            
                                            <!-- 上一页 -->
                                            <li class="page-item ${!pagination.hasPrevious() ? 'disabled' : ''}">
                                                <a class="page-link ${!pagination.hasPrevious() ? 'disabled' : ''}" 
                                                   href="?page=${pagination.previousPage}" 
                                                   aria-label="上一页"
                                                   ${!pagination.hasPrevious() ? 'tabindex="-1" aria-disabled="true"' : ''}>
                                                    <span aria-hidden="true">上一页</span>
                                                </a>
                                            </li>
                                            
                                            <!-- 页码 -->
                                            <c:forEach var="pageNum" items="${pagination.pageRange}">
                                                <li class="page-item ${pageNum == pagination.currentPage ? 'active' : ''}">
                                                    <a class="page-link" href="?page=${pageNum}">${pageNum}</a>
                                                </li>
                                            </c:forEach>
                                            
                                            <!-- 下一页 -->
                                            <li class="page-item ${!pagination.hasNext() ? 'disabled' : ''}">
                                                <a class="page-link ${!pagination.hasNext() ? 'disabled' : ''}" 
                                                   href="?page=${pagination.nextPage}" 
                                                   aria-label="下一页"
                                                   ${!pagination.hasNext() ? 'tabindex="-1" aria-disabled="true"' : ''}>
                                                    <span aria-hidden="true">下一页</span>
                                                </a>
                                            </li>
                                            
                                            <!-- 末页 -->
                                            <c:if test="${pagination.currentPage < pagination.totalPages}">
                                                <li class="page-item">
                                                    <a class="page-link" href="?page=${pagination.totalPages}" aria-label="末页">
                                                        <span aria-hidden="true">末页</span>
                                                    </a>
                                                </li>
                                            </c:if>
                                        </ul>
                                    </nav>
                                </c:if>
                            </div>
                        </c:if>
                        
                        <c:if test="${empty reviews and pagination.totalPages > 0}">
                            <div class="alert alert-info">
                                <p>暂无评价</p>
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