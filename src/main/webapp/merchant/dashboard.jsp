<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>销售统计 - 简易电商平台</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
    <!-- 检查用户是否已登录 -->
    <c:if test="${empty sessionScope.user}">
        <c:redirect url="/login.jsp"/>
    </c:if>
    
    <c:if test="${sessionScope.user.role != 'merchant'}">
        <c:redirect url="/products"/>
    </c:if>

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

    <div class="container-fluid mt-4">
        <div class="row">
            <!-- 侧边栏，已使用统一导航菜单 -->
            <%@ include file="merchant-sidebar.jsp" %>
            <!-- 主内容区 -->
            <div class="col-md-9">
                <div class="row">
                    <div class="col-md-2">
                        <div class="card text-white bg-primary mb-3">
                            <div class="card-header">今日订单</div>
                            <div class="card-body">
                                <h5 class="card-title">${todayOrderCount}</h5>
                                <p class="card-text">新增订单数</p>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-2">
                        <div class="card text-white bg-secondary mb-3">
                            <div class="card-header">待处理订单</div>
                            <div class="card-body">
                                <h5 class="card-title">${pendingOrderCount}</h5>
                                <p class="card-text">需发货</p>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-2">
                        <div class="card text-white bg-success mb-3">
                            <div class="card-header">今日销售额</div>
                            <div class="card-body">
                                <h5 class="card-title">¥<fmt:formatNumber value="${todayRevenue}" pattern="#,##0.00"/></h5>
                                <p class="card-text">总收入</p>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-2">
                        <div class="card text-white bg-info mb-3">
                            <div class="card-header">本周销售额</div>
                            <div class="card-body">
                                <h5 class="card-title">¥<fmt:formatNumber value="${weeklyRevenue}" pattern="#,##0.00"/></h5>
                                <p class="card-text">流水额</p>
                                <c:if test="${weekGrowth >= 0}">
                                    <span class="badge bg-success">↑<fmt:formatNumber value="${weekGrowth}" pattern="#0.00"/>%</span>
                                </c:if>
                                <c:if test="${weekGrowth < 0}">
                                    <span class="badge bg-danger">↓<fmt:formatNumber value="${-weekGrowth}" pattern="#0.00"/>%</span>
                                </c:if>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-2">
                        <div class="card text-white bg-warning mb-3">
                            <div class="card-header">本月销售额</div>
                            <div class="card-body">
                                <h5 class="card-title">¥<fmt:formatNumber value="${monthlyRevenue}" pattern="#,##0.00"/></h5>
                                <p class="card-text">流水额</p>
                                <c:if test="${monthGrowth >= 0}">
                                    <span class="badge bg-success">↑<fmt:formatNumber value="${monthGrowth}" pattern="#0.00"/>%</span>
                                </c:if>
                                <c:if test="${monthGrowth < 0}">
                                    <span class="badge bg-danger">↓<fmt:formatNumber value="${-monthGrowth}" pattern="#0.00"/>%</span>
                                </c:if>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-2">
                        <div class="card text-white bg-danger mb-3">
                            <div class="card-header">年度销售额</div>
                            <div class="card-body">
                                <h5 class="card-title">¥<fmt:formatNumber value="${annualRevenue}" pattern="#,##0.00"/></h5>
                                <p class="card-text">流水额</p>
                                <c:if test="${yearGrowth >= 0}">
                                    <span class="badge bg-success">↑<fmt:formatNumber value="${yearGrowth}" pattern="#0.00"/>%</span>
                                </c:if>
                                <c:if test="${yearGrowth < 0}">
                                    <span class="badge bg-danger">↓<fmt:formatNumber value="${-yearGrowth}" pattern="#0.00"/>%</span>
                                </c:if>
                            </div>
                        </div>
                    </div>
                </div>
                
                <div class="row">
                    <div class="col-md-4">
                        <div class="card mb-3">
                            <div class="card-header">
                                <h5>周销售对比</h5>
                            </div>
                            <div class="card-body">
                                <p>本周销售额：<strong>¥<fmt:formatNumber value="${weeklyRevenue}" pattern="#,##0.00"/></strong></p>
                                <p>上周销售额：<strong>¥<fmt:formatNumber value="${lastWeekRevenue}" pattern="#,##0.00"/></strong></p>
                                <c:if test="${weekGrowth >= 0}">
                                    <p class="text-success">较上周增长 <fmt:formatNumber value="${weekGrowth}" pattern="#0.00"/>%</p>
                                </c:if>
                                <c:if test="${weekGrowth < 0}">
                                    <p class="text-danger">较上周下降 <fmt:formatNumber value="${-weekGrowth}" pattern="#0.00"/>%</p>
                                </c:if>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card mb-3">
                            <div class="card-header">
                                <h5>月销售对比</h5>
                            </div>
                            <div class="card-body">
                                <p>本月销售额：<strong>¥<fmt:formatNumber value="${monthlyRevenue}" pattern="#,##0.00"/></strong></p>
                                <p>上月销售额：<strong>¥<fmt:formatNumber value="${lastMonthRevenue}" pattern="#,##0.00"/></strong></p>
                                <c:if test="${monthGrowth >= 0}">
                                    <p class="text-success">较上月增长 <fmt:formatNumber value="${monthGrowth}" pattern="#0.00"/>%</p>
                                </c:if>
                                <c:if test="${monthGrowth < 0}">
                                    <p class="text-danger">较上月下降 <fmt:formatNumber value="${-monthGrowth}" pattern="#0.00"/>%</p>
                                </c:if>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="card mb-3">
                            <div class="card-header">
                                <h5>年度销售对比</h5>
                            </div>
                            <div class="card-body">
                                <p>本年销售额：<strong>¥<fmt:formatNumber value="${annualRevenue}" pattern="#,##0.00"/></strong></p>
                                <p>去年销售额：<strong>¥<fmt:formatNumber value="${lastYearRevenue}" pattern="#,##0.00"/></strong></p>
                                <c:if test="${yearGrowth >= 0}">
                                    <p class="text-success">较去年增长 <fmt:formatNumber value="${yearGrowth}" pattern="#0.00"/>%</p>
                                </c:if>
                                <c:if test="${yearGrowth < 0}">
                                    <p class="text-danger">较去年下降 <fmt:formatNumber value="${-yearGrowth}" pattern="#0.00"/>%</p>
                                </c:if>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
    
    <!-- Bootstrap JS -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    
    <script>
        function logout() {
            if (confirm('确定要退出登录吗？')) {
                window.location.href = '${pageContext.request.contextPath}/logout';
            }
        }
    </script>
</body>
</html>