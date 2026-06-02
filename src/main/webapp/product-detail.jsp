<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${product.name} - 简易电商平台</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .product-image {
            height: 400px;
            background-color: #f8f9fa;
            display: flex;
            align-items: center;
            justify-content: center;
            color: #6c757d;
            border-radius: 5px;
        }
    </style>
</head>
<body>
    <!-- 导航栏 -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container">
            <a class="navbar-brand" href="products">简易电商平台</a>
            
            <!-- 用户操作按钮 -->
            <div class="navbar-nav ms-auto">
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
        <!-- 返回按钮 -->
        <div class="mb-3">
            <a href="products?page=${param.page != null ? param.page : '1'}<c:if test='${not empty param.categoryId}'>&categoryId=${param.categoryId}</c:if><c:if test='${not empty param.keyword}'>&keyword=${param.keyword}</c:if>" class="btn btn-secondary">&larr; 返回商品列表</a>
        </div>
        
        <!-- 商品详情 -->
        <div class="row">
            <div class="col-md-6">
                <div class="product-image">
                    <c:choose>
                        <c:when test="${not empty product.imageUrl}">
                            <img src="${pageContext.request.contextPath}/${product.imageUrl}" alt="${product.name}" class="img-fluid" style="height: 400px; object-fit: cover;">
                        </c:when>
                        <c:otherwise>
                            <span>商品图片</span>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
            <div class="col-md-6">
                <h2>${product.name}</h2>
                <p class="lead">${product.description}</p>
                <hr>
                <h4 class="text-primary">¥${product.price}</h4>
                <c:if test="${product.reviewCount > 0}">
                    <div class="mb-2">
                        <span>评分: </span>
                        <span class="text-warning">
                            <c:forEach var="i" begin="1" end="5">
                                <c:choose>
                                    <c:when test="${product.averageRating >= i}">
                                        ★
                                    </c:when>
                                    <c:otherwise>
                                        ☆
                                    </c:otherwise>
                                </c:choose>
                            </c:forEach>
                        </span>
                        <span>(${product.averageRating}/5.0, 共${product.reviewCount}条评论)</span>
                    </div>
                </c:if>
                <p>库存: ${product.stock} 件</p>
                <c:if test="${not empty product.merchantName}">
                    <p>店铺: ${product.merchantName}</p>
                </c:if>
                
                <c:if test="${empty user}">
                    <div class="alert alert-info">
                        <p>您目前是游客身份，登录后可以购买商品。</p>
                        <a href="login.jsp" class="btn btn-primary">立即登录</a>
                        <a href="register.jsp" class="btn btn-success">注册账号</a>
                    </div>
                </c:if>
                
                <c:if test="${not empty user and user.role eq 'buyer'}">
                    <div class="mt-3">
                        <div class="input-group mb-3" style="width: 150px;">
                            <input type="number" class="form-control" value="1" min="1" max="${product.stock}" id="quantity">
                            <button class="btn btn-outline-secondary" type="button" onclick="changeQuantity(-1)">-</button>
                            <button class="btn btn-outline-secondary" type="button" onclick="changeQuantity(1)">+</button>
                        </div>
                        <button class="btn btn-primary btn-lg" onclick="addToCart(${product.id})">加入购物车</button>
                    </div>
                </c:if>
            </div>
        </div>
        
        <!-- 商品详细描述 -->
        <div class="row mt-5">
            <div class="col-12">
                <h4>商品详情</h4>
                <div class="border p-3">
                    <p>商品名称: ${product.name}</p>
                    <p>商品描述: ${product.description}</p>
                    <p>商品价格: ¥${product.price}</p>
                    <p>库存数量: ${product.stock}</p>
                    <c:if test="${not empty product.merchantName}">
                        <p>所属店铺: ${product.merchantName}</p>
                    </c:if>
                </div>
            </div>
        </div>
        
        <!-- 商品评价 -->
        <div class="row mt-5">
            <div class="col-12">
                <h4>商品评价</h4>
                <c:if test="${empty reviews}">
                    <div class="alert alert-info">暂无评价</div>
                </c:if>
                <c:if test="${not empty reviews}">
                    <div class="border p-3">
                        <c:forEach var="review" items="${reviews}">
                            <div class="border-bottom pb-3 mb-3">
                                <div class="d-flex justify-content-between">
                                    <strong>${review.buyerName}</strong>
                                    <small class="text-muted">${review.formattedCreatedAt}</small>
                                </div>
                                <div class="mb-2">
                                    <c:forEach var="i" begin="1" end="5">
                                        <c:choose>
                                            <c:when test="${review.rating >= i}">
                                                <span class="text-warning">★</span>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="text-muted">☆</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </c:forEach>
                                    <span>(${review.rating}分)</span>
                                </div>
                                <p>${review.comment}</p>
                            </div>
                        </c:forEach>
                    </div>
                </c:if>
            </div>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    
    <script>
        function changeQuantity(amount) {
            const quantityInput = document.getElementById('quantity');
            let currentValue = parseInt(quantityInput.value) || 1;
            let newValue = currentValue + amount;
            
            // 确保数量在合理范围内
            if (newValue < 1) newValue = 1;
            if (newValue > ${product.stock}) newValue = ${product.stock};
            
            quantityInput.value = newValue;
        }
        
        function addToCart(productId) {
            const quantity = document.getElementById('quantity').value;
            
            fetch('${pageContext.request.contextPath}/buyer/add-to-cart', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: 'productId=' + productId + '&quantity=' + quantity
            })
            .then(response => response.text())
            .then(data => {
                if (data === 'success') {
                    alert('商品已添加到购物车');
                } else {
                    alert('添加失败: ' + data);
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('添加失败');
            });
        }
        
        function logout() {
            if (confirm("确定要退出登录吗？")) {
                window.location.href = "logout";
            }
        }
    </script>
</body>
</html>