<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>订单详情 - 简易电商平台</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .product-image {
            width: 50px;
            height: 50px;
            object-fit: cover;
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
                        <h4>订单详情</h4>
                    </div>
                    <div class="card-body">
                        <!-- 显示消息 -->
                        <c:if test="${not empty param.message}">
                            <div class="alert alert-success alert-dismissible fade show" role="alert">
                                ${param.message}
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty param.error}">
                            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                ${param.error}
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                        </c:if>
                        
                        <c:if test="${empty order}">
                            <div class="alert alert-warning d-flex align-items-center" role="alert">
                                <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" fill="currentColor" class="bi bi-exclamation-triangle-fill flex-shrink-0 me-2" viewBox="0 0 16 16" role="img" aria-label="Warning:">
                                    <path d="M8.982 1.566a1.13 1.13 0 0 0-1.96 0L.165 13.233c-.457.778.091 1.767.98 1.767h13.713c.889 0 1.438-.99.98-1.767L8.982 1.566zM8 5c.535 0 .954.462.9.995l-.35 3.507a.552.552 0 0 1-1.1 0L7.1 5.995A.905.905 0 0 1 8 5zm.002 6a1 1 0 1 1 0 2 1 1 0 0 1 0-2z"/>
                                </svg>
                                <div>
                                    <strong>订单不存在或已被删除。</strong>
                                </div>
                            </div>
                            <div class="d-grid gap-2 d-md-flex justify-content-md-start mt-3">
                                <a href="${pageContext.request.contextPath}/buyer/orders?status=${status != null ? status : 'pending'}&page=${param.page != null ? param.page : '1'}" class="btn btn-outline-primary">返回订单列表</a>
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty order}">
                            <div class="row mb-4">
                                <div class="col-md-6">
                                    <h5>订单信息</h5>
                                    <table class="table table-borderless">
                                        <tr>
                                            <td><strong>订单号:</strong></td>
                                            <td>${order.id}</td>
                                        </tr>
                                        <tr>
                                            <td><strong>订单状态:</strong></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${order.status == 'pending'}">
                                                        <span class="badge bg-warning">待支付</span>
                                                    </c:when>
                                                    <c:when test="${order.status == 'paid'}">
                                                        <span class="badge bg-success">已支付</span>
                                                    </c:when>
                                                    <c:when test="${order.status == 'shipped'}">
                                                        <span class="badge bg-info">已发货</span>
                                                    </c:when>
                                                    <c:when test="${order.status == 'completed'}">
                                                        <span class="badge bg-primary">已完成</span>
                                                    </c:when>
                                                    <c:when test="${order.status == 'cancelled'}">
                                                        <span class="badge bg-secondary">已取消</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-secondary">${order.status}</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td><strong>下单时间:</strong></td>
                                            <td>${order.formattedCreatedAt}</td>
                                        </tr>
                                        <c:if test="${not empty order.formattedConfirmedAt}">
                                            <tr>
                                                <td><strong>确认收货时间:</strong></td>
                                                <td>${order.formattedConfirmedAt}</td>
                                            </tr>
                                        </c:if>
                                        <tr>
                                            <td><strong>支付方式:</strong></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${order.paymentMethod == 'alipay'}">
                                                        <img src="${pageContext.request.contextPath}/images/支付宝.jpg" alt="支付宝" style="height: 20px;">
                                                        支付宝
                                                    </c:when>
                                                    <c:when test="${order.paymentMethod == 'wechat'}">
                                                        <img src="${pageContext.request.contextPath}/images/微信支付.jpg" alt="微信支付" style="height: 20px;">
                                                        微信支付
                                                    </c:when>
                                                    <c:otherwise>
                                                        ${order.paymentMethod}
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td><strong>收货地址:</strong></td>
                                            <td>${order.shippingAddress}</td>
                                        </tr>
                                        <!-- 冻结商家提示 -->
                                        <c:if test="${order.status == 'paid'}">
                                            <tr>
                                                <td colspan="2">
                                                    <c:if test="${user.status == 0}">
                                                        <div class="alert alert-info small py-1 mb-0">
                                                            您的账户已被冻结，无法进行支付等操作。请前往<a href="${pageContext.request.contextPath}/buyer/profile">个人信息页面</a>提交解冻申诉。
                                                        </div>
                                                    </c:if>
                                                </td>
                                            </tr>
                                        </c:if>
                                        <c:if test="${order.status == 'shipped'}">
                                            <tr>
                                                <td colspan="2">
                                                    <c:if test="${user.status == 0}">
                                                        <div class="alert alert-info small py-1 mb-0">
                                                            您的账户已被冻结，无法确认收货。请前往<a href="${pageContext.request.contextPath}/buyer/profile">个人信息页面</a>提交解冻申诉。
                                                        </div>
                                                    </c:if>
                                                </td>
                                            </tr>
                                        </c:if>
                                    </table>
                                </div>
                                <div class="col-md-6">
                                    <h5>订单金额</h5>
                                    <table class="table table-borderless">
                                        <tr>
                                            <td><strong>订单总额:</strong></td>
                                            <td class="text-primary h5">¥${order.totalAmount}</td>
                                        </tr>
                                    </table>
                                </div>
                            </div>
                            
                            <h5>商品信息</h5>
                            <div class="table-responsive">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>商品</th>
                                            <th>单价</th>
                                            <th>数量</th>
                                            <th>小计</th>
                                            <th>评价状态</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:if test="${empty orderItems}">
                                            <tr>
                                                <td colspan="5" class="text-center">暂无商品信息</td>
                                            </tr>
                                        </c:if>
                                        <c:forEach var="item" items="${orderItems}">
                                            <tr>
                                                <td>
                                                    <div class="d-flex align-items-center">
                                                        <c:choose>
                                                            <c:when test="${not empty item.product.imageUrl}">
                                                                <img src="${item.product.imageUrl}" alt="${item.product.name}" style="width: 60px; height: 60px; object-fit: cover;" class="me-3">
                                                            </c:when>
                                                            <c:otherwise>
                                                                <div class="bg-light d-flex align-items-center justify-content-center me-3" style="width: 60px; height: 60px;">
                                                                    <span class="text-muted">无图片</span>
                                                                </div>
                                                            </c:otherwise>
                                                        </c:choose>
                                                        <div>
                                                            <div>${item.product.name}</div>
                                                            <small class="text-muted">${item.product.description}</small>
                                                        </div>
                                                    </div>
                                                </td>
                                                <td>¥${item.price}</td>
                                                <td>${item.quantity}</td>
                                                <td>¥${item.subtotal}</td>
                                                <td>
                                                    <c:if test="${order.status == 'completed'}">
                                                        <c:choose>
                                                            <c:when test="${item.reviewed}">
                                                                <span class="badge bg-success">已评价</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge bg-warning">未评价</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </c:if>
                                                    <c:if test="${order.status == 'completed' && !item.reviewed}">
                                                        <a href="${pageContext.request.contextPath}/buyer/review?action=writeReview&orderId=${order.id}&page=${param.page != null ? param.page : '1'}" class="btn btn-sm btn-outline-primary mt-2" <c:if test="${user.status == 0}">disabled</c:if>>评价</a>
                                                    </c:if>
                                                    <c:if test="${order.status == 'completed' && item.reviewed}">
                                                        <span class="text-success">已评价</span>
                                                    </c:if>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:if>
                        
                        <div class="d-grid gap-2 d-md-flex justify-content-md-between mt-3">
                            <a href="${pageContext.request.contextPath}/buyer/orders?status=${status != null ? status : 'pending'}&page=${param.page != null ? param.page : '1'}" class="btn btn-outline-primary btn-sm">返回订单列表</a>
                            <c:if test="${not empty order}">
                                <c:if test="${order.status == 'pending' and user.status != 0}">
                                    <a href="${pageContext.request.contextPath}/buyer/cancel-order?id=${order.id}" class="btn btn-secondary btn-sm" onclick="return confirm('确定要取消订单吗？')">取消订单</a>
                                </c:if>
                                <c:if test="${order.status == 'pending' and user.status == 0}">
                                    <button type="button" class="btn btn-secondary btn-sm" disabled>取消订单</button>
                                </c:if>
                                <c:if test="${order.status == 'shipped' and user.status != 0}">
                                    <a href="${pageContext.request.contextPath}/buyer/review?action=confirmReceipt&id=${order.id}&page=${param.page != null ? param.page : '1'}" class="btn btn-primary btn-sm" onclick="return confirm('确定已收到货物吗？')">确认收货</a>
                                </c:if>
                                <c:if test="${order.status == 'shipped' and user.status == 0}">
                                    <button type="button" class="btn btn-primary btn-sm" disabled>确认收货</button>
                                </c:if>
                                <c:if test="${order.status == 'paid'}">
                                    <button class="btn btn-success btn-sm" disabled>等待商家发货中</button>
                                </c:if>
                            </c:if>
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