<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>购物车 - 简易电商平台</title>
    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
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
                        <h4>我的购物车</h4>
                    </div>
                    <div class="card-body">
                        <c:if test="${empty cartItems}">
                            <div class="alert alert-info">
                                <p>您的购物车是空的。</p>
                                <a href="${pageContext.request.contextPath}/products" class="btn btn-primary">去购物</a>
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty cartItems}">
                            <div class="table-responsive">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>
                                                <input type="checkbox" id="selectAll" onclick="toggleSelectAll(this)" <c:if test="${user.status == 0}">disabled</c:if>>
                                                <label for="selectAll" class="ms-1">全选</label>
                                            </th>
                                            <th>商品信息</th>
                                            <th>单价</th>
                                            <th>数量</th>
                                            <th>小计</th>
                                            <th>操作</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="item" items="${cartItems}">
                                            <tr>
                                                <td>
                                                    <input type="checkbox" name="selectedProducts" value="${item.product.id}" 
                                                           onchange="updateSelectedCount()" <c:if test="${user.status == 0}">disabled</c:if>>
                                                </td>
                                                <td>
                                                    <div class="d-flex">
                                                        <div class="me-3">
                                                            <c:choose>
                                                                <c:when test="${not empty item.product.imageUrl}">
                                                                    <img src="${item.product.imageUrl}" alt="${item.product.name}" style="width: 80px; height: 80px; object-fit: cover;">
                                                                </c:when>
                                                                <c:otherwise>
                                                                    <div class="bg-light d-flex align-items-center justify-content-center" style="width: 80px; height: 80px;">
                                                                        <span>无图片</span>
                                                                    </div>
                                                                </c:otherwise>
                                                            </c:choose>
                                                        </div>
                                                        <div>
                                                            <h6>${item.product.name}</h6>
                                                            <p class="text-muted">${item.product.description}</p>
                                                        </div>
                                                    </div>
                                                </td>
                                                <td>¥${item.product.price}</td>
                                                <td>
                                                    <form action="${pageContext.request.contextPath}/buyer/cart" method="post" class="d-inline">
                                                        <input type="hidden" name="action" value="update">
                                                        <input type="hidden" name="productId" value="${item.product.id}">
                                                        <div class="input-group" style="width: 120px;">
                                                            <input type="number" class="form-control form-control-sm" name="quantity" value="${item.quantity}" min="1" <c:if test="${user.status == 0}">disabled</c:if>>
                                                            <button class="btn btn-outline-secondary btn-sm" type="submit" <c:if test="${user.status == 0}">disabled</c:if>>更新</button>
                                                        </div>
                                                    </form>
                                                </td>
                                                <td>¥${item.subtotal}</td>
                                                <td>
                                                    <form action="${pageContext.request.contextPath}/buyer/cart" method="post" class="d-inline">
                                                        <input type="hidden" name="action" value="remove">
                                                        <input type="hidden" name="productId" value="${item.product.id}">
                                                        <button type="submit" class="btn btn-danger btn-sm" <c:if test="${user.status == 0}">disabled</c:if>>删除</button>
                                                    </form>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                                
                                <!-- 分页控件 -->
                                <c:if test="${not empty pagination and pagination.totalPages > 1}">
                                    <nav aria-label="购物车分页导航">
                                        <ul class="pagination justify-content-center">
                                            <!-- 首页 -->
                                            <c:if test="${pagination.currentPage > 1}">
                                                <li class="page-item">
                                                    <a class="page-link" href="?page=1" aria-label="首页">
                                                        <span aria-hidden="true">首页</span>
                                                    </a>
                                                </li>
                                            </c:if>
                                            
                                            <!-- 上一页 -->
                                            <li class="page-item ${!pagination.hasPrevious() ? 'disabled' : ''}">
                                                <a class="page-link ${!pagination.hasPrevious() ? 'disabled' : ''}" 
                                                   href="?page=${pagination.previousPage}" 
                                                   aria-label="上一页"
                                                   ${!pagination.hasPrevious() ? 'tabindex="-1" aria-disabled="true"' : ''}>
                                                    <span aria-hidden="true">上一页</span>
                                                </a>
                                            </li>
                                            
                                            <!-- 页码 -->
                                            <c:forEach var="pageNum" items="${pagination.pageRange}">
                                                <li class="page-item ${pageNum == pagination.currentPage ? 'active' : ''}">
                                                    <a class="page-link" href="?page=${pageNum}">${pageNum}</a>
                                                </li>
                                            </c:forEach>
                                            
                                            <!-- 下一页 -->
                                            <li class="page-item ${!pagination.hasNext() ? 'disabled' : ''}">
                                                <a class="page-link ${!pagination.hasNext() ? 'disabled' : ''}" 
                                                   href="?page=${pagination.nextPage}" 
                                                   aria-label="下一页"
                                                   ${!pagination.hasNext() ? 'tabindex="-1" aria-disabled="true"' : ''}>
                                                    <span aria-hidden="true">下一页</span>
                                                </a>
                                            </li>
                                            
                                            <!-- 末页 -->
                                            <c:if test="${pagination.currentPage < pagination.totalPages}">
                                                <li class="page-item">
                                                    <a class="page-link" href="?page=${pagination.totalPages}" aria-label="末页">
                                                        <span aria-hidden="true">末页</span>
                                                    </a>
                                                </li>
                                            </c:if>
                                        </ul>
                                    </nav>
                                </c:if>
                                
                                <c:if test="${empty cartItems}">
                                    <div class="alert alert-info">
                                        <p>购物车为空</p>
                                    </div>
                                </c:if>
                                
                                <c:if test="${not empty cartItems}">
                                    <div class="d-flex justify-content-between align-items-center">
                                        <div>
                                            <strong>总计: ¥<span id="totalAmount">${totalAmount}</span></strong>
                                        </div>
                                        <div>
                                            <button type="button" class="btn btn-secondary me-2" onclick="clearCart()" <c:if test="${user.status == 0}">disabled</c:if>>清空购物车</button>
                                            <button type="button" class="btn btn-success" onclick="checkoutSelected()" <c:if test="${user.status == 0}">disabled</c:if>>结算选中商品</button>
                                        </div>
                                    </div>
                                </c:if>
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
        
        // 更新购物车数量
        function updateCartCount() {
            fetch('${pageContext.request.contextPath}/buyer/cart-item-count')
            .then(response => response.json())
            .then(data => {
                document.getElementById('cart-count').textContent = data.count;
            })
            .catch(error => {
                console.error('Error:', error);
            });
        }
        
        // 页面加载完成后获取购物车数量
        document.addEventListener('DOMContentLoaded', function() {
            updateCartCount();
        });
        
        // 全选/取消全选
        function toggleSelectAll(source) {
            const checkboxes = document.getElementsByName('selectedProducts');
            for (let i = 0; i < checkboxes.length; i++) {
                checkboxes[i].checked = source.checked;
            }
            updateSelectedCount();
        }
        
        // 更新选中商品数量
        function updateSelectedCount() {
            const checkboxes = document.getElementsByName('selectedProducts');
            let count = 0;
            for (let i = 0; i < checkboxes.length; i++) {
                if (checkboxes[i].checked) {
                    count++;
                }
            }
            document.getElementById('selectedCount').textContent = count;
        }
        
        // 清空购物车
        function clearCart() {
            if (confirm('确定要清空购物车吗？')) {
                const form = document.createElement('form');
                form.method = 'POST';
                form.action = '${pageContext.request.contextPath}/buyer/cart';
                
                const actionInput = document.createElement('input');
                actionInput.type = 'hidden';
                actionInput.name = 'action';
                actionInput.value = 'clear';
                
                form.appendChild(actionInput);
                document.body.appendChild(form);
                form.submit();
            }
        }
        
        // 结算选中商品
        function checkoutSelected() {
            const checkboxes = document.getElementsByName('selectedProducts');
            let hasSelected = false;
            
            // 检查是否有选中的商品
            for (let i = 0; i < checkboxes.length; i++) {
                if (checkboxes[i].checked) {
                    hasSelected = true;
                    break;
                }
            }
            
            if (!hasSelected) {
                alert('请至少选择一件商品进行结算');
                return;
            }
            
            // 创建表单并通过POST方式提交选中的商品
            const form = document.createElement('form');
            form.method = 'POST';
            form.action = '${pageContext.request.contextPath}/buyer/cart';
            
            // 添加action参数
            const actionInput = document.createElement('input');
            actionInput.type = 'hidden';
            actionInput.name = 'action';
            actionInput.value = 'checkoutSelected';
            form.appendChild(actionInput);
            
            // 添加选中的商品ID
            for (let i = 0; i < checkboxes.length; i++) {
                if (checkboxes[i].checked) {
                    const productIdInput = document.createElement('input');
                    productIdInput.type = 'hidden';
                    productIdInput.name = 'selectedProducts';
                    productIdInput.value = checkboxes[i].value;
                    form.appendChild(productIdInput);
                }
            }
            
            document.body.appendChild(form);
            form.submit();
        }
    </script>
</body>
</html>