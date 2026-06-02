<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>${empty category ? '添加' : '编辑'}分类 - 管理员后台</title>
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
                        <h4>${empty category ? '添加' : '编辑'}分类</h4>
                    </div>
                    <div class="card-body">
                        <form action="${pageContext.request.contextPath}/admin/category" method="post">
                            <input type="hidden" name="action" value="${empty category ? 'create' : 'update'}">
                            <c:if test="${not empty category}">
                                <input type="hidden" name="id" value="${category.id}">
                            </c:if>
                            
                            <div class="mb-3">
                                <label for="name" class="form-label">分类名称 *</label>
                                <input type="text" class="form-control ${not empty param.nameError ? 'is-invalid' : ''}" 
                                       id="name" name="name" value="${not empty param.name ? param.name : category.name}" 
                                       placeholder="请输入分类名称">
                                <c:if test="${not empty param.nameError}">
                                    <div class="invalid-feedback">
                                        ${param.nameError}
                                    </div>
                                </c:if>
                                <div class="form-text">分类名称不能为空，且不能重复，最多50个字符</div>
                            </div>
                            
                            <div class="mb-3">
                                <label for="description" class="form-label">描述</label>
                                <textarea class="form-control ${not empty param.descriptionError ? 'is-invalid' : ''}" 
                                          id="description" name="description" rows="3" 
                                          placeholder="请输入分类描述">${not empty param.description ? param.description : category.description}</textarea>
                                <c:if test="${not empty param.descriptionError}">
                                    <div class="invalid-feedback">
                                        ${param.descriptionError}
                                    </div>
                                </c:if>
                                <div class="form-text">最多200个字符</div>
                            </div>
                            
                            <div class="d-flex justify-content-between">
                                <a href="${pageContext.request.contextPath}/admin/category" class="btn btn-secondary">返回列表</a>
                                <button type="submit" class="btn btn-primary">${empty category ? '添加' : '保存'}分类</button>
                            </div>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>