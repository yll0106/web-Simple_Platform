<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>商品列表 - 简易电商平台</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .product-card {
            transition: transform 0.2s;
        }
        .product-card:hover {
            transform: translateY(-5px);
        }
        .product-image {
            height: 200px;
            background-color: #f8f9fa;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #6c757d;
        }
    </style>
</head>
<body>
    <!-- 导航栏 -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container">
            <a class="navbar-brand" href="products">简易电商平台</a>
            
            <!-- 搜索框 -->
            <form class="d-flex me-3" action="products" method="get">
                <input class="form-control me-2" type="search" placeholder="搜索商品" name="keyword" value="${param.keyword}">
                <button class="btn btn-light" type="submit">搜索</button>
            </form>
            
            <!-- 用户操作按钮 -->
            <div class="navbar-nav">
                <c:if test="${empty user}">
                    <a href="login.jsp" class="btn btn-outline-light me-2">登录</a>
                    <a href="register.jsp" class="btn btn-light">注册</a>
                </c:if>
                <c:if test="${not empty user}">
                    <div class="dropdown">
                        <button class="btn btn-outline-light dropdown-toggle" type="button" id="userDropdown" data-bs-toggle="dropdown">
                            ${user.username}
                        </button>
                        <ul class="dropdown-menu dropdown-menu-end">
                            <c:if test="${user.role eq 'buyer'}">
                                <li><a class="dropdown-item" href="buyer/profile">个人信息</a></li>
                                <li><a class="dropdown-item" href="buyer/orders?status=pending">我的订单</a></li>
                                <li><a class="dropdown-item" href="buyer/cart">购物车</a></li>
                                <li><a class="dropdown-item" href="buyer/review">我的评价</a></li>
                            </c:if>
                            <c:if test="${user.role eq 'merchant'}">
                                <li><a class="dropdown-item" href="merchant/profile">商家信息</a></li>
                                <li><a class="dropdown-item" href="merchant/products">商品管理</a></li>
                                <li><a class="dropdown-item" href="merchant/orders">订单管理</a></li>
                                <li><a class="dropdown-item" href="merchant/dashboard">销售统计</a></li>
                            </c:if>
                            <c:if test="${user.role eq 'admin'}">
                                <li><a class="dropdown-item" href="admin/users">用户管理</a></li>
                                <li><a class="dropdown-item" href="admin/appeals">申诉管理</a></li>
                                <li><a class="dropdown-item" href="admin/category">商品分类管理</a></li>
                                <li><a class="dropdown-item" href="admin/merchants">商家管理</a></li>
                                <li><a class="dropdown-item" href="admin/orders">订单管理</a></li>
                            </c:if>
                            <li><hr class="dropdown-divider"></li>
                            <li><a class="dropdown-item" href="logout">退出登录</a></li>
                        </ul>
                    </div>
                </c:if>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <!-- 显示成功消息 -->
        <c:if test="${not empty param.appealSuccess}">
            <div class="alert alert-success alert-dismissible fade show" role="alert">
                <%= java.net.URLDecoder.decode(request.getParameter("appealSuccess"), "UTF-8") %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
        </c:if>
        
        <!-- 显示申诉处理结果（只显示一次） -->
        <c:if test="${not empty sessionScope.appealResult}">
            <div class="alert alert-info alert-dismissible fade show" role="alert">
                <p><strong>申诉处理结果：</strong>${sessionScope.appealResult}</p>
                <p><strong>处理状态：</strong>
                    <c:choose>
                        <c:when test="${sessionScope.appealStatus == 'approved'}">
                            <span class="badge bg-success">已批准</span>
                        </c:when>
                        <c:when test="${sessionScope.appealStatus == 'rejected'}">
                            <span class="badge bg-danger">已拒绝</span>
                        </c:when>
                        <c:otherwise>
                            <span class="badge bg-secondary">未知</span>
                        </c:otherwise>
                    </c:choose>
                </p>
                <c:if test="${not empty sessionScope.processedAt}">
                    <p><strong>处理时间：</strong>${sessionScope.processedAt}</p>
                </c:if>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <% 
                // 清除会话中的申诉结果，确保只显示一次
                session.removeAttribute("appealResult");
                session.removeAttribute("appealStatus");
                session.removeAttribute("processedAt");
            %>
        </c:if>
        
        <!-- 账户冻结提示 -->
        <c:if test="${not empty user and user.status == 0}">
            <div class="alert alert-warning">
                <p><strong>账户冻结提醒：</strong>您的账户已被冻结，暂时无法使用平台功能。</p>
                <c:choose>
                    <c:when test="${user.role eq 'buyer'}">
                        <p>您可以前往<a href="${pageContext.request.contextPath}/buyer/profile">个人信息页面</a>查看详细信息并提交解冻申诉。</p>
                    </c:when>
                    <c:when test="${user.role eq 'merchant'}">
                        <p>您可以前往<a href="${pageContext.request.contextPath}/merchant/profile">商家信息页面</a>查看详细信息并提交解冻申诉。</p>
                    </c:when>
                </c:choose>
            </div>
        </c:if>
        
        <!-- 商品分类导航 -->
        <div class="row mb-4">
            <div class="col-12">
                <div class="card">
                    <div class="card-header">
                        <h5 class="mb-0">商品分类</h5>
                    </div>
                    <div class="card-body">
                        <div class="d-flex flex-wrap gap-2">
                            <a href="products" class="btn btn-outline-primary ${empty param.categoryId ? 'active' : ''}">全部商品</a>
                            <c:forEach var="category" items="${categories}">
                                <a href="products?categoryId=${category.id}" 
                                   class="btn btn-outline-primary ${param.categoryId eq category.id ? 'active' : ''}">
                                    ${category.name}
                                </a>
                            </c:forEach>
                        </div>
                    </div>
                </div>
            </div>
        </div>
        
        <!-- 主内容区 -->
        <div class="row">
            <div class="col-12">
                <div class="d-flex justify-content-between align-items-center mb-3">
                    <h4>
                        <c:choose>
                            <c:when test="${not empty selectedCategory}">${selectedCategory.name}</c:when>
                            <c:when test="${not empty param.keyword}">搜索"${param.keyword}"的结果</c:when>
                            <c:otherwise>全部商品</c:otherwise>
                        </c:choose>
                    </h4>
                    <c:if test="${not empty user and user.role eq 'buyer'}">
                        <a href="buyer/cart" class="btn btn-primary">查看购物车</a>
                    </c:if>
                </div>
                
                <c:if test="${empty products}">
                    <div class="alert alert-info">
                        <p>暂无商品</p>
                    </div>
                </c:if>
                
                <div class="row">
                    <c:forEach var="product" items="${products}">
                        <div class="col-md-4 mb-4">
                            <div class="card product-card h-100">
                                <div class="product-image">
                                    <c:choose>
                                        <c:when test="${not empty product.imageUrl}">
                                            <img src="${pageContext.request.contextPath}/${product.imageUrl}" alt="${product.name}" class="img-fluid" style="height: 200px; object-fit: cover;">
                                        </c:when>
                                        <c:otherwise>
                                            <span>商品图片</span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <div class="card-body d-flex flex-column">
                                    <h5 class="card-title">${product.name}</h5>
                                    <p class="card-text flex-grow-1">${product.description}</p>
                                    <div class="mt-auto">
                                        <p class="card-text">
                                            <strong class="text-primary">¥${product.price}</strong>
                                        </p>
                                        <c:if test="${not empty product.merchantName}">
                                            <p class="card-text">
                                                <small class="text-muted">店铺: ${product.merchantName}</small>
                                            </p>
                                        </c:if>
                                        <a href="product-detail?id=${product.id}&page=${pagination.currentPage}<c:if test='${not empty param.categoryId}'>&categoryId=${param.categoryId}</c:if><c:if test='${not empty param.keyword}'>&keyword=${param.keyword}</c:if>" class="btn btn-primary w-100">查看详情</a>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
                
                <!-- 分页控件 -->
                <c:if test="${not empty pagination and pagination.totalPages > 1}">
                    <nav aria-label="商品分页导航">
                        <ul class="pagination justify-content-center">
                            <!-- 首页 -->
                            <c:if test="${pagination.currentPage > 1}">
                                <li class="page-item">
                                    <a class="page-link" href="?page=1<c:if test='${not empty param.categoryId}'>&categoryId=${param.categoryId}</c:if><c:if test='${not empty param.keyword}'>&keyword=${param.keyword}</c:if>" aria-label="首页">
                                        <span aria-hidden="true">首页</span>
                                    </a>
                                </li>
                            </c:if>
                            
                            <!-- 上一页 -->
                            <c:if test="${pagination.hasPrevious()}">
                                <li class="page-item">
                                    <a class="page-link" href="?page=${pagination.previousPage}<c:if test='${not empty param.categoryId}'>&categoryId=${param.categoryId}</c:if><c:if test='${not empty param.keyword}'>&keyword=${param.keyword}</c:if>" aria-label="上一页">
                                        <span aria-hidden="true">上一页</span>
                                    </a>
                                </li>
                            </c:if>
                            
                            <!-- 页码 -->
                            <c:forEach var="pageNum" items="${pagination.pageRange}">
                                <li class="page-item ${pageNum eq pagination.currentPage ? 'active' : ''}">
                                    <a class="page-link" href="?page=${pageNum}<c:if test='${not empty param.categoryId}'>&categoryId=${param.categoryId}</c:if><c:if test='${not empty param.keyword}'>&keyword=${param.keyword}</c:if>">${pageNum}</a>
                                </li>
                            </c:forEach>
                            
                            <!-- 下一页 -->
                            <c:if test="${pagination.hasNext()}">
                                <li class="page-item">
                                    <a class="page-link" href="?page=${pagination.nextPage}<c:if test='${not empty param.categoryId}'>&categoryId=${param.categoryId}</c:if><c:if test='${not empty param.keyword}'>&keyword=${param.keyword}</c:if>" aria-label="下一页">
                                        <span aria-hidden="true">下一页</span>
                                    </a>
                                </li>
                            </c:if>
                            
                            <!-- 末页 -->
                            <c:if test="${pagination.currentPage < pagination.totalPages}">
                                <li class="page-item">
                                    <a class="page-link" href="?page=${pagination.totalPages}<c:if test='${not empty param.categoryId}'>&categoryId=${param.categoryId}</c:if><c:if test='${not empty param.keyword}'>&keyword=${param.keyword}</c:if>" aria-label="末页">
                                        <span aria-hidden="true">末页</span>
                                    </a>
                                </li>
                            </c:if>
                        </ul>
                    </nav>
                </c:if>
            </div>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>