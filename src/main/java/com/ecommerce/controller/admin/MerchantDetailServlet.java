package com.ecommerce.controller.admin;

import com.ecommerce.dao.MerchantDAO;
import com.ecommerce.dao.OrderDAO;
import com.ecommerce.dao.ProductDAO;
import com.ecommerce.model.Merchant;
import com.ecommerce.model.Product;
import com.ecommerce.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/admin/merchant-detail")
public class MerchantDetailServlet extends HttpServlet {
    
    private MerchantDAO merchantDAO = new MerchantDAO();
    private OrderDAO orderDAO = new OrderDAO();
    private ProductDAO productDAO = new ProductDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("user");
        
        // 检查是否为管理员
        if (currentUser == null || !"admin".equals(currentUser.getRole())) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        try {
            int merchantId = Integer.parseInt(request.getParameter("id"));
            
            // 获取商家信息
            Merchant merchant = merchantDAO.findById(merchantId);
            
            if (merchant == null) {
                request.setAttribute("errorMessage", "商家不存在。");
                request.getRequestDispatcher("/admin/merchants.jsp").forward(request, response);
                return;
            }
            
            // 获取商家年度和月度销售额
            double annualRevenue = orderDAO.getAnnualRevenue(merchant.getId());
            double monthlyRevenue = orderDAO.getMonthlyRevenue(merchant.getId());
            
            // 获取商家的所有商品及其库存
            List<Product> products = productDAO.findProductsByMerchantId(merchant.getId(), 1, Integer.MAX_VALUE);
            
            request.setAttribute("merchant", merchant);
            request.setAttribute("annualRevenue", annualRevenue);
            request.setAttribute("monthlyRevenue", monthlyRevenue);
            request.setAttribute("products", products);
            request.getRequestDispatcher("/admin/merchant-detail.jsp").forward(request, response);
        } catch (NumberFormatException e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "商家不存在。");
            request.getRequestDispatcher("/admin/merchants.jsp").forward(request, response);
        }
    }
}