# 在线判题系统 API 接口文档

## 概述

本文档描述在线判题系统的RESTful API接口规范，包括用户管理、题目管理、判题服务、竞赛管理等核心功能。

## 基础信息

- **Base URL**: `http://localhost:8000/api`
- **API版本**: v1.0
- **认证方式**: JWT Token
- **数据格式**: JSON

## 通用响应格式

### 成功响应

```json
{
  "code": 200,
  "message": "操作成功",
  "data": {},
  "timestamp": 1703123456789
}
```

### 错误响应

```json
{
  "code": 400,
  "message": "参数验证失败",
  "timestamp": 1703123456789
}
```

### 状态码说明

| 状态码 | 说明 |
|--------|------|
| 200 | 操作成功 |
| 400 | 参数错误 |
| 401 | 未认证 |
| 403 | 无权限 |
| 404 | 资源不存在 |
| 500 | 服务器错误 |

## 用户服务 (User Service)

### 用户注册

**POST** `/user/register`

**请求参数**:
```json
{
  "username": "string",     // 用户名，3-50字符
  "email": "string",        // 邮箱地址
  "password": "string",     // 密码，6-50字符
  "nickname": "string"      // 昵称，可选
}
```

**响应示例**:
```json
{
  "code": 200,
  "message": "注册成功",
  "data": {
    "id": 12345,
    "username": "testuser",
    "email": "test@example.com",
    "nickname": "测试用户"
  }
}
```

### 用户登录

**POST** `/user/login`

**请求参数**:
```json
{
  "username": "string",     // 用户名或邮箱
  "password": "string"      // 密码
}
```

**响应示例**:
```json
{
  "code": 200,
  "message": "登录成功",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": 12345,
      "username": "testuser",
      "email": "test@example.com",
      "role": 1
    }
  }
}
```

### 获取用户信息

**GET** `/user/profile`

**请求头**:
```
Authorization: Bearer <token>
```

**响应示例**:
```json
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "id": 12345,
    "username": "testuser",
    "email": "test@example.com",
    "nickname": "测试用户",
    "avatar": "http://example.com/avatar.jpg",
    "school": "某某大学",
    "major": "计算机科学",
    "createTime": "2024-01-01T10:00:00"
  }
}
```

### 更新用户信息

**PUT** `/user/profile`

**请求头**:
```
Authorization: Bearer <token>
```

**请求参数**:
```json
{
  "nickname": "string",
  "avatar": "string",
  "school": "string",
  "major": "string",
  "signature": "string"
}
```

## 题目服务 (Problem Service)

### 获取题目列表

**GET** `/problem/list`

**查询参数**:
- `page` (int): 页码，默认1
- `size` (int): 每页大小，默认20
- `difficulty` (int): 难度筛选
- `tag` (string): 标签筛选
- `keyword` (string): 关键词搜索

**响应示例**:
```json
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "current": 1,
    "size": 20,
    "total": 100,
    "pages": 5,
    "records": [
      {
        "id": 1,
        "title": "A+B Problem",
        "difficulty": 1,
        "totalSubmission": 1000,
        "acceptedSubmission": 800,
        "tags": ["模拟"]
      }
    ]
  }
}
```

### 获取题目详情

**GET** `/problem/{id}`

**路径参数**:
- `id` (long): 题目ID

**响应示例**:
```json
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "id": 1,
    "title": "A+B Problem",
    "description": "计算两个整数的和",
    "inputDescription": "输入两个整数",
    "outputDescription": "输出它们的和",
    "sampleInput": "1 2",
    "sampleOutput": "3",
    "difficulty": 1,
    "timeLimit": 1000,
    "memoryLimit": 65536,
    "tags": ["模拟"]
  }
}
```

### 创建题目

**POST** `/problem`

**请求头**:
```
Authorization: Bearer <token>
```

**请求参数**:
```json
{
  "title": "string",
  "description": "string",
  "inputDescription": "string",
  "outputDescription": "string",
  "sampleInput": "string",
  "sampleOutput": "string",
  "difficulty": 1,
  "timeLimit": 1000,
  "memoryLimit": 65536,
  "tags": ["tag1", "tag2"]
}
```

## 判题服务 (Judge Service)

### 提交代码

**POST** `/judge/submit`

**请求头**:
```
Authorization: Bearer <token>
```

**请求参数**:
```json
{
  "problemId": 1,
  "language": "java",
  "code": "public class Main { ... }",
  "contestId": null  // 可选，竞赛提交时需要
}
```

**响应示例**:
```json
{
  "code": 200,
  "message": "提交成功",
  "data": {
    "submissionId": 12345,
    "status": "PENDING"
  }
}
```

### 获取提交结果

**GET** `/judge/submission/{id}`

**路径参数**:
- `id` (long): 提交ID

**响应示例**:
```json
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "id": 12345,
    "problemId": 1,
    "userId": 100,
    "language": "java",
    "result": 2,  // 2=AC, 3=WA, 4=TLE, 5=MLE, 6=RE, 7=CE
    "score": 100,
    "timeUsed": 100,
    "memoryUsed": 1024,
    "submitTime": "2024-01-01T10:00:00",
    "judgeTime": "2024-01-01T10:00:05"
  }
}
```

### 获取提交列表

**GET** `/judge/submissions`

**查询参数**:
- `page` (int): 页码
- `size` (int): 每页大小
- `problemId` (long): 题目ID筛选
- `userId` (long): 用户ID筛选
- `result` (int): 结果筛选

## 竞赛服务 (Contest Service)

### 获取竞赛列表

**GET** `/contest/list`

**查询参数**:
- `page` (int): 页码
- `size` (int): 每页大小
- `status` (int): 状态筛选 (0=未开始, 1=进行中, 2=已结束)

**响应示例**:
```json
{
  "code": 200,
  "message": "获取成功",
  "data": {
    "current": 1,
    "size": 20,
    "total": 10,
    "pages": 1,
    "records": [
      {
        "id": 1,
        "title": "新手入门赛",
        "description": "适合新手的竞赛",
        "status": 1,
        "startTime": "2024-01-01T14:00:00",
        "endTime": "2024-01-01T16:00:00",
        "participantCount": 50
      }
    ]
  }
}
```

### 参加竞赛

**POST** `/contest/{id}/join`

**请求头**:
```
Authorization: Bearer <token>
```

**路径参数**:
- `id` (long): 竞赛ID

**请求参数** (私有竞赛需要):
```json
{
  "password": "string"  // 竞赛密码，可选
}
```

### 获取竞赛排名

**GET** `/contest/{id}/ranking`

**路径参数**:
- `id` (long): 竞赛ID

**响应示例**:
```json
{
  "code": 200,
  "message": "获取成功",
  "data": [
    {
      "rank": 1,
      "userId": 100,
      "username": "user1",
      "score": 300,
      "penaltyTime": 120,
      "solvedCount": 3,
      "submissions": {
        "A": { "result": 2, "submitTime": 15, "tryCount": 1 },
        "B": { "result": 2, "submitTime": 45, "tryCount": 2 },
        "C": { "result": 2, "submitTime": 90, "tryCount": 1 }
      }
    }
  ]
}
```

## 讨论服务 (Discussion Service)

### 获取讨论列表

**GET** `/discussion/list`

**查询参数**:
- `page` (int): 页码
- `size` (int): 每页大小
- `category` (int): 分类筛选
- `problemId` (long): 题目ID筛选

### 创建讨论

**POST** `/discussion`

**请求头**:
```
Authorization: Bearer <token>
```

**请求参数**:
```json
{
  "title": "string",
  "content": "string",
  "category": 1,
  "problemId": 1  // 可选
}
```

## AI服务 (AI Service)

### AI代码分析

**POST** `/ai/analyze`

**请求头**:
```
Authorization: Bearer <token>
```

**请求参数**:
```json
{
  "code": "string",
  "language": "java",
  "problemId": 1
}
```

**响应示例**:
```json
{
  "code": 200,
  "message": "分析完成",
  "data": {
    "suggestions": [
      "建议使用更高效的算法",
      "注意边界条件处理"
    ],
    "complexity": {
      "time": "O(n)",
      "space": "O(1)"
    },
    "score": 85
  }
}
```

### AI对话

**POST** `/ai/chat`

**请求头**:
```
Authorization: Bearer <token>
```

**请求参数**:
```json
{
  "message": "string",
  "context": {
    "problemId": 1,
    "code": "string"
  }
}
```

## 通知服务 (Notification Service)

### 获取通知列表

**GET** `/notification/list`

**请求头**:
```
Authorization: Bearer <token>
```

**查询参数**:
- `page` (int): 页码
- `size` (int): 每页大小
- `readStatus` (int): 阅读状态筛选

### 标记通知已读

**PUT** `/notification/{id}/read`

**请求头**:
```
Authorization: Bearer <token>
```

**路径参数**:
- `id` (long): 通知ID

## WebSocket接口

### 连接地址

```
ws://localhost:8090/ws/notification?token=<jwt_token>
```

### 消息格式

```json
{
  "type": "JUDGE_RESULT",
  "data": {
    "submissionId": 12345,
    "result": 2,
    "message": "判题完成"
  },
  "timestamp": 1703123456789
}
```

## 错误码参考

| 错误码 | 说明 | 处理建议 |
|--------|------|----------|
| 1001 | 用户名已存在 | 更换用户名 |
| 1002 | 邮箱已注册 | 使用其他邮箱或找回密码 |
| 1003 | 用户名或密码错误 | 检查输入信息 |
| 1004 | 账户被禁用 | 联系管理员 |
| 2001 | 题目不存在 | 检查题目ID |
| 2002 | 无权访问题目 | 检查权限设置 |
| 3001 | 竞赛不存在 | 检查竞赛ID |
| 3002 | 竞赛未开始 | 等待竞赛开始 |
| 3003 | 竞赛已结束 | 竞赛已结束 |
| 3004 | 竞赛密码错误 | 输入正确密码 |
| 4001 | 判题队列已满 | 稍后重试 |
| 4002 | 不支持的语言 | 使用支持的编程语言 |

## SDK和工具

### Java SDK

```xml
<dependency>
    <groupId>com.congbao</groupId>
    <artifactId>online-judge-sdk</artifactId>
    <version>1.0.0</version>
</dependency>
```

### Python SDK

```bash
pip install online-judge-python-sdk
```

### 测试工具

使用Postman导入API集合: [下载链接](./Online-Judge-API.postman_collection.json)

## 更新日志

- **v1.0** (2024-01-01): 初始API版本
- **v1.1** (2024-02-01): 新增AI服务接口
- **v1.2** (2024-03-01): 优化判题服务性能