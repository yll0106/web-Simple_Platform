package com.ecommerce.controller.admin;

import com.ecommerce.dao.CategoryDAO;
import com.ecommerce.model.Category;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;

@WebServlet("/admin/category")
public class AdminCategoryServlet extends HttpServlet {
    
    private CategoryDAO categoryDAO = new CategoryDAO();
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String action = request.getParameter("action");
        
        if ("edit".equals(action)) {
            showEditForm(request, response);
        } else if ("delete".equals(action)) {
            deleteCategory(request, response);
        } else {
            listCategories(request, response);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        
        if ("create".equals(action)) {
            createCategory(request, response);
        } else if ("update".equals(action)) {
            updateCategory(request, response);
} else {
            response.sendRedirect(request.getContextPath() + "/admin/category");
        }
    }
    
    private void listCategories(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        request.setAttribute("categories", categoryDAO.findAllCategories());
        request.getRequestDispatcher("/admin/categories.jsp").forward(request, response);
    }
    
    private void showEditForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        String idParam = request.getParameter("id");
        
        if (idParam != null && !idParam.isEmpty()) {
            // 编辑现有分类
            try {
                int id = Integer.parseInt(idParam);
                Category category = categoryDAO.findCategoryById(id);
                
                if (category != null) {
                    request.setAttribute("category", category);
                    request.getRequestDispatcher("/admin/category-form.jsp").forward(request, response);
                } else {
                    response.sendRedirect(request.getContextPath() + "/admin/category");
                }
            } catch (NumberFormatException e) {
                response.sendRedirect(request.getContextPath() + "/admin/category");
            }
        } else {
            // 添加新分类
            request.getRequestDispatcher("/admin/category-form.jsp").forward(request, response);
        }
    }
    
    private void createCategory(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        String name = request.getParameter("name");
        String description = request.getParameter("description");
        
        Map<String, String> errors = validateCategory(name, description, 0);
        
        if (errors.isEmpty()) {
            Category category = new Category();
            category.setName(name);
            category.setDescription(description);
            
            if (categoryDAO.addCategory(category)) {
                response.sendRedirect(request.getContextPath() + "/admin/category?success=created");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/category?error=creation_failed");
            }
        } else {
// 重定向回表单页面并携带错误信息
            StringBuilder errorParams = new StringBuilder();
            for (Map.Entry<String, String> entry : errors.entrySet()) {
                errorParams.append("&").append(entry.getKey()).append("=")
                    .append(URLEncoder.encode(entry.getValue(), StandardCharsets.UTF_8.toString()));
            }
            response.sendRedirect(request.getContextPath() + "/admin/category?action=edit&" + errorParams.substring(1));
        }
    }
    
    private void updateCategory(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            String name = request.getParameter("name");
            String description = request.getParameter("description");
            
            Map<String, String> errors = validateCategory(name, description, id);
            
            if (errors.isEmpty()) {
                Category category = new Category();
                category.setId(id);
                category.setName(name);
                category.setDescription(description);
                
                if (categoryDAO.updateCategory(category)) {
                    response.sendRedirect(request.getContextPath() + "/admin/category?success=updated");
                } else {
                    response.sendRedirect(request.getContextPath() + "/admin/category?error=update_failed&id=" + id);
                }
            } else {
    // 重定向回编辑页面并携带错误信息
                StringBuilder errorParams = new StringBuilder();
                for (Map.Entry<String, String> entry : errors.entrySet()) {
                    errorParams.append("&").append(entry.getKey()).append("=")
                        .append(URLEncoder.encode(entry.getValue(), StandardCharsets.UTF_8.toString()));
                }
                response.sendRedirect(request.getContextPath() + "/admin/category?action=edit&id=" + id + "&" + errorParams.substring(1));
            }
} catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/category?error=invalid_id");
        }
    }
    
    private void deleteCategory(HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            
            if (categoryDAO.deleteCategory(id)) {
                response.sendRedirect(request.getContextPath() + "/admin/category?success=deleted");
            } else {
                response.sendRedirect(request.getContextPath() + "/admin/category?error=deletion_failed");
            }
} catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/admin/category?error=invalid_id");
        }
    }
    
    private Map<String, String> validateCategory(String name, String description, int categoryId) {
        Map<String, String> errors = new HashMap<>();
        
        if (name == null || name.trim().isEmpty()) {
            errors.put("nameError", "分类名称不能为空");
        } else if (name.length() > 50) {
            errors.put("nameError", "分类名称长度不能超过50个字符");
        } else {
            // 检查分类名称是否已存在
            boolean exists;
            if (categoryId > 0) {
                // 更新时排除当前分类
                exists = categoryDAO.isCategoryNameExistsExceptCurrent(categoryId, name.trim());
            } else {
                // 新建时检查所有分类
                exists = categoryDAO.isCategoryNameExists(name.trim());
            }
            
            if (exists) {
                errors.put("nameError", "该分类名称已存在");
            }
        }
        
        if (description != null && description.length() > 200) {
            errors.put("descriptionError", "描述长度不能超过200个字符");
        }
        
        return errors;
    }
}