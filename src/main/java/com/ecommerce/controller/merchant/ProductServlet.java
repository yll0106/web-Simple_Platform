package com.ecommerce.controller.merchant;

import com.ecommerce.dao.CategoryDAO;
import com.ecommerce.dao.MerchantDAO;
import com.ecommerce.dao.ProductDAO;
import com.ecommerce.model.Category;
import com.ecommerce.model.Merchant;
import com.ecommerce.model.Product;
import com.ecommerce.model.User;
import com.ecommerce.util.Pagination;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.List;
import java.util.UUID;

@WebServlet(value = {"/merchant/products", "/merchant/products/*"})
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 2,  // 2MB
    maxFileSize = 1024 * 1024 * 10,       // 10MB
    maxRequestSize = 1024 * 1024 * 50     // 50MB
)
public class ProductServlet extends HttpServlet {
    
    private MerchantDAO merchantDAO = new MerchantDAO();
    private ProductDAO productDAO = new ProductDAO();
    private CategoryDAO categoryDAO = new CategoryDAO();
    
    // 获取单个商品信息的方法（用于编辑）
    private void getProductById(HttpServletRequest request, HttpServletResponse response, String productIdStr)
            throws IOException {
        try {
            int productId = Integer.parseInt(productIdStr);
            
            HttpSession session = request.getSession();
            User user = (User) session.getAttribute("user");
            
            if (user == null) {
                response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                return;
            }
            
            // 检查商品是否属于当前商家
            Merchant merchant = merchantDAO.findByUserId(user.getId());
            Product product = productDAO.findProductByIdAndMerchantId(productId, merchant.getId());
            
            if (product == null) {
                response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                return;
            }
            
            // 返回JSON格式的商品信息
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            
            // 手动构建JSON响应
            StringBuilder json = new StringBuilder();
            json.append("{");
            json.append("\"id\":").append(product.getId()).append(",");
            json.append("\"name\":\"").append(escapeJsonString(product.getName())).append("\",");
            json.append("\"description\":\"").append(escapeJsonString(product.getDescription())).append("\",");
            json.append("\"price\":").append(product.getPrice()).append(",");
            json.append("\"stock\":").append(product.getStock()).append(",");
            json.append("\"categoryId\":").append(product.getCategoryId()).append(",");
            json.append("\"status\":").append(product.getStatus());
            json.append("}");
            
            response.getWriter().write(json.toString());
        } catch (NumberFormatException e) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
        }
    }
    
    // 简单的JSON字符串转义方法
    private String escapeJsonString(String str) {
        if (str == null) return "";
        return str.replace("\\", "\\\\")
                 .replace("\"", "\\\"")
                 .replace("\n", "\\n")
                 .replace("\r", "\\r")
                 .replace("\t", "\\t");
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String pathInfo = request.getPathInfo();
        
        // 如果路径包含商品ID，则返回单个商品的信息（用于编辑）
        if (pathInfo != null && pathInfo.matches("^/\\d+$")) {
            getProductById(request, response, pathInfo.substring(1));
            return;
        }
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        // 确保商家记录存在
        merchantDAO.ensureMerchantExists(user.getId());
        Merchant merchant = merchantDAO.findByUserId(user.getId());
        
        // 检查商家是否已通过审核
        if (merchant.getStatus() != 1) {
            request.setAttribute("errorMessage", "您的商家资质正在审核中，审核通过后才能管理商品。");
            request.setAttribute("merchant", merchant);
            request.getRequestDispatcher("/merchant/products.jsp").forward(request, response);
            return;
        }
        
        // 获取所有分类
        List<Category> categories = categoryDAO.findAllCategories();
        request.setAttribute("categories", categories);
        
        // 分页参数
        int currentPage = 1;
        int pageSize = 10; // 每页10条记录
        
        try {
            String pageParam = request.getParameter("page");
            if (pageParam != null && !pageParam.isEmpty()) {
                currentPage = Integer.parseInt(pageParam);
            }
        } catch (NumberFormatException e) {
            currentPage = 1;
        }
        
        // 获取搜索关键字
        String keyword = request.getParameter("keyword");
        List<Product> products;
        int totalProducts;
        
        if (keyword != null && !keyword.trim().isEmpty()) {
            // 根据关键字搜索商品（注意：这里简化处理，实际应用中也需要分页）
            products = productDAO.searchProductsByMerchantIdAndKeyword(merchant.getId(), keyword.trim());
            totalProducts = products.size();
            request.setAttribute("keyword", keyword.trim());
        } else {
            // 获取该商家的所有商品（分页）
            products = productDAO.findProductsByMerchantId(merchant.getId(), currentPage, pageSize);
            totalProducts = productDAO.getProductCountByMerchantId(merchant.getId());
        }
        
        // 创建分页对象
        Pagination pagination = new Pagination(currentPage, pageSize, totalProducts);
        
        request.setAttribute("merchant", merchant);
        request.setAttribute("products", products);
        request.setAttribute("pagination", pagination);
        request.getRequestDispatcher("/merchant/products.jsp").forward(request, response);
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        User user = (User) session.getAttribute("user");
        
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        
        // 检查商家是否已通过审核
        Merchant merchant = merchantDAO.findByUserId(user.getId());
        if (merchant == null || merchant.getStatus() != 1) {
            String message = URLEncoder.encode("您的商家资质正在审核中，审核通过后才能管理商品。", StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/merchant/products?error=" + message);
            return;
        }
        
        String action = request.getParameter("action");
        
        if ("add".equals(action)) {
            addProduct(request, response, user);
        } else if ("update".equals(action)) {
            updateProduct(request, response, user);
        } else if ("delete".equals(action)) {
            deleteProduct(request, response, user);
        } else if ("toggleStatus".equals(action)) {
            toggleProductStatus(request, response, user);
        } else {
            response.sendRedirect(request.getContextPath() + "/merchant/products");
        }
    }
    
    private void addProduct(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException, ServletException {
        try {
            // 获取商家信息
            Merchant merchant = merchantDAO.findByUserId(user.getId());
            
            String name = request.getParameter("name");
            String description = request.getParameter("description");
            double price = Double.parseDouble(request.getParameter("price"));
            int stock = Integer.parseInt(request.getParameter("stock"));
            int categoryId = Integer.parseInt(request.getParameter("categoryId"));
            
            Product product = new Product();
            product.setMerchantId(merchant.getId());
            product.setName(name);
            product.setDescription(description);
            product.setPrice(price);
            product.setStock(stock);
            product.setCategoryId(categoryId);
            product.setStatus(1); // 默认上架状态
            
            // 处理图片上传
            Part filePart = request.getPart("image");
            String imageUrl = handleImageUpload(filePart, name);
            product.setImageUrl(imageUrl);
            
            boolean success = productDAO.create(product);
            
            if (success) {
                String message = URLEncoder.encode("商品添加成功", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/merchant/products?success=" + message);
            } else {
                String message = URLEncoder.encode("商品添加失败", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/merchant/products?error=" + message);
            }
        } catch (Exception e) {
            e.printStackTrace();
            String message = URLEncoder.encode("商品添加失败: " + e.getMessage(), StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/merchant/products?error=" + message);
        }
    }
    
    private void updateProduct(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException, ServletException {
        try {
            int productId = Integer.parseInt(request.getParameter("id"));
            
            // 检查商品是否属于当前商家
            Merchant merchant = merchantDAO.findByUserId(user.getId());
            Product product = productDAO.findProductByIdAndMerchantId(productId, merchant.getId());
            
            if (product == null) {
                String message = URLEncoder.encode("无权操作该商品", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/merchant/products?error=" + message);
                return;
            }
            
            String name = request.getParameter("name");
            String description = request.getParameter("description");
            double price = Double.parseDouble(request.getParameter("price"));
            int stock = Integer.parseInt(request.getParameter("stock"));
            int categoryId = Integer.parseInt(request.getParameter("categoryId"));
            int status = Integer.parseInt(request.getParameter("status"));
            
            // 获取当前页码参数
            String pageParam = request.getParameter("page");
            String pageQuery = "";
            if (pageParam != null && !pageParam.isEmpty()) {
                pageQuery = "&page=" + pageParam;
            }
            
            product.setName(name);
            product.setDescription(description);
            product.setPrice(price);
            product.setStock(stock);
            product.setCategoryId(categoryId);
            product.setStatus(status);
            
            // 处理图片上传（如果有上传新图片）
            Part filePart = request.getPart("image");
            if (filePart != null && filePart.getSize() > 0) {
                String imageUrl = handleImageUpload(filePart, name);
                product.setImageUrl(imageUrl);
            }
            
            boolean success = productDAO.update(product);
            
            if (success) {
                String message = URLEncoder.encode("商品更新成功", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/merchant/products?success=" + message + pageQuery);
            } else {
                String message = URLEncoder.encode("商品更新失败", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/merchant/products?error=" + message + pageQuery);
            }
        } catch (Exception e) {
            e.printStackTrace();
            String message = URLEncoder.encode("商品更新失败: " + e.getMessage(), StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/merchant/products?error=" + message);
        }
    }
    
    private void deleteProduct(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        try {
            int productId = Integer.parseInt(request.getParameter("id"));
            
            // 检查商品是否属于当前商家
            Merchant merchant = merchantDAO.findByUserId(user.getId());
            Product product = productDAO.findProductByIdAndMerchantId(productId, merchant.getId());
            
            if (product == null) {
                String message = URLEncoder.encode("无权操作该商品", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/merchant/products?error=" + message);
                return;
            }
            
            boolean success = productDAO.delete(productId);
            
            if (success) {
                String message = URLEncoder.encode("商品删除成功", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/merchant/products?success=" + message);
            } else {
                String message = URLEncoder.encode("商品删除失败", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/merchant/products?error=" + message);
            }
        } catch (Exception e) {
            e.printStackTrace();
            String message = URLEncoder.encode("商品删除失败: " + e.getMessage(), StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/merchant/products?error=" + message);
        }
    }
    
    // 处理图片上传
    private String handleImageUpload(Part filePart, String productName) throws IOException {
        if (filePart != null && filePart.getSize() > 0) {
            // 获取文件名
            String fileName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
            // 生成唯一文件名，避免重复
            String uniqueFileName = UUID.randomUUID().toString() + "_" + 
                                  productName.toLowerCase().replaceAll("[^a-zA-Z0-9\\\\u4e00-\\\\u9fa5]", "") + 
                                  getFileExtension(fileName);
            
            // 确定保存路径
            String uploadPath = getServletContext().getRealPath("/images/");
            File uploadDir = new File(uploadPath);
            if (!uploadDir.exists()) {
                uploadDir.mkdirs();
            }
            
            // 保存文件
            try (InputStream inputStream = filePart.getInputStream()) {
                Files.copy(inputStream, Paths.get(uploadPath, uniqueFileName), 
                          StandardCopyOption.REPLACE_EXISTING);
            }
            
            // 返回图片URL
            return "/images/" + uniqueFileName;
        }
        return null;
    }
    
    // 获取文件扩展名
    private String getFileExtension(String fileName) {
        if (fileName == null || fileName.lastIndexOf('.') == -1) {
            return "";
        }
        return fileName.substring(fileName.lastIndexOf('.'));
    }
    
    // 新增：切换商品状态（上下架操作）
    private void toggleProductStatus(HttpServletRequest request, HttpServletResponse response, User user) 
            throws IOException {
        try {
            int productId = Integer.parseInt(request.getParameter("id"));
            int newStatus = Integer.parseInt(request.getParameter("status"));
            
            // 检查商品是否属于当前商家
            Merchant merchant = merchantDAO.findByUserId(user.getId());
            Product product = productDAO.findProductByIdAndMerchantId(productId, merchant.getId());
            
            if (product == null) {
                String message = URLEncoder.encode("无权操作该商品", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/merchant/products?error=" + message);
                return;
            }
            
            // 更新商品状态
            boolean success = productDAO.updateStatus(productId, newStatus);
            
            String statusText = (newStatus == 1) ? "上架" : "下架";
            
            if (success) {
                String message = URLEncoder.encode("商品已" + statusText, StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/merchant/products?success=" + message);
            } else {
                String message = URLEncoder.encode("商品" + statusText + "失败", StandardCharsets.UTF_8.toString());
                response.sendRedirect(request.getContextPath() + "/merchant/products?error=" + message);
            }
        } catch (Exception e) {
            e.printStackTrace();
            String message = URLEncoder.encode("操作失败: " + e.getMessage(), StandardCharsets.UTF_8.toString());
            response.sendRedirect(request.getContextPath() + "/merchant/products?error=" + message);
        }
    }
}