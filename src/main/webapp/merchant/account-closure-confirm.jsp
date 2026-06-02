<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>账户注销确认 - 简易电商平台</title>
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

    <div class="container mt-5">
        <div class="row justify-content-center">
            <div class="col-md-8">
                <div class="card">
                    <div class="card-header">
                        <h4>账户注销确认</h4>
                    </div>
                    <div class="card-body">
                        <c:if test="${not empty errorMessage}">
                            <div class="alert alert-danger">${errorMessage}</div>
                        </c:if>
                        
                        <div class="alert alert-warning">
                            <h5 class="alert-heading">重要提醒!</h5>
                            <p>您即将注销您的商家账户，此操作不可逆转。请仔细阅读以下事项：</p>
                            <ul>
                                <li>您的商家信息将被永久删除</li>
                                <li>您的所有商品将被下架并删除</li>
                                <li>您的销售记录将被匿名化处理（保留订单流水供平台统计）</li>
                                <li>您的收入统计数据将被移除</li>
                                <li>与此账户相关的所有申诉信息将被清除</li>
                                <li>此操作无法撤销</li>
                            </ul>
                        </div>
                        
                        <form action="${pageContext.request.contextPath}/merchant/account-closure" method="post">
                            <div class="mb-3">
                                <label for="confirmation" class="form-label">确认短语</label>
                                <input type="text" class="form-control" id="confirmation" name="confirmation" 
                                       placeholder="请输入'我确认要注销账户'以继续">
                                <div class="form-text">请输入上述短语以确认您理解注销账户的后果。</div>
                            </div>
                            
                            <div class="d-flex justify-content-between">
                                <a href="${pageContext.request.contextPath}/merchant/profile" class="btn btn-secondary">取消</a>
                                <button type="submit" name="confirm" value="yes" class="btn btn-danger">确认注销</button>
                            </div>
                        </form>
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