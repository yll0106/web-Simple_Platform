<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>确认收货 - 简易电商平台</title>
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
                        <h4>确认收货</h4>
                    </div>
                    <div class="card-body">
                        <c:if test="${not empty order}">
                            <div class="alert alert-info">
                                <p>请确认您已收到以下商品：</p>
                            </div>
                            
                            <!-- 订单信息 -->
                            <div class="row mb-4">
                                <div class="col-md-6">
                                    <h5>订单信息</h5>
                                    <table class="table table-borderless">
                                        <tr>
                                            <td><strong>订单号:</strong></td>
                                            <td>${order.id}</td>
                                        </tr>
                                        <tr>
                                            <td><strong>订单金额:</strong></td>
                                            <td>¥${order.totalAmount}</td>
                                        </tr>
                                        <tr>
                                            <td><strong>下单时间:</strong></td>
                                            <td>${order.formattedCreatedAt}</td>
                                        </tr>
                                    </table>
                                </div>
                            </div>
                            
                            <!-- 订单商品 -->
                            <h5>商品信息</h5>
                            <div class="table-responsive">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>商品</th>
                                            <th>单价</th>
                                            <th>数量</th>
                                            <th>小计</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="item" items="${orderItems}">
                                            <tr>
                                                <td>
                                                    <div class="d-flex align-items-center">
                                                        <c:choose>
                                                            <c:when test="${not empty item.product.imageUrl}">
                                                                <img src="${pageContext.request.contextPath}/${item.product.imageUrl}" 
                                                                     alt="${item.product.name}" 
                                                                     style="width: 60px; height: 60px; object-fit: cover;" class="me-3">
                                                            </c:when>
                                                            <c:otherwise>
                                                                <div class="bg-light d-flex align-items-center justify-content-center me-3" 
                                                                     style="width: 60px; height: 60px;">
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
                                                <td>¥${item.price * item.quantity}</td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                            
                            <form action="${pageContext.request.contextPath}/buyer/review" method="post">
                                <input type="hidden" name="action" value="confirmReceipt">
                                <input type="hidden" name="orderId" value="${order.id}">
                                <input type="hidden" name="page" value="${param.page != null ? param.page : '1'}">
                                <div class="d-flex justify-content-between">
                                    <a href="${pageContext.request.contextPath}/buyer/orders?status=shipped&page=${param.page != null ? param.page : '1'}" class="btn btn-secondary btn-sm">返回订单列表</a>
                                    <c:choose>
                                        <c:when test="${user.status != 0}">
                                            <button type="submit" class="btn btn-primary btn-sm" onclick="return confirm('确定已收到货物吗？')">确认收货</button>
                                        </c:when>
                                        <c:otherwise>
                                            <button type="button" class="btn btn-primary btn-sm" disabled>确认收货</button>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </form>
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