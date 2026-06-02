<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>个人信息 - 简易电商平台</title>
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
                <!-- 显示消息 -->
                <c:if test="${not empty errorMessage}">
                    <div class="alert alert-danger alert-dismissible fade show" role="alert">
                        ${errorMessage}
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                </c:if>
                
                <c:if test="${not empty successMessage}">
                    <div class="alert alert-success alert-dismissible fade show" role="alert">
                        ${successMessage}
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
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
                        <strong>注意：</strong>您的账户已被冻结，无法进行购买等操作。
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
                                <form action="${pageContext.request.contextPath}/buyer/appeal" method="post">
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
                        <p>由于您的账户已被冻结，您只能查看个人信息，无法进行购物等操作。</p>
                    </div>
                </c:if>
                
                <!-- Tab导航 -->
                <ul class="nav nav-tabs" id="profileTab" role="tablist">
                    <li class="nav-item" role="presentation">
                        <button class="nav-link <c:if test="${empty activeTab or activeTab ne 'address'}">active</c:if>" 
                                id="profile-tab" data-bs-toggle="tab" data-bs-target="#profile" type="button" role="tab">个人信息</button>
                    </li>
                    <li class="nav-item" role="presentation">
                        <button class="nav-link <c:if test="${activeTab eq 'address'}">active</c:if>" 
                                id="address-tab" data-bs-toggle="tab" data-bs-target="#address" type="button" role="tab">收货地址</button>
                    </li>
                </ul>
                
                <!-- Tab内容 -->
                <div class="tab-content" id="profileTabContent">
                    <!-- 个人信息标签页 -->
                    <div class="tab-pane fade <c:if test="${empty activeTab or activeTab ne 'address'}">show active</c:if>" 
                         id="profile" role="tabpanel">
                        <div class="card mt-3">
                            <div class="card-header d-flex justify-content-between align-items-center">
                                <h5>个人信息</h5>
                                <a href="${pageContext.request.contextPath}/buyer/account-closure" class="btn btn-sm btn-danger"
                                   onclick="return confirm('您确定要注销账户吗？此操作不可逆。')">注销账户</a>
                            </div>
                            <div class="card-body">
                                <form action="${pageContext.request.contextPath}/buyer/profile" method="post">
                                    <input type="hidden" name="action" value="updateProfile">
                                    
                                    <div class="mb-3">
                                        <label for="realName" class="form-label">真实姓名</label>
                                        <input type="text" class="form-control" id="realName" name="realName" value="${buyer.realName}" required>
                                    </div>
                                    
                                    <div class="mb-3">
                                        <label for="phone" class="form-label">手机号</label>
                                        <input type="tel" class="form-control" id="phone" name="phone" value="${buyer.phone}">
                                    </div>
                                    
                                    <div class="mb-3">
                                        <label class="form-label">性别</label>
                                        <div>
                                            <div class="form-check form-check-inline">
                                                <input class="form-check-input" type="radio" name="gender" id="genderUnknown" value="0" ${empty buyer.gender or buyer.gender == 0 ? 'checked' : ''}>
                                                <label class="form-check-label" for="genderUnknown">未知</label>
                                            </div>
                                            <div class="form-check form-check-inline">
                                                <input class="form-check-input" type="radio" name="gender" id="genderMale" value="1" ${buyer.gender == 1 ? 'checked' : ''}>
                                                <label class="form-check-label" for="genderMale">男</label>
                                            </div>
                                            <div class="form-check form-check-inline">
                                                <input class="form-check-input" type="radio" name="gender" id="genderFemale" value="2" ${buyer.gender == 2 ? 'checked' : ''}>
                                                <label class="form-check-label" for="genderFemale">女</label>
                                            </div>
                                        </div>
                                    </div>
                                    
                                    <div class="mb-3">
                                        <label for="birthday" class="form-label">生日</label>
                                        <input type="date" class="form-control" id="birthday" name="birthday" value="${buyer.birthday}">
                                    </div>
                                    
                                    <button type="submit" class="btn btn-primary" <c:if test="${user.status == 0}">disabled</c:if>>保存信息</button>
                                </form>
                            </div>
                        </div>
                    </div>
                    
                    <!-- 收货地址标签页 -->
                    <div class="tab-pane fade <c:if test="${activeTab eq 'address'}">show active</c:if>" 
                         id="address" role="tabpanel">
                        <div class="card mt-3">
                            <div class="card-header">
                                <h5>收货地址</h5>
                            </div>
                            <div class="card-body">
                                <!-- 地址列表 -->
                                <c:if test="${not empty addresses}">
                                    <div class="row">
                                        <c:forEach var="address" items="${addresses}">
                                            <div class="col-md-6 mb-3">
                                                <div class="card">
                                                    <div class="card-body">
                                                        <h6 class="card-title">
                                                            ${address.receiverName}
                                                            <c:if test="${address.isDefault == 1}">
                                                                <span class="badge bg-primary">默认</span>
                                                            </c:if>
                                                        </h6>
                                                        <p class="card-text">
                                                            ${address.province} ${address.city} ${address.district}<br>
                                                            ${address.detailAddress}<br>
                                                            电话: ${address.phone}
                                                        </p>
                                                        <button class="btn btn-sm btn-outline-primary" <c:if test="${user.status == 0}">disabled</c:if>
                                                                onclick="editAddress(${address.id}, '${address.receiverName}', '${address.phone}', '${address.province}', '${address.city}', '${address.district}', '${address.detailAddress}', ${address.isDefault})">编辑</button>
                                                        <button class="btn btn-sm btn-outline-danger" <c:if test="${user.status == 0}">disabled</c:if>
                                                                onclick="deleteAddress(${address.id})">删除</button>
                                                    </div>
                                                </div>
                                            </div>
                                        </c:forEach>
                                    </div>
                                </c:if>
                                
                                <!-- 添加/编辑地址表单 -->
                                <div class="mt-3">
                                    <h6 id="formTitle">添加收货地址</h6>
                                    <form action="${pageContext.request.contextPath}/buyer/profile" method="post">
                                        <input type="hidden" name="action" id="formAction" value="addAddress">
                                        <input type="hidden" name="addressId" id="addressId">
                                        
                                        <div class="row">
                                            <div class="col-md-6 mb-3">
                                                <label for="receiverName" class="form-label">收货人</label>
                                                <input type="text" class="form-control" id="receiverName" name="receiverName" required <c:if test="${user.status == 0}">disabled</c:if>>
                                            </div>
                                            <div class="col-md-6 mb-3">
                                                <label for="addressPhone" class="form-label">手机号</label>
                                                <input type="tel" class="form-control" id="addressPhone" name="addressPhone" required <c:if test="${user.status == 0}">disabled</c:if>>
                                            </div>
                                        </div>
                                        
                                        <div class="row">
                                            <div class="col-md-4 mb-3">
                                                <label for="province" class="form-label">省份</label>
                                                <input type="text" class="form-control" id="province" name="province" required <c:if test="${user.status == 0}">disabled</c:if>>
                                            </div>
                                            <div class="col-md-4 mb-3">
                                                <label for="city" class="form-label">城市</label>
                                                <input type="text" class="form-control" id="city" name="city" required <c:if test="${user.status == 0}">disabled</c:if>>
                                            </div>
                                            <div class="col-md-4 mb-3">
                                                <label for="district" class="form-label">区/县</label>
                                                <input type="text" class="form-control" id="district" name="district" required <c:if test="${user.status == 0}">disabled</c:if>>
                                            </div>
                                        </div>
                                        
                                        <div class="mb-3">
                                            <label for="detailAddress" class="form-label">详细地址</label>
                                            <input type="text" class="form-control" id="detailAddress" name="detailAddress" required <c:if test="${user.status == 0}">disabled</c:if>>
                                        </div>
                                        
                                        <div class="mb-3 form-check">
                                            <input type="checkbox" class="form-check-input" id="isDefault" name="isDefault" value="1" <c:if test="${user.status == 0}">disabled</c:if>>
                                            <label class="form-check-label" for="isDefault">设为默认地址</label>
                                        </div>
                                        
                                        <button type="submit" class="btn btn-primary" id="submitBtn" <c:if test="${user.status == 0}">disabled</c:if>>保存地址</button>
                                        <button type="button" class="btn btn-secondary" onclick="cancelEdit()" <c:if test="${user.status == 0}">disabled</c:if>>取消</button>
                                    </form>
                                </div>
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
            if (confirm("确定要退出登录吗？")) {
                window.location.href = "${pageContext.request.contextPath}/logout";
            }
        }
        
        function deleteAddress(addressId) {
            if (confirm("确定要删除这个地址吗？")) {
                const form = document.createElement('form');
                form.method = 'post';
                form.action = '${pageContext.request.contextPath}/buyer/profile';
                
                const actionInput = document.createElement('input');
                actionInput.type = 'hidden';
                actionInput.name = 'action';
                actionInput.value = 'deleteAddress';
                form.appendChild(actionInput);
                
                const addressIdInput = document.createElement('input');
                addressIdInput.type = 'hidden';
                addressIdInput.name = 'addressId';
                addressIdInput.value = addressId;
                form.appendChild(addressIdInput);
                
                document.body.appendChild(form);
                form.submit();
            }
        }
        
        function editAddress(addressId, receiverName, phone, province, city, district, detailAddress, isDefault) {
            // 设置表单为编辑模式
            document.getElementById('formTitle').innerText = '编辑收货地址';
            document.getElementById('formAction').value = 'updateAddress';
            document.getElementById('addressId').value = addressId;
            document.getElementById('receiverName').value = receiverName;
            document.getElementById('addressPhone').value = phone;
            document.getElementById('province').value = province;
            document.getElementById('city').value = city;
            document.getElementById('district').value = district;
            document.getElementById('detailAddress').value = detailAddress;
            document.getElementById('isDefault').checked = (isDefault === 1);
            document.getElementById('submitBtn').innerText = '更新地址';
        }
        
        function cancelEdit() {
            // 重置表单
            document.getElementById('formTitle').innerText = '添加收货地址';
            document.getElementById('formAction').value = 'addAddress';
            document.getElementById('addressId').value = '';
            document.getElementById('receiverName').value = '';
            document.getElementById('addressPhone').value = '';
            document.getElementById('province').value = '';
            document.getElementById('city').value = '';
            document.getElementById('district').value = '';
            document.getElementById('detailAddress').value = '';
            document.getElementById('isDefault').checked = false;
            document.getElementById('submitBtn').innerText = '保存地址';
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
            // 移除此功能，因为买家中心页面不需要显示购物车数量
        });
    </script>
</body>
</html>