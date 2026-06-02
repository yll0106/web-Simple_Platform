<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="requestURI" value="${pageContext.request.requestURI}" />

<c:set var="isProfileActive" value="${requestURI.startsWith(pageContext.request.contextPath.concat('/buyer/profile'))}" />
<c:set var="isOrdersActive" value="${requestURI.startsWith(pageContext.request.contextPath.concat('/buyer/order'))}" />
<c:set var="isCartActive" value="${requestURI.startsWith(pageContext.request.contextPath.concat('/buyer/cart'))}" />
<c:set var="isReviewActive" value="${requestURI.startsWith(pageContext.request.contextPath.concat('/buyer/review'))}" />

<!-- 侧边栏 -->
<div class="col-md-3">
    <div class="card">
        <div class="card-header">
            <h5>买家中心</h5>
        </div>
        <div class="list-group list-group-flush">
            <a href="${pageContext.request.contextPath}/buyer/profile" class="list-group-item list-group-item-action ${isProfileActive ? 'active' : ''}">个人信息</a>
            <a href="${pageContext.request.contextPath}/buyer/orders?status=pending" class="list-group-item list-group-item-action ${isOrdersActive ? 'active' : ''}">我的订单</a>
            <a href="${pageContext.request.contextPath}/buyer/cart" class="list-group-item list-group-item-action ${isCartActive ? 'active' : ''}">购物车</a>
            <a href="${pageContext.request.contextPath}/buyer/review" class="list-group-item list-group-item-action ${isReviewActive ? 'active' : ''}">我的评价</a>
            <a href="${pageContext.request.contextPath}/products" class="list-group-item list-group-item-action">返回购物</a>
        </div>
    </div>
</div>