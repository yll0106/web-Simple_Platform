<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>商品评价 - 简易电商平台</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        .star-rating {
            direction: rtl;
            unicode-bidi: bidi-override;
            color: #ddd;
        }
        .star-rating input[type="radio"] {
            display: none;
        }
        .star-rating label {
            display: inline-block;
            padding: 0;
            cursor: pointer;
        }
        .star-rating label:before {
            content: "\2605";
            font-size: 24px;
        }
        .star-rating input[type="radio"]:checked ~ label:before,
        .star-rating input[type="radio"]:hover ~ label:before {
            color: #ffc107;
        }
    </style>
</head>
<body>
    <!-- 导航栏 -->
    <nav class="navbar navbar-expand-lg navbar-dark bg-primary">
        <div class="container">
            <a class="navbar-brand" href="${pageContext.request.contextPath}/products">简易电商平台</a>
            <div class="navbar-nav ms-auto">
                <c:if test="${not empty user}">
                    <span class="navbar-text me-3">欢迎, ${user.username}!</span>
                    <a class="btn btn-outline-light" href="#" onclick="logout()">退出</a>
                </c:if>
            </div>
        </div>
    </nav>

    <div class="container mt-4">
        <div class="row">
            <!-- 侧边栏，已使用统一导航菜单 -->
            <%@ include file="buyer-sidebar.jsp" %>
            <!-- 主内容区 -->
            <div class="col-md-9">
                <!-- 账户冻结提示 -->
                <c:if test="${not empty user and user.status == 0}">
                    <div class="alert alert-warning">
                        <p><strong>账户冻结提醒：</strong>您的账户已被冻结，无法进行购物等操作。</p>
                        <p>您可以前往<a href="${pageContext.request.contextPath}/buyer/profile">个人信息页面</a>查看详细信息并提交解冻申诉。</p>
                    </div>
                </c:if>
                
                <div class="card">
                    <div class="card-header">
                        <h4>商品评价</h4>
                    </div>
                    <div class="card-body">
                        <c:if test="${not empty param.error}">
                            <div class="alert alert-danger">
                                ${param.error}
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty param.success}">
                            <div class="alert alert-success">
                                评价提交成功！
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty order}">
                            <div class="alert alert-info">
                                <p>请对以下商品进行评价：</p>
                            </div>
                            
                            <!-- 订单信息 -->
                            <div class="row mb-4">
                                <div class="col-md-6">
                                    <h5>订单信息</h5>
                                    <table class="table table-borderless">
                                        <tr>
                                            <td><strong>订单号:</strong></td>
                                            <td>${order.id}</td>
                                        </tr>
                                        <tr>
                                            <td><strong>订单金额:</strong></td>
                                            <td>¥${order.totalAmount}</td>
                                        </tr>
                                        <tr>
                                            <td><strong>下单时间:</strong></td>
                                            <td>${order.formattedCreatedAt}</td>
                                        </tr>
                                    </table>
                                </div>
                            </div>
                            
                            <!-- 订单商品 -->
                            <h5>请选择要评价的商品</h5>
                            <c:forEach var="item" items="${orderItems}">
                                <div class="card mb-3">
                                    <div class="card-body">
                                        <div class="d-flex mb-3">
                                            <c:choose>
                                                <c:when test="${not empty item.product.imageUrl}">
                                                    <img src="${pageContext.request.contextPath}/${item.product.imageUrl}" 
                                                         alt="${item.product.name}" 
                                                         style="width: 80px; height: 80px; object-fit: cover;" class="me-3">
                                                </c:when>
                                                <c:otherwise>
                                                    <div class="bg-light d-flex align-items-center justify-content-center me-3" 
                                                         style="width: 80px; height: 80px;">
                                                        <span class="text-muted">无图片</span>
                                                    </div>
                                                </c:otherwise>
                                            </c:choose>
                                            <div>
                                                <h6>${item.product.name}</h6>
                                                <p class="text-muted mb-1">${item.product.description}</p>
                                                <p class="mb-0">单价: ¥${item.price} 数量: ${item.quantity} 小计: ¥${item.price * item.quantity}</p>
                                            </div>
                                        </div>
                                        
                                        <c:choose>
                                            <c:when test="${item.reviewed}">
                                                <div class="alert alert-success">
                                                    <i class="fas fa-check-circle"></i> 该商品已评价
                                                </div>
                                            </c:when>
                                            <c:otherwise>
                                                <form action="${pageContext.request.contextPath}/buyer/review" method="post">
                                                    <input type="hidden" name="action" value="writeReview">
                                                    <input type="hidden" name="orderId" value="${order.id}">
                                                    <input type="hidden" name="orderItemId" value="${item.id}">
                                                    <input type="hidden" name="productId" value="${item.product.id}">
                                                    <input type="hidden" name="page" value="${param.page != null ? param.page : '1'}">
                                                    
                                                    <div class="mb-3">
                                                        <label class="form-label">评分</label>
                                                        <div class="star-rating">
                                                            <input type="radio" id="star5-${item.id}" name="rating" value="5" required <c:if test="${user.status == 0}">disabled</c:if>>
                                                            <label for="star5-${item.id}" <c:if test="${user.status == 0}">style="cursor:not-allowed"</c:if>></label>
                                                            <input type="radio" id="star4-${item.id}" name="rating" value="4" <c:if test="${user.status == 0}">disabled</c:if>>
                                                            <label for="star4-${item.id}" <c:if test="${user.status == 0}">style="cursor:not-allowed"</c:if>></label>
                                                            <input type="radio" id="star3-${item.id}" name="rating" value="3" <c:if test="${user.status == 0}">disabled</c:if>>
                                                            <label for="star3-${item.id}" <c:if test="${user.status == 0}">style="cursor:not-allowed"</c:if>></label>
                                                            <input type="radio" id="star2-${item.id}" name="rating" value="2" <c:if test="${user.status == 0}">disabled</c:if>>
                                                            <label for="star2-${item.id}" <c:if test="${user.status == 0}">style="cursor:not-allowed"</c:if>></label>
                                                            <input type="radio" id="star1-${item.id}" name="rating" value="1" <c:if test="${user.status == 0}">disabled</c:if>>
                                                            <label for="star1-${item.id}" <c:if test="${user.status == 0}">style="cursor:not-allowed"</c:if>></label>
                                                        </div>
                                                    </div>
                                                    
                                                    <div class="mb-3">
                                                        <label for="comment-${item.id}" class="form-label">评价内容</label>
                                                        <textarea class="form-control" id="comment-${item.id}" name="comment" rows="3" placeholder="请输入您的评价内容..." <c:if test="${user.status == 0}">disabled</c:if>></textarea>
                                                    </div>
                                                    
                                                    <button type="submit" class="btn btn-primary" <c:if test="${user.status == 0}">disabled</c:if>>提交评价</button>
                                                </form>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>
                            </c:forEach>
                            
                            <div class="mt-3">
                                <a href="${pageContext.request.contextPath}/buyer/orders?status=completed&page=${param.page != null ? param.page : '1'}" class="btn btn-secondary btn-sm">返回订单列表</a>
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
            if (confirm("确定要退出登录吗？")) {
                window.location.href = "${pageContext.request.contextPath}/logout";
            }
        }
    </script>
</body>
</html>