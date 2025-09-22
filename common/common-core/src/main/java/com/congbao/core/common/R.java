package com.congbao.core.common;

import com.fasterxml.jackson.annotation.JsonInclude;
import lombok.Data;

import java.io.Serial;
import java.io.Serializable;

/**
 * 统一API响应结果
 */
@Data
@JsonInclude(JsonInclude.Include.NON_NULL)
public class R<T> implements Serializable {
    
    @Serial
    private static final long serialVersionUID = 1L;
    
    /** 状态码 */
    private int code;
    
    /** 返回消息 */
    private String message;
    
    /** 返回数据 */
    private T data;
    
    /** 时间戳 */
    private Long timestamp;
    
    public R() {
        this.timestamp = System.currentTimeMillis();
    }
    
    public R(int code, String message) {
        this.timestamp = System.currentTimeMillis();
        this.code = code;
        this.message = message;
    }
    
    public R(int code, String message, T data) {
        this.timestamp = System.currentTimeMillis();
        this.code = code;
        this.message = message;
        this.data = data;
    }
    
    /**
     * 成功返回结果
     */
    public static <T> R<T> ok() {
        return new R<>(200, "操作成功");
    }
    
    /**
     * 成功返回结果
     */
    public static <T> R<T> ok(T data) {
        return new R<>(200, "操作成功", data);
    }
    
    /**
     * 成功返回结果
     */
    public static <T> R<T> ok(String message, T data) {
        return new R<>(200, message, data);
    }
    
    /**
     * 失败返回结果
     */
    public static <T> R<T> failed() {
        return new R<>(500, "操作失败");
    }
    
    /**
     * 失败返回结果
     */
    public static <T> R<T> failed(String message) {
        return new R<>(500, message);
    }
    
    /**
     * 失败返回结果
     */
    public static <T> R<T> failed(int code, String message) {
        return new R<>(code, message);
    }
    
    /**
     * 参数验证失败返回结果
     */
    public static <T> R<T> validateFailed() {
        return new R<>(400, "参数验证失败");
    }
    
    /**
     * 参数验证失败返回结果
     */
    public static <T> R<T> validateFailed(String message) {
        return new R<>(400, message);
    }
    
    /**
     * 未认证返回结果
     */
    public static <T> R<T> unauthorized(String message) {
        return new R<>(401, message);
    }
    
    /**
     * 未授权返回结果
     */
    public static <T> R<T> forbidden(String message) {
        return new R<>(403, message);
    }
}