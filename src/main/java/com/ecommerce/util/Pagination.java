package com.ecommerce.util;

public class Pagination {
    private int currentPage;      // 当前页码
    private int pageSize;         // 每页记录数
    private int totalRecords;     // 总记录数
    private int totalPages;       // 总页数
    
    public Pagination(int currentPage, int pageSize, int totalRecords) {
        this.currentPage = currentPage <= 0 ? 1 : currentPage;
        this.pageSize = pageSize <= 0 ? 10 : pageSize;
        this.totalRecords = totalRecords < 0 ? 0 : totalRecords;
        this.totalPages = (totalRecords + pageSize - 1) / pageSize;
        
        // 确保当前页不超过总页数
        if (this.currentPage > this.totalPages && this.totalPages > 0) {
            this.currentPage = this.totalPages;
        }
        
        // 至少有1页
        if (this.totalPages == 0) {
            this.totalPages = 1;
        }
    }
    
    // 获取起始记录索引（用于数据库查询）
    public int getStartIndex() {
        return (currentPage - 1) * pageSize;
    }
    
    // 是否有上一页
    public boolean hasPrevious() {
        return currentPage > 1;
    }
    
    // 是否有下一页
    public boolean hasNext() {
        return currentPage < totalPages;
    }
    
    // 获取上一页页码
    public int getPreviousPage() {
        return hasPrevious() ? currentPage - 1 : 1;
    }
    
    // 获取下一页页码
    public int getNextPage() {
        return hasNext() ? currentPage + 1 : totalPages;
    }
    
    // 获取页面范围（用于显示页码链接）
    public int[] getPageRange() {
        int start = Math.max(1, currentPage - 2);
        int end = Math.min(totalPages, start + 4);
        start = Math.max(1, end - 4);
        
        // 特殊情况处理：如果没有页面，返回当前页
        if (totalPages <= 0) {
            int[] range = {1};
            return range;
        }
        
        int[] range = new int[end - start + 1];
        for (int i = 0; i < range.length; i++) {
            range[i] = start + i;
        }
        return range;
    }
    
    // Getters
    public int getCurrentPage() {
        return currentPage;
    }
    
    public int getPageSize() {
        return pageSize;
    }
    
    public int getTotalRecords() {
        return totalRecords;
    }
    
    public int getTotalPages() {
        return totalPages;
    }
}