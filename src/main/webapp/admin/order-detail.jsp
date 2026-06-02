<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>订单详情 - 管理员后台</title>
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
                        <h4>订单详情</h4>
                    </div>
                    <div class="card-body">
                        <!-- 显示消息 -->
                        <c:if test="${not empty param.message}">
                            <div class="alert alert-success alert-dismissible fade show" role="alert">
                                ${param.message}
                                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty param.error}">
                            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                ${param.error}
                                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                            </div>
                        </c:if>
                        
                        <c:if test="${empty order}">
                            <div class="alert alert-warning">
                                <p>订单不存在或已被删除。</p>
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty order}">
                            <div class="row">
                                <div class="col-md-6">
                                    <h5>订单信息</h5>
                                    <table class="table table-borderless">
                                        <tr>
                                            <td><strong>订单号:</strong></td>
                                            <td>${order.id}</td>
                                        </tr>
                                        <tr>
                                            <td><strong>买家用户名:</strong></td>
                                            <td>${order.buyerUsername}</td>
                                        </tr>
                                        <tr>
                                            <td><strong>订单状态:</strong></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${order.status == 'pending'}">待支付</c:when>
                                                    <c:when test="${order.status == 'paid'}">已支付</c:when>
                                                    <c:when test="${order.status == 'shipped'}">已发货</c:when>
                                                    <c:when test="${order.status == 'completed'}">已完成</c:when>
                                                    <c:when test="${order.status == 'cancelled'}">已取消</c:when>
                                                    <c:otherwise>${order.status}</c:otherwise>
                                                </c:choose>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td><strong>下单时间:</strong></td>
                                            <td>${order.formattedCreatedAt}</td>
                                        </tr>
                                        <tr>
                                            <td><strong>确认收货时间:</strong></td>
                                            <td>${order.formattedConfirmedAt}</td>
                                        </tr>
                                    </table>
                                </div>
                                
                                <div class="col-md-6">
                                    <h5>支付与配送</h5>
                                    <table class="table table-borderless">
                                        <tr>
                                            <td><strong>支付方式:</strong></td>
                                            <td>
                                                <c:choose>
                                                    <c:when test="${order.paymentMethod == 'alipay'}">支付宝</c:when>
                                                    <c:when test="${order.paymentMethod == 'wechat'}">微信支付</c:when>
                                                    <c:otherwise>${order.paymentMethod}</c:otherwise>
                                                </c:choose>
                                            </td>
                                        </tr>
                                        <tr>
                                            <td><strong>配送地址:</strong></td>
                                            <td>${order.shippingAddress}</td>
                                        </tr>
                                        <tr>
                                            <td><strong>订单总额:</strong></td>
                                            <td>¥${order.totalAmount}</td>
                                        </tr>
                                    </table>
                                </div>
                            </div>
                            
                            <!-- 订单备注 -->
                            <div class="row mt-3">
                                <div class="col-md-12">
                                    <h5>订单备注</h5>
                                    <c:choose>
                                        <c:when test="${order.buyerUsername != '已注销用户'}">
                                            <form action="${pageContext.request.contextPath}/admin/order-action" method="post">
                                                <input type="hidden" name="action" value="updateNote">
                                                <input type="hidden" name="orderId" value="${order.id}">
                                                <div class="mb-3">
                                                    <textarea class="form-control" name="note" rows="3">${order.note}</textarea>
                                                </div>
                                                <button type="submit" class="btn btn-primary">更新备注</button>
                                            </form>
                                        </c:when>
                                        <c:otherwise>
                                            <div class="form-control" readonly rows="3">${order.note}</div>
                                            <div class="alert alert-warning mt-2">
                                                <strong>提示：</strong>该订单属于已注销用户，无法更新备注。
                                            </div>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </div>
                            
                            <!-- 订单操作 -->
                            <div class="row mt-3">
                                <div class="col-md-12">
                                    <!-- 只有非已注销用户的订单才显示操作按钮 -->
                                    <c:if test="${order.buyerUsername != '已注销用户'}">
                                    <h5>订单操作</h5>
                                        <div class="btn-group" role="group">
                                            <!-- 修改状态操作 -->
                                            <div class="dropdown">
                                                <button class="btn btn-secondary dropdown-toggle" type="button" id="statusDropdown" data-bs-toggle="dropdown" aria-expanded="false">
                                                    修改状态
                                                </button>
                                                <ul class="dropdown-menu">
                                                    <li>
                                                        <form action="${pageContext.request.contextPath}/admin/order-action" method="post">
                                                            <input type="hidden" name="action" value="updateStatus">
                                                            <input type="hidden" name="orderId" value="${order.id}">
                                                            <input type="hidden" name="status" value="pending">
                                                            <button type="submit" class="dropdown-item" 
                                                                    onclick="return confirm('确定要将订单状态修改为【待支付】吗？')">待支付</button>
                                                        </form>
                                                    </li>
                                                    <li>
                                                        <form action="${pageContext.request.contextPath}/admin/order-action" method="post">
                                                            <input type="hidden" name="action" value="updateStatus">
                                                            <input type="hidden" name="orderId" value="${order.id}">
                                                            <input type="hidden" name="status" value="paid">
                                                            <button type="submit" class="dropdown-item" 
                                                                    onclick="return confirm('确定要将订单状态修改为【已支付】吗？')">已支付</button>
                                                        </form>
                                                    </li>
                                                    <li>
                                                        <form action="${pageContext.request.contextPath}/admin/order-action" method="post">
                                                            <input type="hidden" name="action" value="updateStatus">
                                                            <input type="hidden" name="orderId" value="${order.id}">
                                                            <input type="hidden" name="status" value="shipped">
                                                            <button type="submit" class="dropdown-item" 
                                                                    onclick="return confirm('确定要将订单状态修改为【已发货】吗？')">已发货</button>
                                                        </form>
                                                    </li>
                                                    <li>
                                                        <form action="${pageContext.request.contextPath}/admin/order-action" method="post">
                                                            <input type="hidden" name="action" value="updateStatus">
                                                            <input type="hidden" name="orderId" value="${order.id}">
                                                            <input type="hidden" name="status" value="completed">
                                                            <button type="submit" class="dropdown-item" 
                                                                    onclick="return confirm('确定要将订单状态修改为【已完成】吗？')">已完成</button>
                                                        </form>
                                                    </li>
                                                    <li>
                                                        <form action="${pageContext.request.contextPath}/admin/order-action" method="post">
                                                            <input type="hidden" name="action" value="updateStatus">
                                                            <input type="hidden" name="orderId" value="${order.id}">
                                                            <input type="hidden" name="status" value="cancelled">
                                                            <button type="submit" class="dropdown-item" 
                                                                    onclick="return confirm('确定要将订单状态修改为【已取消】吗？')">已取消</button>
                                                        </form>
                                                    </li>
                                                </ul>
                                            </div>
                                            
                                            <!-- 取消订单操作 -->
                                            <c:if test="${order.status == 'pending' || order.status == 'paid'}">
                                                <form action="${pageContext.request.contextPath}/admin/order-action" method="post" class="d-inline">
                                                    <input type="hidden" name="action" value="cancelOrder">
                                                    <input type="hidden" name="orderId" value="${order.id}">
                                                    <button type="submit" class="btn btn-danger" 
                                                            onclick="return confirm('确定要取消该订单吗？')">取消订单</button>
                                                </form>
                                            </c:if>
                                        </div>
                                    </c:if>
                                    
                                    <!-- 对于已注销用户的提示 -->
                                    <c:if test="${order.buyerUsername == '已注销用户'}">
                                        <div class="alert alert-warning mt-3">
                                            <strong>提示：</strong>该订单属于已注销用户，无法进行状态修改操作。
                                        </div>
                                    </c:if>
                                </div>
                            </div>
                            
                            <h5 class="mt-4">商品信息</h5>
                            <div class="table-responsive">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>商品名称</th>
                                            <th>单价</th>
                                            <th>数量</th>
                                            <th>小计</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:if test="${empty orderItems}">
                                            <tr>
                                                <td colspan="4" class="text-center">暂无商品信息</td>
                                            </tr>
                                        </c:if>
                                        <c:forEach var="item" items="${orderItems}">
                                            <tr>
                                                <td>${item.product.name}</td>
                                                <td>¥${item.price}</td>
                                                <td>${item.quantity}</td>
                                                <td>¥${item.subtotal}</td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:if>
                        
                        <div class="d-grid gap-2 d-md-flex justify-content-md-end">
                            <%-- 构建带参数的返回链接 --%>
                            <c:url var="backUrl" value="/admin/orders">
                                <c:if test="${not empty param.page}">
                                    <c:param name="page" value="${param.page}" />
                                </c:if>
                                <c:if test="${not empty param.status}">
                                    <c:param name="status" value="${param.status}" />
                                </c:if>
                                <c:if test="${not empty param.keyword}">
                                    <c:param name="keyword" value="${param.keyword}" />
                                </c:if>
                            </c:url>
                            <a href="${backUrl}" class="btn btn-primary">返回订单列表</a>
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