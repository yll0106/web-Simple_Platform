<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<c:set var="requestURI" value="${pageContext.request.requestURI}" />

<c:set var="isUsersActive" value="${requestURI.startsWith(pageContext.request.contextPath.concat('/admin/user'))}" />
<c:set var="isAppealsActive" value="${requestURI.startsWith(pageContext.request.contextPath.concat('/admin/appeals'))}" />
<c:set var="isCategoryActive" value="${requestURI.startsWith(pageContext.request.contextPath.concat('/admin/cate'))}" />
<c:set var="isMerchantsActive" value="${requestURI.startsWith(pageContext.request.contextPath.concat('/admin/merchant'))}" />
<c:set var="isOrdersActive" value="${requestURI.startsWith(pageContext.request.contextPath.concat('/admin/order'))}" />

<!-- 侧边栏 -->
<div class="col-md-3">
    <div class="card">
        <div class="card-header">
            <h5>管理员功能</h5>
        </div>
        <div class="list-group list-group-flush">
            <a href="${pageContext.request.contextPath}/admin/users" class="list-group-item list-group-item-action ${isUsersActive ? 'active' : ''}">用户管理</a>
            <a href="${pageContext.request.contextPath}/admin/appeals" class="list-group-item list-group-item-action ${isAppealsActive ? 'active' : ''}">申诉管理</a>
            <a href="${pageContext.request.contextPath}/admin/category" class="list-group-item list-group-item-action ${isCategoryActive ? 'active' : ''}">商品分类管理</a>
            <a href="${pageContext.request.contextPath}/admin/merchants" class="list-group-item list-group-item-action ${isMerchantsActive ? 'active' : ''}">商家管理</a>
            <a href="${pageContext.request.contextPath}/admin/orders" class="list-group-item list-group-item-action ${isOrdersActive ? 'active' : ''}">订单管理</a>
            <a href="${pageContext.request.contextPath}/products" class="list-group-item list-group-item-action">返回首页</a>
        </div>
    </div>
</div>