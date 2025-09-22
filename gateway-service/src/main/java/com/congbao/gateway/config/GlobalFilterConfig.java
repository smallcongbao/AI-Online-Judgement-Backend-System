package com.congbao.gateway.config;

import org.springframework.cloud.gateway.filter.GlobalFilter;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.annotation.Order;
import reactor.core.publisher.Mono;

/**
 * 全局过滤器配置
 */
@Configuration
public class GlobalFilterConfig {

    /**
     * 全局请求日志过滤器
     */
    @Bean
    @Order(-1)
    public GlobalFilter globalLoggingFilter() {
        return (exchange, chain) -> {
            String path = exchange.getRequest().getPath().value();
            String method = exchange.getRequest().getMethod().name();
            String remoteAddress = exchange.getRequest().getRemoteAddress() != null ?
                exchange.getRequest().getRemoteAddress().getAddress().getHostAddress() : "unknown";
            
            long startTime = System.currentTimeMillis();
            
            return chain.filter(exchange).then(Mono.fromRunnable(() -> {
                long duration = System.currentTimeMillis() - startTime;
                int statusCode = exchange.getResponse().getStatusCode() != null ?
                    exchange.getResponse().getStatusCode().value() : 0;
                
                System.out.printf("Gateway Request: %s %s from %s - Status: %d - Duration: %dms%n",
                    method, path, remoteAddress, statusCode, duration);
            }));
        };
    }

    /**
     * 全局请求头处理过滤器
     */
    @Bean
    @Order(0)
    public GlobalFilter globalHeaderFilter() {
        return (exchange, chain) -> {
            // 添加请求追踪ID
            String traceId = java.util.UUID.randomUUID().toString().replace("-", "");
            exchange.getRequest().mutate().header("X-Trace-Id", traceId).build();
            
            // 添加响应头
            exchange.getResponse().getHeaders().add("X-Trace-Id", traceId);
            exchange.getResponse().getHeaders().add("X-Gateway", "online-judge-gateway");
            
            return chain.filter(exchange);
        };
    }
}