<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>支付订单 - 简易电商平台</title>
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

    <div class="container mt-5">
        <div class="row justify-content-center">
            <div class="col-md-8">
                <div class="card">
                    <div class="card-header">
                        <h4 class="mb-0">订单支付</h4>
                    </div>
                    <div class="card-body">
                        <!-- 显示错误消息 -->
                        <c:if test="${not empty param.error}">
                            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                ${param.message != null ? param.message : '支付过程中发生错误'}
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                        </c:if>
                        
                        <div class="text-center mb-4">
                            <c:choose>
                                <c:when test="${paymentMethod == 'alipay'}">
                                    <img src="${pageContext.request.contextPath}/images/支付宝.jpg" 
                                         alt="支付宝" class="img-fluid" style="max-height: 80px;">
                                </c:when>
                                <c:when test="${paymentMethod == 'wechat'}">
                                    <img src="${pageContext.request.contextPath}/images/微信支付.jpg" 
                                         alt="微信支付" class="img-fluid" style="max-height: 80px;">
                                </c:when>
                            </c:choose>
                            <h3 class="mt-3">请确认支付信息</h3>
                        </div>
                        
                        <div class="row mb-3">
                            <div class="col-sm-3"><strong>订单号:</strong></div>
                            <div class="col-sm-9">
                                <c:forEach var="orderId" items="${orderIds}" varStatus="status">
                                    ${orderId}<c:if test="${!status.last}">, </c:if>
                                </c:forEach>
                            </div>
                        </div>
                        
                        <div class="row mb-3">
                            <div class="col-sm-3"><strong>支付金额:</strong></div>
                            <div class="col-sm-9 text-primary h5">¥${totalAmount}</div>
                        </div>
                        
                        <div class="row mb-3">
                            <div class="col-sm-3"><strong>收货地址:</strong></div>
                            <div class="col-sm-9">${shippingAddress}</div>
                        </div>
                        
                        <div class="row mb-4">
                            <div class="col-sm-3"><strong>支付方式:</strong></div>
                            <div class="col-sm-9">
                                <c:choose>
                                    <c:when test="${paymentMethod == 'alipay'}">
                                        <img src="${pageContext.request.contextPath}/images/支付宝.jpg" 
                                             alt="支付宝" style="height: 30px;">
                                        支付宝
                                    </c:when>
                                    <c:when test="${paymentMethod == 'wechat'}">
                                        <img src="${pageContext.request.contextPath}/images/微信支付.jpg" 
                                             alt="微信支付" style="height: 30px;">
                                        微信支付
                                    </c:when>
                                </c:choose>
                            </div>
                        </div>
                        
                        <form action="${pageContext.request.contextPath}/buyer/payment" method="post">
                            <div class="d-grid gap-2">
                                <button type="submit" class="btn btn-success btn-lg" onclick="return confirm('确认支付 ¥${totalAmount} 吗？')">
                                    确认支付
                                </button>
                                <c:choose>
                                    <c:when test="${not empty orderIds and fn:length(orderIds) == 1}">
                                        <a href="${pageContext.request.contextPath}/buyer/order-detail?id=${orderIds[0]}" class="btn btn-secondary">
                                            取消支付
                                        </a>
                                    </c:when>
                                    <c:otherwise>
                                        <a href="${pageContext.request.contextPath}/buyer/orders?status=pending" class="btn btn-secondary">
                                            取消支付
                                        </a>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </form>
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