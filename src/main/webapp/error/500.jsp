<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>服务器错误 - 简易电商平台</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <div class="container mt-5">
        <div class="row justify-content-center">
            <div class="col-md-8">
                <div class="card">
                    <div class="card-header">
                        <h3>500 - 服务器内部错误</h3>
                    </div>
                    <div class="card-body">
                        <p>抱歉，服务器发生了内部错误。</p>
                        <a href="${pageContext.request.contextPath}/products" class="btn btn-primary">返回首页</a>
                    </div>
                </div>
            </div>
        </div>
    </div>
</body>
</html>