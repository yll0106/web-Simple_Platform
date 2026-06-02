<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>申诉管理 - 管理员后台</title>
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
                        <h4>申诉管理</h4>
                    </div>
                    <div class="card-body">
                        <!-- 显示成功或错误消息 -->
                        <c:if test="${not empty param.success}">
                            <div class="alert alert-success alert-dismissible fade show" role="alert">
                                <%= java.net.URLDecoder.decode(request.getParameter("success"), "UTF-8") %>
                                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty param.error}">
                            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                <%= java.net.URLDecoder.decode(request.getParameter("error"), "UTF-8") %>
                                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                            </div>
                        </c:if>
                        
                        <!-- 申诉表格 -->
                        <c:if test="${empty appeals}">
                            <div class="alert alert-info">暂无待处理的申诉</div>
                        </c:if>
                        
                        <c:if test="${not empty appeals}">
                            <div class="table-responsive">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>ID</th>
                                            <th>用户名</th>
                                            <th>申诉原因</th>
                                            <th>提交时间</th>
                                            <th>操作</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="appeal" items="${appeals}">
                                            <tr>
                                                <td>${appeal.id}</td>
                                                <td>${appeal.username}</td>
                                                <td>${appeal.reason}</td>
                                                <td>
                                                    <c:if test="${not empty appeal.createdTime}">
                                                        <fmt:formatDate value="${appeal.createdTime}" pattern="yyyy-MM-dd HH:mm:ss"/>
                                                    </c:if>
                                                    <c:if test="${empty appeal.createdTime}">
                                                        未知时间
                                                    </c:if>
                                                </td>
                                                <td>
                                                    <!-- 处理申诉的模态框触发按钮 -->
                                                    <button type="button" class="btn btn-sm btn-primary" data-bs-toggle="modal" data-bs-target="#processAppealModal${appeal.id}">
                                                        处理
                                                    </button>
                                                    
                                                    <!-- 处理申诉的模态框 -->
                                                    <div class="modal fade" id="processAppealModal${appeal.id}" tabindex="-1" aria-labelledby="processAppealModalLabel${appeal.id}" aria-hidden="true">
                                                        <div class="modal-dialog">
                                                            <div class="modal-content">
                                                                <div class="modal-header">
                                                                    <h5 class="modal-title" id="processAppealModalLabel${appeal.id}">处理申诉</h5>
                                                                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                                                                </div>
                                                                <div class="modal-body">
                                                                    <form action="${pageContext.request.contextPath}/admin/appeals" method="post">
                                                                        <input type="hidden" name="action" value="processAppeal">
                                                                        <input type="hidden" name="appealId" value="${appeal.id}">
                                                                        <input type="hidden" name="userId" value="${appeal.userId}">
                                                                        <div class="mb-3">
                                                                            <label class="form-label"><strong>用户名:</strong></label>
                                                                            <p class="form-control-plaintext">${appeal.username}</p>
                                                                        </div>
                                                                        <div class="mb-3">
                                                                            <label class="form-label"><strong>申诉内容:</strong></label>
                                                                            <div class="border p-3 rounded">
                                                                                <p class="mb-0">${appeal.reason}</p>
                                                                            </div>
                                                                        </div>
                                                                        <div class="mb-3">
                                                                            <label class="form-label"><strong>提交时间:</strong></label>
                                                                            <p class="form-control-plaintext">
                                                                                <c:if test="${not empty appeal.createdTime}">
                                                                                    <fmt:formatDate value="${appeal.createdTime}" pattern="yyyy-MM-dd HH:mm:ss"/>
                                                                                </c:if>
                                                                                <c:if test="${empty appeal.createdTime}">
                                                                                    未知时间
                                                                                </c:if>
                                                                            </p>
                                                                        </div>
                                                                        <div class="mb-3">
                                                                            <label class="form-label">处理决定</label>
                                                                            <div>
                                                                                <div class="form-check form-check-inline">
                                                                                    <input class="form-check-input" type="radio" name="decision" id="approve${appeal.id}" value="approved" checked>
                                                                                    <label class="form-check-label" for="approve${appeal.id}">批准</label>
                                                                                </div>
                                                                                <div class="form-check form-check-inline">
                                                                                    <input class="form-check-input" type="radio" name="decision" id="reject${appeal.id}" value="rejected">
                                                                                    <label class="form-check-label" for="reject${appeal.id}">拒绝</label>
                                                                                </div>
                                                                            </div>
                                                                        </div>
                                                                        <div class="mb-3">
                                                                            <label for="adminRemarks${appeal.id}" class="form-label">处理说明（可选）</label>
                                                                            <textarea class="form-control" id="adminRemarks${appeal.id}" name="adminRemarks" rows="3" 
                                                                                      placeholder="可输入额外的处理说明..."></textarea>
                                                                        </div>
                                                                        <div class="modal-footer">
                                                                            <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                                                                            <button type="submit" class="btn btn-primary">确认处理</button>
                                                                        </div>
                                                                    </form>
                                                                </div>
                                                            </div>
                                                        </div>
                                                    </div>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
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