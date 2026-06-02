<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>用户登录 - 简易电商平台</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <div class="container mt-5">
        <div class="row justify-content-center">
            <div class="col-md-6">
                <div class="card">
                    <div class="card-header">
                        <h3 class="text-center">用户登录</h3>
                    </div>
                    <div class="card-body">
                        <!-- 显示错误消息 -->
                        <c:if test="${not empty errorMessage}">
                            <div class="alert alert-danger">${errorMessage}</div>
                        </c:if>
                        
                        <c:if test="${not empty errorMessage and errorMessage.contains('该账号已被冻结')}">
                            <p class="text-muted">该账号已被冻结，请登录后在个人信息页面提交申诉</p>
                        </c:if>
                        
                        <c:if test="${not empty errorMessage and errorMessage.contains('申诉已提交')}">
                            <p class="text-muted">您已提交申诉，请耐心等待管理员处理</p>
                        </c:if>
                        
                        <c:if test="${not empty param.appealResult}">
                            <div class="alert alert-info mt-3">
                                <%= java.net.URLDecoder.decode(request.getParameter("appealResult"), "UTF-8") %>
                            </div>
                        </c:if>
                        
                        <!-- 登录表单 -->
                        <form action="login" method="post">
                            <div class="mb-3">
                                <label for="username" class="form-label">用户名</label>
                                <input type="text" class="form-control" id="username" name="username" required>
                            </div>
                            <div class="mb-3">
                                <label for="password" class="form-label">密码</label>
                                <input type="password" class="form-control" id="password" name="password" required>
                            </div>
                            <div class="d-grid">
                                <button type="submit" class="btn btn-primary">登录</button>
                            </div>
                        </form>
                        
                        <div class="text-center mt-3">
                            <p>还没有账户？<a href="register.jsp">立即注册</a></p>
                        </div>
                    </div>
                </div>
                
                <div class="text-center mt-3">
                    <a href="products" class="btn btn-link">返回首页</a>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>