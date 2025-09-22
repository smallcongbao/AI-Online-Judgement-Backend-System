package com.congbao.core.common;

import lombok.Data;

import java.util.List;

/**
 * 分页结果封装类
 */
@Data
public class PageResult<T> {
    
    /** 当前页码 */
    private Long current;
    
    /** 每页显示条数 */
    private Long size;
    
    /** 总条数 */
    private Long total;
    
    /** 总页数 */
    private Long pages;
    
    /** 结果数据 */
    private List<T> records;
    
    public PageResult() {}
    
    public PageResult(Long current, Long size, Long total, List<T> records) {
        this.current = current;
        this.size = size;
        this.total = total;
        this.records = records;
        this.pages = (total + size - 1) / size;
    }
    
    public static <T> PageResult<T> of(Long current, Long size, Long total, List<T> records) {
        return new PageResult<>(current, size, total, records);
    }
}