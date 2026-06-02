package com.ecommerce.controller.buyer;

import com.ecommerce.dao.AddressDAO;
import com.ecommerce.dao.BuyerDAO;
import com.ecommerce.model.Address;
import com.ecommerce.model.Buyer;
import com.ecommerce.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;
import java.util.List;

@WebServlet("/buyer/profile")
public class ProfileServlet extends HttpServlet {
    
    private BuyerDAO buyerDAO = new BuyerDAO();
    private AddressDAO addressDAO = new AddressDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 确保请求使用UTF-8编码
        request.setCharacterEncoding("UTF-8");
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        // 获取买家信息，确保记录存在
        buyerDAO.ensureBuyerExists(user.getId());
        Buyer buyer = buyerDAO.findById(user.getId());
        
        // 确保买家有默认地址
        addressDAO.ensureDefaultAddressExists(user.getId(), buyer.getRealName(), buyer.getPhone());
        
        // 获取买家地址列表
        List<Address> addresses = addressDAO.findAddressesByBuyerId(user.getId());
        
        request.setAttribute("buyer", buyer);
        request.setAttribute("addresses", addresses);
        request.getRequestDispatcher("/buyer/profile.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 确保请求使用UTF-8编码
        request.setCharacterEncoding("UTF-8");
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        if ("updateProfile".equals(action)) {
            updateProfile(request, response, user);
        } else if ("addAddress".equals(action)) {
            addAddress(request, response, user);
        } else if ("updateAddress".equals(action)) {
            updateAddress(request, response, user);
        } else if ("deleteAddress".equals(action)) {
            deleteAddress(request, response, user);
        } else {
            // 默认行为：更新个人信息
            updateProfile(request, response, user);
        }
    }
    
    private void updateProfile(HttpServletRequest request, HttpServletResponse response, User user) 
            throws ServletException, IOException {
        // 获取表单数据
        String realName = request.getParameter("realName");
        String phone = request.getParameter("phone");
        String genderStr = request.getParameter("gender");
        String birthdayStr = request.getParameter("birthday");
        
        int gender = 0;
        try {
            gender = Integer.parseInt(genderStr);
        } catch (NumberFormatException e) {
            // 保持默认值0
        }
        
        LocalDate birthday = null;
        if (birthdayStr != null && !birthdayStr.isEmpty()) {
            try {
                birthday = LocalDate.parse(birthdayStr);
            } catch (DateTimeParseException e) {
                // 保持birthday为null
            }
        }
        
        // 更新买家信息
        buyerDAO.ensureBuyerExists(user.getId());
        Buyer buyer = buyerDAO.findById(user.getId());
        buyer.setRealName(realName);
        buyer.setPhone(phone);
        buyer.setGender(gender);
        buyer.setBirthday(birthday);
        
        boolean success = buyerDAO.update(buyer);
        
        if (success) {
            request.setAttribute("successMessage", "个人信息更新成功！");
        } else {
            request.setAttribute("errorMessage", "个人信息更新失败！");
        }
        
        // 获取更新后的地址列表
        List<Address> addresses = addressDAO.findAddressesByBuyerId(user.getId());
        
        request.setAttribute("buyer", buyer);
        request.setAttribute("addresses", addresses);
        request.getRequestDispatcher("/buyer/profile.jsp").forward(request, response);
    }
    
    private void addAddress(HttpServletRequest request, HttpServletResponse response, User user) 
            throws ServletException, IOException {
        // 获取买家信息
        buyerDAO.ensureBuyerExists(user.getId());
        Buyer buyer = buyerDAO.findById(user.getId());
        
        // 获取地址表单数据
        String receiverName = request.getParameter("receiverName");
        String addressPhone = request.getParameter("addressPhone");
        String province = request.getParameter("province");
        String city = request.getParameter("city");
        String district = request.getParameter("district");
        String detailAddress = request.getParameter("detailAddress");
        String isDefaultStr = request.getParameter("isDefault");
        
        int isDefault = 0;
        if ("1".equals(isDefaultStr)) {
            isDefault = 1;
        }
        
        // 如果设置为默认地址，需要先取消其他默认地址
        if (isDefault == 1) {
            // 这里可以添加取消其他默认地址的逻辑
        }
        
        Address address = new Address();
        address.setBuyerId(user.getId()); // 使用users表的id而不是buyers表的id
        address.setReceiverName(receiverName);
        address.setPhone(addressPhone);
        address.setProvince(province);
        address.setCity(city);
        address.setDistrict(district);
        address.setDetailAddress(detailAddress);
        address.setIsDefault(isDefault);
        
        boolean success = addressDAO.addAddress(address);
        
        if (success) {
            request.setAttribute("successMessage", "地址添加成功！");
        } else {
            request.setAttribute("errorMessage", "地址添加失败！");
        }
        
        // 获取更新后的买家信息和地址列表
        buyer = buyerDAO.findById(user.getId());
        List<Address> addresses = addressDAO.findAddressesByBuyerId(user.getId());
        
        request.setAttribute("buyer", buyer);
        request.setAttribute("addresses", addresses);
        request.setAttribute("activeTab", "address"); // 设置活动标签页为地址标签
        request.getRequestDispatcher("/buyer/profile.jsp").forward(request, response);
    }
    
    private void updateAddress(HttpServletRequest request, HttpServletResponse response, User user) 
            throws ServletException, IOException {
        // 获取买家信息
        buyerDAO.ensureBuyerExists(user.getId());
        Buyer buyer = buyerDAO.findById(user.getId());
        
        // 获取地址表单数据
        String addressIdStr = request.getParameter("addressId");
        String receiverName = request.getParameter("receiverName");
        String addressPhone = request.getParameter("addressPhone");
        String province = request.getParameter("province");
        String city = request.getParameter("city");
        String district = request.getParameter("district");
        String detailAddress = request.getParameter("detailAddress");
        String isDefaultStr = request.getParameter("isDefault");
        
        try {
            int addressId = Integer.parseInt(addressIdStr);
            int isDefault = 0;
            if ("1".equals(isDefaultStr)) {
                isDefault = 1;
            }
            
            // 如果设置为默认地址，需要先取消其他默认地址
            if (isDefault == 1) {
                // 这里可以添加取消其他默认地址的逻辑
            }
            
            Address address = new Address();
            address.setId(addressId);
            address.setBuyerId(user.getId()); // 使用users表的id而不是buyers表的id
            address.setReceiverName(receiverName);
            address.setPhone(addressPhone);
            address.setProvince(province);
            address.setCity(city);
            address.setDistrict(district);
            address.setDetailAddress(detailAddress);
            address.setIsDefault(isDefault);
            
            boolean success = addressDAO.updateAddress(address);
            
            if (success) {
                request.setAttribute("successMessage", "地址更新成功！");
            } else {
                request.setAttribute("errorMessage", "地址更新失败！");
            }
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "地址ID无效！");
        }
        
        // 获取更新后的买家信息和地址列表
        buyer = buyerDAO.findById(user.getId());
        List<Address> addresses = addressDAO.findAddressesByBuyerId(user.getId());
        
        request.setAttribute("buyer", buyer);
        request.setAttribute("addresses", addresses);
        request.setAttribute("activeTab", "address"); // 设置活动标签页为地址标签
        request.getRequestDispatcher("/buyer/profile.jsp").forward(request, response);
    }
    
    private void deleteAddress(HttpServletRequest request, HttpServletResponse response, User user) 
            throws ServletException, IOException {
        // 获取买家信息
        buyerDAO.ensureBuyerExists(user.getId());
        Buyer buyer = buyerDAO.findById(user.getId());
        
        String addressIdStr = request.getParameter("addressId");
        
        try {
            int addressId = Integer.parseInt(addressIdStr);
            boolean success = addressDAO.deleteAddress(addressId);
            
            if (success) {
                request.setAttribute("successMessage", "地址删除成功！");
            } else {
                request.setAttribute("errorMessage", "地址删除失败！");
            }
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "地址ID无效！");
        }
        
        // 获取更新后的买家信息和地址列表
        buyer = buyerDAO.findById(user.getId());
        List<Address> addresses = addressDAO.findAddressesByBuyerId(user.getId());
        
        request.setAttribute("buyer", buyer);
        request.setAttribute("addresses", addresses);
        request.setAttribute("activeTab", "address"); // 设置活动标签页为地址标签
        request.getRequestDispatcher("/buyer/profile.jsp").forward(request, response);
    }
}