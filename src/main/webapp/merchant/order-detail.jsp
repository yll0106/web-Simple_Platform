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
                        <h4>订单详情</h4>
                    </div>
                    <div class="card-body">
                        <c:if test="${not empty order}">
                            <div class="row mb-4">
                                <div class="col-md-6">
                                    <h5>订单信息</h5>
                                    <table class="table table-borderless">
                                        <tr>
                                            <td><strong>订单编号:</strong></td>
                                            <td>${order.id}</td>
                                        </tr>
                                        <tr>
                                            <td><strong>订单状态:</strong></td>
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
                                        </tr>
                                        <tr>
                                            <td><strong>下单时间:</strong></td>
                                            <td>${order.formattedCreatedAt}</td>
                                        </tr>
                                    </table>
                                </div>
                                <div class="col-md-6">
                                    <h5>支付与配送</h5>
                                    <table class="table table-borderless">
                                        <tr>
                                            <td><strong>支付方式:</strong></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${order.paymentMethod == 'alipay'}">支付宝</c:when>
                                                    <c:when test="${order.paymentMethod == 'wechat'}">微信支付</c:when>
                                                    <c:otherwise>${order.paymentMethod}</c:otherwise>
                                                </c:choose>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td><strong>配送地址:</strong></td>
                                            <td>${order.shippingAddress}</td>
                                        </tr>
                                        <tr>
                                            <td><strong>总金额:</strong></td>
                                            <td>¥${order.totalAmount}</td>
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
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="item" items="${orderItems}">
                                            <tr>
                                                <td>${item.product.name}</td>
                                                <td>¥${item.price}</td>
                                                <td>${item.quantity}</td>
                                                <td>¥${item.price * item.quantity}</td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                            
                            <div class="mt-3">
                                <c:if test="${order.status == 'paid' and user.status != 0}">
                                    <form action="${pageContext.request.contextPath}/merchant/orders" method="post" class="d-inline">
                                        <input type="hidden" name="action" value="ship">
                                        <input type="hidden" name="orderId" value="${order.id}">
                                        <button type="submit" class="btn btn-success" 
                                                onclick="return confirm('确定要标记为已发货吗？')">发货</button>
                                    </form>
                                </c:if>
                                <c:if test="${order.status == 'paid' and user.status == 0}">
                                    <button type="button" class="btn btn-success" disabled>发货</button>
                                    <div class="alert alert-info mt-2">
                                        <p>由于您的账户已被冻结，无法进行发货操作。请前往<a href="${pageContext.request.contextPath}/merchant/profile">商家信息页面</a>提交解冻申诉。</p>
                                    </div>
                                </c:if>
                                <a href="${pageContext.request.contextPath}/merchant/orders?status=${status != null ? status : 'paid'}&page=${page != null ? page : '1'}" class="btn btn-secondary">返回订单列表</a>
                            </div>
                        </c:if>
                        
                        <c:if test="${empty order}">
                            <div class="alert alert-danger">订单信息不存在</div>
                            <a href="${pageContext.request.contextPath}/merchant/orders?status=${status != null ? status : 'paid'}&page=${page != null ? page : '1'}" class="btn btn-secondary">返回订单列表</a>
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