<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="requestURI" value="${pageContext.request.requestURI}" />

<c:set var="isProfileActive" value="${requestURI.startsWith(pageContext.request.contextPath.concat('/merchant/profile'))}" />
<c:set var="isProductsActive" value="${requestURI.startsWith(pageContext.request.contextPath.concat('/merchant/products'))}" />
<c:set var="isOrdersActive" value="${requestURI.startsWith(pageContext.request.contextPath.concat('/merchant/order'))}" />
<c:set var="isDashboardActive" value="${requestURI.startsWith(pageContext.request.contextPath.concat('/merchant/dashboard'))}" />

<!-- 侧边栏 -->
<div class="col-md-3">
    <div class="card">
        <div class="card-header">
            <h5>商家中心</h5>
        </div>
        <div class="list-group list-group-flush">
            <a href="${pageContext.request.contextPath}/merchant/profile" class="list-group-item list-group-item-action ${isProfileActive ? 'active' : ''}">商家信息</a>
            <a href="${pageContext.request.contextPath}/merchant/products" class="list-group-item list-group-item-action ${isProductsActive ? 'active' : ''}">商品管理</a>
            <a href="${pageContext.request.contextPath}/merchant/orders?status=paid" class="list-group-item list-group-item-action ${isOrdersActive ? 'active' : ''}">订单管理</a>
            <a href="${pageContext.request.contextPath}/merchant/dashboard" class="list-group-item list-group-item-action ${isDashboardActive ? 'active' : ''}">销售统计</a>
            <a href="${pageContext.request.contextPath}/products" class="list-group-item list-group-item-action">返回首页</a>
        </div>
    </div>
</div>