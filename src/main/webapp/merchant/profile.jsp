<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>商家信息 - 简易电商平台</title>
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

    <div class="container-fluid mt-4">
        <div class="row">
            <!-- 侧边栏，已使用统一导航菜单 -->
            <%@ include file="merchant-sidebar.jsp" %>
            <!-- 主内容区 -->
            <div class="col-md-9">
                <div class="card">
                    <div class="card-header d-flex justify-content-between align-items-center">
                        <h4>商家信息</h4>
                        <a href="${pageContext.request.contextPath}/merchant/account-closure" class="btn btn-sm btn-danger"
                           onclick="return confirm('您确定要注销账户吗？此操作不可逆。')">注销账户</a>
                    </div>
                    <div class="card-body">
                        <c:if test="${not empty successMessage}">
                            <div class="alert alert-success">${successMessage}</div>
                        </c:if>
                        
                        <c:if test="${not empty errorMessage}">
                            <div class="alert alert-danger">${errorMessage}</div>
                        </c:if>
                        
                        <!-- 显示申诉处理结果 -->
                        <c:if test="${not empty sessionScope.appealResult}">
                            <div class="alert alert-info alert-dismissible fade show" role="alert">
                                <p><strong>申诉处理结果：</strong>${sessionScope.appealResult}</p>
                                <p><strong>处理状态：</strong>
                                    <c:choose>
                                        <c:when test="${sessionScope.appealStatus == 'approved'}">
                                            <span class="badge bg-success">已批准</span>
                                        </c:when>
                                        <c:when test="${sessionScope.appealStatus == 'rejected'}">
                                            <span class="badge bg-danger">已拒绝</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-secondary">未知</span>
                                        </c:otherwise>
                                    </c:choose>
                                </p>
                                <c:if test="${not empty sessionScope.processedAt}">
                                    <p><strong>处理时间：</strong>${sessionScope.processedAt}</p>
                                </c:if>
                                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                            </div>
                            <% 
                                // 清除会话中的申诉结果，确保只显示一次
                                session.removeAttribute("appealResult");
                                session.removeAttribute("appealStatus");
                                session.removeAttribute("processedAt");
                            %>
                        </c:if>
                        
                        <!-- 如果用户被冻结且还没有申诉，则显示申诉按钮 -->
                        <c:if test="${user.status == 0}">
                            <div class="alert alert-warning">
                                <strong>注意：</strong>您的账户已被冻结，无法进行商家相关操作。
                                <c:if test="${empty hasPendingAppeal}">
                                    <button type="button" class="btn btn-sm btn-warning ms-2" data-bs-toggle="modal" data-bs-target="#appealModal">
                                        提交解冻申诉
                                    </button>
                                </c:if>
                            </div>
                            
                            <!-- 申诉模态框 -->
                            <div class="modal fade" id="appealModal" tabindex="-1" aria-labelledby="appealModalLabel" aria-hidden="true">
                                <div class="modal-dialog">
                                    <div class="modal-content">
                                        <div class="modal-header">
                                            <h5 class="modal-title" id="appealModalLabel">账户解冻申诉</h5>
                                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                        </div>
                                        <form action="${pageContext.request.contextPath}/merchant/appeal" method="post">
                                            <div class="modal-body">
                                                <div class="mb-3">
                                                    <label for="appealReason" class="form-label">申诉原因</label>
                                                    <textarea class="form-control" id="appealReason" name="reason" rows="4" 
                                                              placeholder="请详细描述您的申诉理由">${param.reason}</textarea>
                                                </div>
                                            </div>
                                            <div class="modal-footer">
                                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                                                <button type="submit" class="btn btn-primary">提交申诉</button>
                                            </div>
                                        </form>
                                    </div>
                                </div>
                            </div>
                        </c:if>
                        
                        <!-- 功能限制提示 -->
                        <c:if test="${user.status == 0}">
                            <div class="alert alert-info">
                                <p>由于您的账户已被冻结，您只能查看和修改商家信息，无法进行商品管理、订单处理等操作。</p>
                            </div>
                        </c:if>
                        
                        <!-- 显示审核状态 -->
                        <c:if test="${merchant.status == 0}">
                            <div class="alert alert-warning">
                                <strong>注意：</strong>您的商家资质正在审核中，在审核通过前，除修改店铺信息外无法使用其他功能。
                            </div>
                        </c:if>
                        <c:if test="${merchant.status == -1}">
                            <div class="alert alert-danger">
                                <strong>注意：</strong>您的商家资质审核未通过，请联系管理员了解详情。
                            </div>
                        </c:if>
                        
                        <form action="${pageContext.request.contextPath}/merchant/profile" method="post">
                            <div class="mb-3">
                                <label for="shopName" class="form-label">店铺名称</label>
                                <input type="text" class="form-control" id="shopName" name="shopName" 
                                       value="${merchant.shopName}" required <c:if test="${user.status == 0}">disabled</c:if>>
                            </div>
                            
                            <div class="mb-3">
                                <label for="contactInfo" class="form-label">联系信息</label>
                                <textarea class="form-control" id="contactInfo" name="contactInfo" rows="3" <c:if test="${user.status == 0}">disabled</c:if>>${merchant.contactInfo}</textarea>
                            </div>
                            
                            <div class="mb-3">
                                <label for="status" class="form-label">店铺状态</label>
                                <c:choose>
                                    <c:when test="${merchant.status != 1}">
                                        <!-- 如果未通过审核，只显示未激活状态 -->
                                        <select class="form-select" id="status" name="status" disabled>
                                            <option value="0" selected>未激活</option>
                                        </select>
                                        <div class="form-text">需要管理员审核通过后才能选择营业状态</div>
                                    </c:when>
                                    <c:otherwise>
                                        <!-- 如果已通过审核，可以选择营业状态 -->
                                        <select class="form-select" id="status" name="status" <c:if test="${user.status == 0}">disabled</c:if>>
                                            <option value="1" ${merchant.status == 1 ? 'selected' : ''}>正常营业</option>
                                            <option value="2" ${merchant.status == 2 ? 'selected' : ''}>停止营业</option>
                                        </select>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                            
                            <button type="submit" class="btn btn-primary" <c:if test="${user.status == 0}">disabled</c:if>>保存信息</button>
                        </form>
                        
                        <!-- 如果商家未激活且还没有申诉，则显示申诉按钮 -->
                        <c:if test="${merchant.status == 0 && empty hasPendingAppeal}">
                            <div class="mt-3">
                                <button type="button" class="btn btn-warning" data-bs-toggle="modal" data-bs-target="#merchantAppealModal">
                                    提交资质审核申诉
                                </button>
                            </div>
                            
                            <!-- 申诉模态框 -->
                            <div class="modal fade" id="merchantAppealModal" tabindex="-1" aria-labelledby="merchantAppealModalLabel" aria-hidden="true">
                                <div class="modal-dialog">
                                    <div class="modal-content">
                                        <div class="modal-header">
                                            <h5 class="modal-title" id="merchantAppealModalLabel">商家资质审核申诉</h5>
                                            <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                        </div>
                                        <form action="${pageContext.request.contextPath}/merchant/appeal" method="post">
                                            <div class="modal-body">
                                                <div class="mb-3">
                                                    <label for="merchantAppealReason" class="form-label">申诉原因</label>
                                                    <textarea class="form-control" id="merchantAppealReason" name="reason" rows="4" 
                                                              placeholder="请详细描述您的商家资质信息，包括但不限于营业执照、经营品类、经验等">${param.reason}</textarea>
                                                </div>
                                            </div>
                                            <div class="modal-footer">
                                                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                                                <button type="submit" class="btn btn-primary">提交申诉</button>
                                            </div>
                                        </form>
                                    </div>
                                </div>
                            </div>
                        </c:if>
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