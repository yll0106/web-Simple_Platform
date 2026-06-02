<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>用户详情 - 管理员后台</title>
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
            
            <!-- 主内容区 -->
            <div class="col-md-9">
                <div class="card">
                    <div class="card-header">
                        <h4>用户详情</h4>
                    </div>
                    <div class="card-body">
                        <c:if test="${empty userDetail}">
                            <div class="alert alert-danger">用户不存在或已被删除</div>
                        </c:if>
                        
                        <c:if test="${not empty userDetail}">
                            <div class="row">
                                <div class="col-md-6">
                                    <table class="table table-bordered">
                                        <tr>
                                            <th>用户ID:</th>
                                            <td>${userDetail.id}</td>
                                        </tr>
                                        <tr>
                                            <th>用户名:</th>
                                            <td>${userDetail.username}</td>
                                        </tr>
                                        <tr>
                                            <th>邮箱:</th>
                                            <td>${userDetail.email}</td>
                                        </tr>
                                        <tr>
                                            <th>角色:</th>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${userDetail.role == 'admin'}">管理员</c:when>
                                                    <c:when test="${userDetail.role == 'merchant'}">商家</c:when>
                                                    <c:when test="${userDetail.role == 'buyer'}">买家</c:when>
                                                    <c:otherwise>未知</c:otherwise>
                                                </c:choose>
                                            </td>
                                        </tr>
                                        <tr>
                                            <th>状态:</th>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${userDetail.status == 1}">
                                                        <span class="badge bg-success">正常</span>
                                                    </c:when>
                                                    <c:when test="${userDetail.status == 0}">
                                                        <span class="badge bg-danger">冻结</span>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="badge bg-secondary">未知</span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </td>
                                        </tr>
                                    </table>
                                </div>
                            </div>
                            
                            <div class="mt-3">
                                <a href="${pageContext.request.contextPath}/admin/users?page=${param.page}&role=${param.role}" class="btn btn-secondary">返回用户列表</a>
                                
                                <c:if test="${userDetail.status == 1 and userDetail.role != 'admin'}">
                                    <form action="${pageContext.request.contextPath}/admin/users" method="post" style="display: inline;">
                                        <input type="hidden" name="action" value="updateStatus">
                                        <input type="hidden" name="userId" value="${userDetail.id}">
                                        <input type="hidden" name="status" value="0">
                                        <button type="submit" class="btn btn-warning" 
                                                onclick="return confirm('确定要冻结该用户吗？')">冻结用户</button>
                                    </form>
                                </c:if>
                                <c:if test="${userDetail.status != 1}">
                                    <form action="${pageContext.request.contextPath}/admin/users" method="post" style="display: inline;">
                                        <input type="hidden" name="action" value="updateStatus">
                                        <input type="hidden" name="userId" value="${userDetail.id}">
                                        <input type="hidden" name="status" value="1">
                                        <button type="submit" class="btn btn-success" 
                                                onclick="return confirm('确定要解冻该用户吗？')">解冻用户</button>
                                    </form>
                                </c:if>
                            </div>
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