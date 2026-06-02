<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%
// 这是一个测试页面，用于检查买家数据一致性
// 注意：在生产环境中应该移除这个页面或添加适当的访问控制
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>买家数据测试</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <div class="container mt-5">
        <h1>买家数据一致性测试</h1>
        
        <div class="alert alert-info">
            <p>这个页面用于测试买家数据的一致性。请确保：</p>
            <ol>
                <li>所有买家用户在buyers表中都有对应的记录</li>
                <li>所有buyers记录都关联到有效的用户</li>
                <li>所有addresses记录都关联到有效的买家</li>
            </ol>
        </div>
        
        <div class="row mt-4">
            <div class="col-md-6">
                <div class="card">
                    <div class="card-header">
                        <h5>测试操作</h5>
                    </div>
                    <div class="card-body">
                        <p>您可以执行以下操作来测试系统：</p>
                        <ol>
                            <li><a href="login.jsp">登录现有买家账户</a>并检查个人信息</li>
                            <li><a href="register.jsp">注册新买家账户</a>并登录检查</li>
                            <li>修改个人信息并保存</li>
                            <li>检查数据库中的数据是否同步更新</li>
                        </ol>
                    </div>
                </div>
            </div>
            
            <div class="col-md-6">
                <div class="card">
                    <div class="card-header">
                        <h5>数据库验证查询</h5>
                    </div>
                    <div class="card-body">
                        <p>在MySQL中执行以下查询来验证数据一致性：</p>
                        <pre>
-- 检查孤立的买家记录
SELECT b.id, b.user_id 
FROM buyers b 
LEFT JOIN users u ON b.user_id = u.id 
WHERE u.id IS NULL;

-- 检查缺少买家记录的买家用户
SELECT u.id, u.username 
FROM users u 
WHERE u.role = 'buyer' 
AND u.id NOT IN (SELECT user_id FROM buyers);
                        </pre>
                    </div>
                </div>
            </div>
        </div>
        
        <div class="mt-4">
            <a href="products" class="btn btn-primary">返回首页</a>
        </div>
    </div>
</body>
</html>