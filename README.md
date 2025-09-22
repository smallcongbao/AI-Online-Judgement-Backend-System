# 在线判题系统 - 后端项目

## 项目概述

基于Spring Boot微服务架构的在线判题系统后端项目，提供高性能的代码评测和用户管理服务。

## 技术栈

- **框架**: Spring Boot 3.x
- **数据库**: MySQL 8.0+
- **缓存**: Redis 6.0+
- **微服务**: Spring Cloud 2023.x + Spring Cloud Alibaba
- **服务注册发现**: Nacos
- **数据库访问**: MyBatis Plus
- **判题引擎**: go-judge
- **AI服务**: Spring AI
- **消息队列**: RabbitMQ
- **容器化**: Docker + Kubernetes

## 目录结构

现在项目已经完整搭建，具体结构如下：

```
backend-project/
├── common/                           # 公共模块
│   ├── common-core/                   # 核心工具类
│   │   ├── src/main/java/com/congbao/core/
│   │   │   ├── common/                 # 通用类（响应结果、分页等）
│   │   │   ├── domain/                 # 基础实体类
│   │   │   ├── exception/              # 异常处理
│   │   │   └── utils/                  # 工具类
│   │   └── pom.xml
│   ├── common-security/               # 安全认证
│   ├── common-database/               # 数据库配置
│   ├── common-redis/                  # Redis配置
│   └── pom.xml
├── gateway-service/                  # 网关服务 (8000)
│   ├── src/main/java/com/congbao/gateway/
│   │   └── config/                 # 网关配置（限流、路由等）
│   ├── src/main/resources/
│   │   └── application.yml         # 网关路由配置
│   └── pom.xml
├── user-service/                     # 用户服务 (8010-8019)
│   ├── src/main/java/com/congbao/user/
│   │   └── Controller/
│   │       └── UserController.java  # 用户API控制器
│   └── src/main/resources/application.yml
├── problem-service/                  # 题目服务 (8020-8029)
├── judge-service/                    # 判题服务 (8030-8039)
├── submission-service/               # 提交服务 (8040-8049)
├── contest-service/                  # 竞赛服务 (8050-8059)
├── discussion-service/               # 讨论服务 (8060-8069)
├── ai-service/                       # AI服务 (8070-8079)
├── test-service/                     # 测试服务 (8080-8089)
├── notification-service/             # 通知服务 (8090-8099)
├── config/                           # 配置文件
│   ├── nginx.conf                    # Nginx配置
│   ├── redis.conf                    # Redis配置
│   └── prometheus.yml                # Prometheus配置
├── sql/                              # 数据库脚本
│   ├── 01_init_tables.sql            # 数据表初始化
│   ├── 02_extend_tables.sql          # 扩展表结构
│   ├── 03_init_data.sql              # 初始数据
│   └── 04_nacos_config.sql           # Nacos配置数据库
├── docs/                             # 项目文档
│   ├── 部署指南.md                  # 部署文档
│   ├── API接口文档.md               # API文档
│   └── 开发规范.md                  # 开发规范
├── docker-compose.yml                # Docker编排文件
├── start.sh                          # Linux/Mac启动脚本
├── start.bat                         # Windows启动脚本
├── pom.xml                           # 根pom文件
└── README.md                         # 项目说明
```

## 核心功能模块

### 1. 网关服务 (gateway-service)

- 统一API入口
- 路由转发和负载均衡
- 认证鉴权
- 限流熔断
- 多端适配处理

### 2. 用户服务 (user-service)

- 用户注册登录
- JWT Token管理
- 多设备登录控制
- 用户信息管理
- 权限控制

### 3. 判题服务 (judge-service)

- go-judge引擎集成
- 分布式判题调度
- 代码安全执行
- 结果实时推送
- 性能监控

### 4. AI服务 (ai-service)

- Spring AI集成
- 对话上下文管理
- 代码分析和建议
- 智能推荐算法
- 学习路径生成

### 5. 测试服务 (test-service)

- 自动测试用例生成
- 边界值测试
- 压力测试数据
- 测试结果分析

### 6. 通知服务 (notification-service)

- WebSocket连接管理
- 实时消息推送
- 邮件通知
- 消息持久化

## 数据库设计

### 核心数据表

- `tb_user` - 用户表
- `tb_user_stats` - 用户统计表
- `tb_problem` - 题目表
- `tb_test_case` - 测试用例表
- `tb_submission` - 提交记录表
- `tb_contest` - 竞赛表
- `tb_discussion` - 讨论表
- `tb_notification` - 通知表
- `tb_user_device` - 设备管理表
- `tb_user_draft` - 用户草稿表

### 多端支持特性

- 设备注册和管理
- 跨设备数据同步
- 代码草稿云端保存
- 用户偏好同步

## 环境要求

- JDK 17+
- Maven 3.8+
- MySQL 8.0+
- Redis 6.0+
- Nacos 2.2+
- Docker 20.10+
- go-judge环境

## 快速启动

### 方式一：使用启动脚本（推荐）

**Linux/Mac系统:**
```bash
# 给脚本执行权限
chmod +x start.sh

# 启动所有服务
./start.sh start

# 查看服务状态
./start.sh status

# 查看特定服务日志
./start.sh logs user-service

# 停止所有服务
./start.sh stop
```

**Windows系统:**
```cmd
# 启动所有服务
start.bat start

# 查看服务状态
start.bat status

# 查看特定服务日志
start.bat logs user-service

# 停止所有服务
start.bat stop
```

### 方式二：手动启动

### 1. 环境准备

```bash
# 启动基础服务
docker-compose up -d mysql redis nacos

# 启动go-judge服务
docker run -d --name go-judge -p 5051:5051 criyle/go-judge
```

### 2. 配置文件

```yaml
# application.yml
spring:
  cloud:
    nacos:
      discovery:
        server-addr: localhost:8848
      config:
        server-addr: localhost:8848
```

### 3. 启动服务

```bash
# 按顺序启动服务
cd gateway-service && mvn spring-boot:run
cd user-service && mvn spring-boot:run
cd problem-service && mvn spring-boot:run
# ... 其他服务
```

## API文档

- Swagger UI: http://localhost:8000/swagger-ui.html
- API文档: http://localhost:8000/v3/api-docs

## 监控和运维

- Spring Boot Admin: http://localhost:8000/admin
- Nacos控制台: http://localhost:8848/nacos
- 服务健康检查: http://localhost:8000/actuator/health

## 开发规范

- 遵循阿里巴巴Java开发手册
- 使用Checkstyle进行代码检查
- 统一异常处理和日志记录
- API返回格式统一
- 数据库命名规范

## 安全措施

- JWT Token认证
- Spring Security集成
- SQL注入防护
- XSS攻击防护
- 接口频率限制
- 敏感数据加密

## 性能优化

- Redis分布式缓存
- 数据库读写分离
- 异步判题队列
- 连接池优化
- CDN静态资源加速