<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>分类管理 - 管理员后台</title>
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
                    <div class="card-header d-flex justify-content-between align-items-center">
                        <h4>分类管理</h4>
                        <a href="${pageContext.request.contextPath}/admin/category?action=edit" class="btn btn-primary">添加新分类</a>
                    </div>
                    <div class="card-body">
                        <!-- 成功消息 -->
                        <c:if test="${not empty param.success}">
                            <div class="alert alert-success alert-dismissible fade show" role="alert">
                                <c:choose>
                                    <c:when test="${param.success eq 'created'}">分类创建成功！</c:when>
                                    <c:when test="${param.success eq 'updated'}">分类更新成功！</c:when>
                                    <c:when test="${param.success eq 'deleted'}">分类删除成功！</c:when>
                                </c:choose>
                                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                            </div>
                        </c:if>

                        <!-- 错误消息 -->
                        <c:if test="${not empty param.error}">
                            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                <c:choose>
                                    <c:when test="${param.error eq 'creation_failed'}">分类创建失败，请稍后重试。</c:when>
                                    <c:when test="${param.error eq 'update_failed'}">分类更新失败，请稍后重试。</c:when>
                                    <c:when test="${param.error eq 'deletion_failed'}">分类删除失败，请确认该分类下没有商品后再删除。</c:when>
                                    <c:when test="${param.error eq 'invalid_id'}">无效的分类ID。</c:when>
                                    <c:otherwise>操作失败，请稍后重试。</c:otherwise>
                                </c:choose>
                                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                            </div>
                        </c:if>

                        <div class="table-responsive">
                            <c:choose>
                                <c:when test="${empty categories}">
                                    <p class="text-muted">暂无分类数据。</p>
                                </c:when>
                                <c:otherwise>
                                    <table class="table table-striped table-hover">
                                        <thead>
                                            <tr>
                                                <th>ID</th>
                                                <th>分类名称</th>
                                                <th>描述</th>
                                                <th>操作</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="category" items="${categories}">
                                                <tr>
                                                    <td>${category.id}</td>
                                                    <td>${category.name}</td>
                                                    <td>${category.description}</td>
                                                    <td>
                                                        <a href="${pageContext.request.contextPath}/admin/category?action=edit&id=${category.id}" class="btn btn-sm btn-outline-primary">编辑</a>
                                                        <button type="button" class="btn btn-sm btn-outline-danger" 
                                                                onclick="confirmDelete(${category.id}, '${category.name}')">删除</button>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function confirmDelete(categoryId, categoryName) {
        if (confirm('确定要删除分类 "' + categoryName + '" 吗？此操作不可恢复！')) {
            window.location.href = '${pageContext.request.contextPath}/admin/category?action=delete&id=' + categoryId;
        }
    }
</script>
</body>
</html>