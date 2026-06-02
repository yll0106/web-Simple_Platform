<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>商品管理 - 简易电商平台</title>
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
                <!-- 账户冻结提示 -->
                <c:if test="${not empty user and user.status == 0}">
                    <div class="alert alert-warning">
                        <p><strong>账户冻结提醒：</strong>您的账户已被冻结，无法进行商品管理等操作。</p>
                        <p>您可以前往<a href="${pageContext.request.contextPath}/merchant/profile">商家信息页面</a>查看详细信息并提交解冻申诉。</p>
                    </div>
                </c:if>
                
                <div class="card">
                    <div class="card-header d-flex justify-content-between align-items-center">
                        <h4>商品管理</h4>
                        <c:if test="${merchant.status == 1 and user.status != 0}">
                            <button class="btn btn-primary" data-bs-toggle="modal" data-bs-target="#addProductModal">添加商品</button>
                        </c:if>
                    </div>
                    <div class="card-body">
                        <!-- 显示审核状态 -->
                        <c:if test="${merchant.status == 0}">
                            <div class="alert alert-warning">
                                <strong>注意：</strong>您的商家资质正在审核中，审核通过前无法管理商品。
                            </div>
                        </c:if>
                        <c:if test="${merchant.status == -1}">
                            <div class="alert alert-danger">
                                <strong>注意：</strong>您的商家资质审核未通过，请联系管理员了解详情。
                            </div>
                        </c:if>
                        
                        <!-- 搜索表单 -->
                        <form class="row g-3 mb-4" method="get" action="${pageContext.request.contextPath}/merchant/products">
                            <div class="col-md-8">
                                <input type="text" class="form-control" name="keyword" placeholder="输入商品名称或描述进行搜索..." 
                                       value="${keyword}" <c:if test="${user.status == 0}">disabled</c:if>>
                            </div>
                            <div class="col-md-4">
                                <button type="submit" class="btn btn-outline-primary" <c:if test="${user.status == 0}">disabled</c:if>>搜索</button>
                                <c:if test="${not empty keyword}">
                                    <a href="${pageContext.request.contextPath}/merchant/products" class="btn btn-outline-secondary" <c:if test="${user.status == 0}">disabled</c:if>>清除搜索</a>
                                </c:if>
                            </div>
                        </form>
                        
                        <c:if test="${not empty param.success}">
                            <div class="alert alert-success alert-dismissible fade show" role="alert">
                                ${param.success}
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty param.error}">
                            <div class="alert alert-danger alert-dismissible fade show" role="alert">
                                ${param.error}
                                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
                            </div>
                        </c:if>
                        
                        <c:if test="${not empty products}">
                            <div class="table-responsive">
                                <table class="table table-striped">
                                    <thead>
                                        <tr>
                                            <th>图片</th>
                                            <th>商品名称</th>
                                            <th>描述</th>
                                            <th>价格</th>
                                            <th>库存</th>
                                            <th>状态</th>
                                            <th>操作</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="product" items="${products}">
                                            <tr>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${not empty product.imageUrl}">
                                                            <img src="${pageContext.request.contextPath}/${product.imageUrl}" 
                                                                 alt="${product.name}" 
                                                                 style="width: 60px; height: 60px; object-fit: cover;">
                                                        </c:when>
                                                        <c:otherwise>
                                                            <div class="bg-light d-flex align-items-center justify-content-center" 
                                                                 style="width: 60px; height: 60px;">
                                                                <span class="text-muted">无图片</span>
                                                            </div>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>${product.name}</td>
                                                <td>${product.description}</td>
                                                <td>¥${product.price}</td>
                                                <td>${product.stock}</td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${product.status == 1}">
                                                            <span class="badge bg-success">在售</span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge bg-secondary">下架</span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td>
                                                    <c:if test="${merchant.status == 1 and user.status != 0}">
                                                        <button class="btn btn-sm btn-primary me-1" 
                                                                onclick="editProduct(${product.id})">编辑</button>
                                                        <button class="btn btn-sm btn-danger me-1" 
                                                                onclick="deleteProduct(${product.id})">删除</button>
                                                        <c:choose>
                                                            <c:when test="${product.status == 1}">
                                                                <button class="btn btn-sm btn-warning" 
                                                                        onclick="toggleStatus(${product.id}, 0)">下架</button>
                                                            </c:when>
                                                            <c:otherwise>
                                                                <button class="btn btn-sm btn-success" 
                                                                        onclick="toggleStatus(${product.id}, 1)">上架</button>
                                                            </c:otherwise>
                                                        </c:choose>
                                                    </c:if>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                                
                                <!-- 分页控件 -->
                                <c:if test="${not empty pagination and pagination.totalPages > 1}">
                                    <nav aria-label="商品分页导航">
                                        <ul class="pagination justify-content-center">
                                            <!-- 首页 -->
                                            <c:if test="${pagination.currentPage > 1}">
                                                <li class="page-item">
                                                    <a class="page-link" href="?page=1${!empty param.keyword ? '&keyword=' += param.keyword : ''}" aria-label="首页">
                                                        <span aria-hidden="true">首页</span>
                                                    </a>
                                                </li>
                                            </c:if>
                                            
                                            <!-- 上一页 -->
                                            <li class="page-item ${!pagination.hasPrevious() ? 'disabled' : ''}">
                                                <a class="page-link ${!pagination.hasPrevious() ? 'disabled' : ''}" 
                                                   href="?page=${pagination.previousPage}${!empty param.keyword ? '&keyword=' += param.keyword : ''}" 
                                                   aria-label="上一页"
                                                   ${!pagination.hasPrevious() ? 'tabindex="-1" aria-disabled="true"' : ''}>
                                                    <span aria-hidden="true">上一页</span>
                                                </a>
                                            </li>
                                            
                                            <!-- 页码 -->
                                            <c:forEach var="pageNum" items="${pagination.pageRange}">
                                                <li class="page-item ${pageNum == pagination.currentPage ? 'active' : ''}">
                                                    <a class="page-link" href="?page=${pageNum}${!empty param.keyword ? '&keyword=' += param.keyword : ''}">${pageNum}</a>
                                                </li>
                                            </c:forEach>
                                            
                                            <!-- 下一页 -->
                                            <li class="page-item ${!pagination.hasNext() ? 'disabled' : ''}">
                                                <a class="page-link ${!pagination.hasNext() ? 'disabled' : ''}" 
                                                   href="?page=${pagination.nextPage}${!empty param.keyword ? '&keyword=' += param.keyword : ''}" 
                                                   aria-label="下一页"
                                                   ${!pagination.hasNext() ? 'tabindex="-1" aria-disabled="true"' : ''}>
                                                    <span aria-hidden="true">下一页</span>
                                                </a>
                                            </li>
                                            
                                            <!-- 末页 -->
                                            <c:if test="${pagination.currentPage < pagination.totalPages}">
                                                <li class="page-item">
                                                    <a class="page-link" href="?page=${pagination.totalPages}${!empty param.keyword ? '&keyword=' += param.keyword : ''}" aria-label="末页">
                                                        <span aria-hidden="true">末页</span>
                                                    </a>
                                                </li>
                                            </c:if>
                                        </ul>
                                    </nav>
                                </c:if>
                                
                                <c:if test="${empty products}">
                                    <div class="alert alert-info">
                                        <p>暂无商品</p>
                                    </div>
                                </c:if>
                            </div>
                        </c:if>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- 添加商品模态框 -->
    <div class="modal fade" id="addProductModal" tabindex="-1" aria-labelledby="addProductModalLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/merchant/products" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="action" value="add">
                    <div class="modal-header">
                        <h5 class="modal-title" id="addProductModalLabel">添加商品</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label for="productName" class="form-label">商品名称</label>
                            <input type="text" class="form-control" id="productName" name="name" required>
                        </div>
                        <div class="mb-3">
                            <label for="productDescription" class="form-label">商品描述</label>
                            <textarea class="form-control" id="productDescription" name="description" rows="3"></textarea>
                        </div>
                        <div class="mb-3">
                            <label for="productPrice" class="form-label">价格</label>
                            <input type="number" class="form-control" id="productPrice" name="price" step="0.01" min="0" required>
                        </div>
                        <div class="mb-3">
                            <label for="productStock" class="form-label">库存</label>
                            <input type="number" class="form-control" id="productStock" name="stock" min="0" required>
                        </div>
                        <div class="mb-3">
                            <label for="productCategory" class="form-label">分类</label>
                            <select class="form-select" id="productCategory" name="categoryId" required>
                                <option value="">请选择分类</option>
                                <c:forEach var="category" items="${categories}">
                                    <option value="${category.id}">${category.name}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label for="productImage" class="form-label">商品图片</label>
                            <input type="file" class="form-control" id="productImage" name="image" accept="image/*">
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                        <button type="submit" class="btn btn-primary">添加</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- 编辑商品模态框 -->
    <div class="modal fade" id="editProductModal" tabindex="-1" aria-labelledby="editProductModalLabel" aria-hidden="true">
        <div class="modal-dialog">
            <div class="modal-content">
                <form action="${pageContext.request.contextPath}/merchant/products" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" id="editProductId" name="id">
                    <input type="hidden" id="currentPage" name="page" value="${param.page != null ? param.page : 1}">
                    <div class="modal-header">
                        <h5 class="modal-title" id="editProductModalLabel">编辑商品</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body">
                        <div class="mb-3">
                            <label for="editProductName" class="form-label">商品名称</label>
                            <input type="text" class="form-control" id="editProductName" name="name" required>
                        </div>
                        <div class="mb-3">
                            <label for="editProductDescription" class="form-label">商品描述</label>
                            <textarea class="form-control" id="editProductDescription" name="description" rows="3"></textarea>
                        </div>
                        <div class="mb-3">
                            <label for="editProductPrice" class="form-label">价格</label>
                            <input type="number" class="form-control" id="editProductPrice" name="price" step="0.01" min="0" required>
                        </div>
                        <div class="mb-3">
                            <label for="editProductStock" class="form-label">库存</label>
                            <input type="number" class="form-control" id="editProductStock" name="stock" min="0" required>
                        </div>
                        <div class="mb-3">
                            <label for="editProductCategory" class="form-label">分类</label>
                            <select class="form-select" id="editProductCategory" name="categoryId" required>
                                <option value="">请选择分类</option>
                                <c:forEach var="category" items="${categories}">
                                    <option value="${category.id}">${category.name}</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label for="editProductStatus" class="form-label">状态</label>
                            <select class="form-select" id="editProductStatus" name="status">
                                <option value="1">上架</option>
                                <option value="0">下架</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label for="editProductImage" class="form-label">商品图片</label>
                            <input type="file" class="form-control" id="editProductImage" name="image" accept="image/*">
                            <div class="form-text">选择新图片以替换现有图片</div>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">取消</button>
                        <button type="submit" class="btn btn-primary">保存</button>
                    </div>
                </form>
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
        
        function editProduct(id) {
            fetch('${pageContext.request.contextPath}/merchant/products/' + id)
                .then(response => response.json())
                .then(data => {
                    document.getElementById('editProductId').value = data.id;
                    document.getElementById('editProductName').value = data.name;
                    document.getElementById('editProductDescription').value = data.description;
                    document.getElementById('editProductPrice').value = data.price;
                    document.getElementById('editProductStock').value = data.stock;
                    document.getElementById('editProductCategory').value = data.categoryId;
                    document.getElementById('editProductStatus').value = data.status;
                    // 设置当前页码
                    document.getElementById('currentPage').value = new URLSearchParams(window.location.search).get('page') || 1;
                    var editModal = new bootstrap.Modal(document.getElementById('editProductModal'));
                    editModal.show();
                })
                .catch(error => console.error('Error:', error));
        }
        
        function deleteProduct(id) {
            if (confirm('确定要删除这个商品吗？')) {
                var form = document.createElement('form');
                form.method = 'POST';
                form.action = '${pageContext.request.contextPath}/merchant/products';
                
                var actionInput = document.createElement('input');
                actionInput.type = 'hidden';
                actionInput.name = 'action';
                actionInput.value = 'delete';
                form.appendChild(actionInput);
                
                var idInput = document.createElement('input');
                idInput.type = 'hidden';
                idInput.name = 'id';
                idInput.value = id;
                form.appendChild(idInput);
                
                document.body.appendChild(form);
                form.submit();
            }
        }
        
        function toggleStatus(id, status) {
            var form = document.createElement('form');
            form.method = 'POST';
            form.action = '${pageContext.request.contextPath}/merchant/products';
            
            var actionInput = document.createElement('input');
            actionInput.type = 'hidden';
            actionInput.name = 'action';
            actionInput.value = 'toggleStatus';
            form.appendChild(actionInput);
            
            var idInput = document.createElement('input');
            idInput.type = 'hidden';
            idInput.name = 'id';
            idInput.value = id;
            form.appendChild(idInput);
            
            var statusInput = document.createElement('input');
            statusInput.type = 'hidden';
            statusInput.name = 'status';
            statusInput.value = status;
            form.appendChild(statusInput);
            
            document.body.appendChild(form);
            form.submit();
        }
    </script>
</body>
</html>