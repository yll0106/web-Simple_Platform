<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>确认订单 - 简易电商平台</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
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

    <div class="container-fluid mt-4">
        <div class="row">
            <div class="col-12">
                <nav aria-label="breadcrumb">
                    <ol class="breadcrumb">
                        <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/products">首页</a></li>
                        <li class="breadcrumb-item"><a href="${pageContext.request.contextPath}/buyer/cart">购物车</a></li>
                        <li class="breadcrumb-item active" aria-current="page">确认订单</li>
                    </ol>
                </nav>
            </div>
        </div>
        
        <div class="row">
            <div class="col-md-8">
                <div class="card">
                    <div class="card-header">
                        <h4>收货地址</h4>
                    </div>
                    <div class="card-body">
                        <c:if test="${empty addresses}">
                            <div class="alert alert-warning">
                                您还没有添加收货地址，请先<a href="${pageContext.request.contextPath}/buyer/profile#address">添加收货地址</a>
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty addresses}">
                            <form action="${pageContext.request.contextPath}/buyer/order" method="post" id="orderForm">
                                <input type="hidden" name="action" value="placeOrder">
                                
                                <div class="row">
                                    <c:forEach var="address" items="${addresses}">
                                        <div class="col-md-6 mb-3">
                                            <div class="card">
                                                <div class="card-body">
                                                    <div class="form-check">
                                                        <input class="form-check-input" type="radio" name="addressId" 
                                                               id="address${address.id}" value="${address.id}" 
                                                               ${address.isDefault == 1 ? 'checked' : ''}>
                                                        <label class="form-check-label" for="address${address.id}">
                                                            <h6>${address.receiverName}</h6>
                                                            <p class="mb-1">${address.province} ${address.city} ${address.district}</p>
                                                            <p class="mb-1">${address.detailAddress}</p>
                                                            <p class="mb-0">电话: ${address.phone}</p>
                                                            <c:if test="${address.isDefault == 1}">
                                                                <span class="badge bg-primary">默认地址</span>
                                                            </c:if>
                                                        </label>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </c:forEach>
                                </div>
                                
                                <div class="card mt-4">
                                    <div class="card-header">
                                        <h4>支付方式</h4>
                                    </div>
                                    <div class="card-body">
                                        <div class="row">
                                            <div class="col-md-6 mb-3">
                                                <div class="card">
                                                    <div class="card-body text-center">
                                                        <div class="form-check">
                                                            <input class="form-check-input" type="radio" name="paymentMethod" 
                                                                   id="alipay" value="alipay" checked>
                                                            <label class="form-check-label" for="alipay">
                                                                <img src="${pageContext.request.contextPath}/images/支付宝.jpg" 
                                                                     alt="支付宝" class="img-fluid" style="max-height: 50px;">
                                                                <h6 class="mt-2">支付宝</h6>
                                                            </label>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="col-md-6 mb-3">
                                                <div class="card">
                                                    <div class="card-body text-center">
                                                        <div class="form-check">
                                                            <input class="form-check-input" type="radio" name="paymentMethod" 
                                                                   id="wechat" value="wechat">
                                                            <label class="form-check-label" for="wechat">
                                                                <img src="${pageContext.request.contextPath}/images/微信支付.jpg" 
                                                                     alt="微信支付" class="img-fluid" style="max-height: 50px;">
                                                                <h6 class="mt-2">微信支付</h6>
                                                            </label>
                                                        </div>
                                                    </div>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                                
                                <div class="d-grid gap-2 d-md-flex justify-content-md-end mt-3">
                                    <a href="${pageContext.request.contextPath}/buyer/cart" class="btn btn-secondary">返回购物车</a>
                                    <button type="submit" class="btn btn-primary">提交订单</button>
                                </div>
                            </form>
                        </c:if>
                    </div>
                </div>
            </div>
            
            <div class="col-md-4">
                <div class="card">
                    <div class="card-header">
                        <h4>订单详情</h4>
                    </div>
                    <div class="card-body">
                        <c:forEach var="item" items="${cartItems}">
                            <div class="d-flex justify-content-between mb-2">
                                <div>
                                    <h6>${item.product.name}</h6>
                                    <small class="text-muted">数量: ${item.quantity}</small>
                                </div>
                                <div>¥${item.subtotal}</div>
                            </div>
                        </c:forEach>
                        <hr>
                        <div class="d-flex justify-content-between">
                            <h5>总计:</h5>
                            <h5 class="text-primary">¥${totalAmount}</h5>
                        </div>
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
        
        // 更新购物车数量
        function updateCartCount() {
            fetch('${pageContext.request.contextPath}/buyer/cart-item-count')
            .then(response => response.json())
            .then(data => {
                document.getElementById('cart-count').textContent = data.count;
            })
            .catch(error => {
                console.error('Error:', error);
            });
        }
        
        // 页面加载完成后获取购物车数量
        document.addEventListener('DOMContentLoaded', function() {
            updateCartCount();
        });
    </script>
</body>
</html>