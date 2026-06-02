<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>账户申诉 - 简易电商平台</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <div class="container mt-5">
        <div class="row justify-content-center">
            <div class="col-md-6">
                <div class="card">
                    <div class="card-header">
                        <h3 class="text-center">账户申诉</h3>
                    </div>
                    <div class="card-body">
                        <!-- 显示成功消息 -->
                        <c:if test="${not empty successMessage}">
                            <div class="alert alert-success alert-dismissible fade show" role="alert">
                                <%= java.net.URLDecoder.decode((String)request.getAttribute("successMessage"), "UTF-8") %>
                                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                            </div>
                        </c:if>
                        
                        <!-- 显示错误消息 -->
                        <c:if test="${not empty errorMessage}">
                            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                <%= java.net.URLDecoder.decode((String)request.getAttribute("errorMessage"), "UTF-8") %>
                                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                            </div>
                        </c:if>
                        
                        <c:if test="${empty successMessage and empty errorMessage}">
                            <div class="alert alert-warning">
                                <p>您的账户已被冻结，如有疑问可以通过以下表单提交申诉请求。</p>
                                <p>管理员会在收到申诉后尽快处理您的请求。</p>
                            </div>
                            
                            <!-- 申诉表单 -->
                            <form action="appeal" method="post">
                                <div class="mb-3">
                                    <label for="username" class="form-label">用户名</label>
                                    <input type="text" class="form-control" id="username" name="username" value="${user.username}" disabled>
                                </div>
                                
                                <div class="mb-3">
                                    <label for="appealReason" class="form-label">申诉原因</label>
                                    <textarea class="form-control" id="appealReason" name="appealReason" rows="5" 
                                              placeholder="请详细说明申诉原因，例如：误封、被盗用等情况">${param.appealReason}</textarea>
                                </div>
                                
                                <div class="d-grid">
                                    <button type="submit" class="btn btn-primary">提交申诉</button>
                                </div>
                            </form>
                        </c:if>
                        
                        <c:if test="${not empty successMessage or not empty errorMessage}">
                            <div class="text-center mt-3">
                                <a href="products" class="btn btn-primary">返回首页</a>
                            </div>
                        </c:if>
                        <c:if test="${empty successMessage and empty errorMessage}">
                            <div class="text-center mt-3">
                                <a href="products" class="btn btn-link">返回首页</a>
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