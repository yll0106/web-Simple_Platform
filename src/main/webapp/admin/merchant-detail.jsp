<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>商家详情 - 管理员后台</title>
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
                        <h4>商家详情</h4>
                    </div>
                    <div class="card-body">
                        <c:if test="${empty merchant}">
                            <div class="alert alert-warning">
                                <p>商家不存在。</p>
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty merchant}">
                            <div class="row">
                                <div class="col-md-6">
                                    <h5>商家信息</h5>
                                    <table class="table table-borderless">
                                        <tr>
                                            <td><strong>商家ID:</strong></td>
                                            <td>${merchant.id}</td>
                                        </tr>
                                        <tr>
                                            <td><strong>店铺名称:</strong></td>
                                            <td>${merchant.shopName}</td>
                                        </tr>
                                        <tr>
                                            <td><strong>联系信息:</strong></td>
                                            <td>${merchant.contactInfo}</td>
                                        </tr>
                                        <tr>
                                            <td><strong>状态:</strong></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${merchant.status == 1}">正常营业</c:when>
                                                    <c:when test="${merchant.status == 0}">待审核</c:when>
                                                    <c:otherwise>已关闭</c:otherwise>
                                                </c:choose>
                                            </td>
                                        </tr>
                                    </table>
                                </div>
                                
                                <div class="col-md-6">
                                    <h5>销售统计</h5>
                                    <table class="table table-borderless">
                                        <tr>
                                            <td><strong>本月销售额:</strong></td>
                                            <td>¥${monthlyRevenue}</td>
                                        </tr>
                                        <tr>
                                            <td><strong>年度销售额:</strong></td>
                                            <td>¥${annualRevenue}</td>
                                        </tr>
                                    </table>
                                </div>
                            </div>
                            
                            <h5 class="mt-4">商品信息</h5>
                            <c:if test="${empty products}">
                                <div class="alert alert-info">该商家暂无商品</div>
                            </c:if>
                            
                            <c:if test="${not empty products}">
                                <div class="table-responsive">
                                    <table class="table table-striped">
                                        <thead>
                                            <tr>
                                                <th>商品ID</th>
                                                <th>商品名称</th>
                                                <th>价格</th>
                                                <th>库存</th>
                                                <th>状态</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            <c:forEach var="product" items="${products}">
                                                <tr>
                                                    <td>${product.id}</td>
                                                    <td>${product.name}</td>
                                                    <td>¥${product.price}</td>
                                                    <td>${product.stock}</td>
                                                    <td>
                                                        <c:choose>
                                                            <c:when test="${product.status == 1}">
                                                                <span class="badge bg-success">上架</span>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <span class="badge bg-secondary">下架</span>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </td>
                                                </tr>
                                            </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </c:if>
                        </c:if>
                        
                        <div class="d-grid gap-2 d-md-flex justify-content-md-end">
                            <a href="${pageContext.request.contextPath}/admin/merchants" class="btn btn-primary">返回商家列表</a>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>