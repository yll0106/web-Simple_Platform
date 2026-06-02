package com.ecommerce.controller;

import com.ecommerce.dao.AddressDAO;
import com.ecommerce.dao.BuyerDAO;
import com.ecommerce.dao.MerchantDAO;
import com.ecommerce.dao.UserDAO;
import com.ecommerce.model.Address;
import com.ecommerce.model.Buyer;
import com.ecommerce.model.Merchant;
import com.ecommerce.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    
    private UserDAO userDAO = new UserDAO();
    private BuyerDAO buyerDAO = new BuyerDAO();
    private AddressDAO addressDAO = new AddressDAO();
    private MerchantDAO merchantDAO = new MerchantDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // 显示注册页面
        request.getRequestDispatcher("/register.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String email = request.getParameter("email");
        String role = request.getParameter("role");
        
        // 检查用户名是否已存在
        if (userDAO.isUsernameExists(username)) {
            request.setAttribute("errorMessage", "用户名已存在！");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
            return;
        }
        
        User user = new User(username, password, email, role);
        
        if (userDAO.registerUser(user)) {
            // 获取刚创建的用户ID
            User newUser = userDAO.findByUsernameAndPassword(username, password);
            if (newUser != null) {
                // 如果注册的是买家，创建默认的买家信息和地址
                if ("buyer".equals(role)) {
                    // 创建买家信息
                    Buyer buyer = new Buyer();
                    buyer.setUserId(newUser.getId());
                    buyer.setRealName("买家" + newUser.getId());
                    buyer.setPhone("13800138" + String.format("%03d", newUser.getId()));
                    buyer.setGender(0);
                    buyerDAO.create(buyer);  // 修复方法名
                    
                    // 创建默认地址
                    Address address = new Address();
                    address.setBuyerId(newUser.getId()); // 使用users表的id而不是buyers表的id
                    address.setReceiverName(buyer.getRealName());
                    address.setPhone(buyer.getPhone());
                    address.setProvince("北京市");
                    address.setCity("北京市");
                    address.setDistrict("朝阳区");
                    address.setDetailAddress("默认地址" + buyer.getId());
                    address.setIsDefault(1);
                    addressDAO.addAddress(address);
                } 
                // 如果注册的是商家，创建默认商家信息
                else if ("merchant".equals(role)) {
                    // 创建默认商家信息
                    Merchant merchant = new Merchant();
                    merchant.setUserId(newUser.getId());
                    merchant.setShopName("默认店铺");
                    merchant.setContactInfo("");
                    merchant.setStatus(0); // 未激活状态，等待审核
                    merchantDAO.create(merchant);
                    
                    // 为新注册的商家创建资质审核申诉
                    merchantDAO.createMerchantAppeal( newUser.getId());
                }
            }
            
            // 根据角色显示不同的成功消息
            if ("merchant".equals(role)) {
                request.setAttribute("successMessage", "注册成功！请完善商家信息并等待管理员审核。");
            } else {
                request.setAttribute("successMessage", "注册成功！请登录。");
            }
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        } else {
            request.setAttribute("errorMessage", "注册失败，请稍后重试！");
            request.getRequestDispatcher("/register.jsp").forward(request, response);
        }
    }
}