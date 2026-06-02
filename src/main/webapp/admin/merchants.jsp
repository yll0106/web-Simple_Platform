<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>商家管理 - 管理员后台</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <div class="container-fluid">
        <!-- 导航栏 -->
        <nav class="navbar navbar-expand-lg navbar-dark bg-dark">
            <div class="container-fluid">
                <a class="navbar-brand" href="${pageContext.request.contextPath}/admin/users">管理员后台</a>
                <div class="navbar-nav ms-auto">
                    <span class="navbar-text me-3">欢迎, ${user.username}!</span>
                    <a class="btn btn-outline-light" href="${pageContext.request.contextPath}/logout">退出</a>
                </div>
            </div>
        </nav>
        
        <div class="row mt-4">
            <%@ include file="admin-sidebar.jsp" %>
            
            <!-- 主内容区 -->
            <div class="col-md-9">
                <div class="card">
                    <div class="card-header">
                        <h4>商家管理</h4>
                    </div>
                    <div class="card-body">
                        <!-- 显示成功或错误消息 -->
                        <c:if test="${not empty param.success}">
                            <div class="alert alert-success alert-dismissible fade show" role="alert">
                                <%= java.net.URLDecoder.decode(request.getParameter("success"), "UTF-8") %>
                                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty param.error}">
                            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                <%= java.net.URLDecoder.decode(request.getParameter("error"), "UTF-8") %>
                                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                            </div>
                        </c:if>
                        
                        <!-- 筛选表单 -->
                        <form class="row g-3 mb-4" method="get" action="${pageContext.request.contextPath}/admin/merchants" id="filterForm">
                            <div class="col-md-3">
                                <select class="form-select" name="status" onchange="this.form.submit()">
                                    <option value="">所有状态</option>
                                    <option value="0" ${param.status == '0' ? 'selected' : ''}>待审核</option>
                                    <option value="1" ${param.status == '1' ? 'selected' : ''}>已批准</option>
                                    <option value="-1" ${param.status == '-1' ? 'selected' : ''}>已拒绝</option>
                                </select>
                            </div>
                            <!-- 移除了筛选按钮 -->
                        </form>
                        
                        <!-- 商家表格 -->
                        <c:if test="${empty merchants}">
                            <div class="alert alert-info">暂无商家数据</div>
                        </c:if>
                        
                        <c:if test="${not empty merchants}">
                            <div class="table-responsive">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>ID</th>
                                            <th>用户ID</th>
                                            <th>店铺名称</th>
                                            <th>联系方式</th>
                                            <th>状态</th>
                                            <th>操作</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="merchant" items="${merchants}">
                                            <tr>
                                                <td>${merchant.id}</td>
                                                <td>${merchant.userId}</td>
                                                <td>${merchant.shopName}</td>
                                                <td>${merchant.contactInfo}</td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${merchant.status == 1}">
                                                            <span class="badge bg-success">已批准</span>
                                                        </c:when>
                                                        <c:when test="${merchant.status == 0}">
                                                            <span class="badge bg-warning">待审核</span>
                                                        </c:when>
                                                        <c:when test="${merchant.status == -1}">
                                                            <span class="badge bg-danger">已拒绝</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge bg-secondary">未知</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <a href="${pageContext.request.contextPath}/admin/merchant-detail?id=${merchant.id}" 
                                                       class="btn btn-sm btn-info">查看详情</a>
                                                    
                                                    <c:if test="${merchant.status == 0}">
                                                        <!-- 待审核状态：可以批准或拒绝 -->
                                                        <form action="${pageContext.request.contextPath}/admin/merchants" method="post" style="display: inline;">
                                                            <input type="hidden" name="action" value="approve">
                                                            <input type="hidden" name="merchantId" value="${merchant.id}">
                                                            <button type="submit" class="btn btn-sm btn-success">批准</button>
                                                        </form>
                                                        <form action="${pageContext.request.contextPath}/admin/merchants" method="post" style="display: inline;">
                                                            <input type="hidden" name="action" value="reject">
                                                            <input type="hidden" name="merchantId" value="${merchant.id}">
                                                            <button type="submit" class="btn btn-sm btn-danger" 
                                                                    onclick="return confirm('确定要拒绝该商家申请吗？')">拒绝</button>
                                                        </form>
                                                    </c:if>
                                                    
                                                    <c:if test="${merchant.status == 1}">
                                                        <!-- 已批准状态：只能设为待审核 -->
                                                        <form action="${pageContext.request.contextPath}/admin/merchants" method="post" style="display: inline;">
                                                            <input type="hidden" name="action" value="updateStatus">
                                                            <input type="hidden" name="merchantId" value="${merchant.id}">
                                                            <input type="hidden" name="status" value="0">
                                                            <button type="submit" class="btn btn-sm btn-warning" 
                                                                    onclick="return confirm('确定要将该商家状态设为待审核吗？')">设为待审核</button>
                                                        </form>
                                                    </c:if>
                                                    
                                                    <c:if test="${merchant.status == -1}">
                                                        <!-- 已拒绝状态：只能设为待审核 -->
                                                        <form action="${pageContext.request.contextPath}/admin/merchants" method="post" style="display: inline;">
                                                            <input type="hidden" name="action" value="updateStatus">
                                                            <input type="hidden" name="merchantId" value="${merchant.id}">
                                                            <input type="hidden" name="status" value="0">
                                                            <button type="submit" class="btn btn-sm btn-warning" 
                                                                    onclick="return confirm('确定要将该商家状态设为待审核吗？')">设为待审核</button>
                                                        </form>
                                                    </c:if>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                            
                            <!-- 分页控件 -->
                            <c:if test="${not empty pagination and pagination.totalPages > 1}">
                                <nav aria-label="商家分页导航">
                                    <ul class="pagination justify-content-center">
                                        <!-- 首页 -->
                                        <c:if test="${pagination.currentPage > 1}">
                                            <li class="page-item">
                                                <a class="page-link" href="?page=1&status=${param.status}" aria-label="首页">
                                                    <span aria-hidden="true">首页</span>
                                                </a>
                                            </li>
                                        </c:if>
                                        
                                        <!-- 上一页 -->
                                        <li class="page-item ${!pagination.hasPrevious() ? 'disabled' : ''}">
                                            <a class="page-link ${!pagination.hasPrevious() ? 'disabled' : ''}" 
                                               href="?page=${pagination.previousPage}&status=${param.status}" 
                                               aria-label="上一页"
                                               ${!pagination.hasPrevious() ? 'tabindex="-1" aria-disabled="true"' : ''}>
                                                <span aria-hidden="true">上一页</span>
                                            </a>
                                        </li>
                                        
                                        <!-- 页码 -->
                                        <c:forEach var="pageNum" items="${pagination.pageRange}">
                                            <li class="page-item ${pageNum == pagination.currentPage ? 'active' : ''}">
                                                <a class="page-link" href="?page=${pageNum}&status=${param.status}">${pageNum}</a>
                                            </li>
                                        </c:forEach>
                                        
                                        <!-- 下一页 -->
                                        <li class="page-item ${!pagination.hasNext() ? 'disabled' : ''}">
                                            <a class="page-link ${!pagination.hasNext() ? 'disabled' : ''}" 
                                               href="?page=${pagination.nextPage}&status=${param.status}" 
                                               aria-label="下一页"
                                               ${!pagination.hasNext() ? 'tabindex="-1" aria-disabled="true"' : ''}>
                                                <span aria-hidden="true">下一页</span>
                                            </a>
                                        </li>
                                        
                                        <!-- 末页 -->
                                        <c:if test="${pagination.currentPage < pagination.totalPages}">
                                            <li class="page-item">
                                                <a class="page-link" href="?page=${pagination.totalPages}&status=${param.status}" aria-label="末页">
                                                    <span aria-hidden="true">末页</span>
                                                </a>
                                            </li>
                                        </c:if>
                                    </ul>
                                </nav>
                            </c:if>
                        </c:if>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>