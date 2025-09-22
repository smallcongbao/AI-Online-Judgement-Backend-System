-- 在线判题系统数据库初始化脚本
-- 创建数据库
CREATE DATABASE IF NOT EXISTS online_judge DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE DATABASE IF NOT EXISTS nacos_config DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE online_judge;

-- 用户表
CREATE TABLE IF NOT EXISTS tb_user (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
    username VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名',
    email VARCHAR(100) NOT NULL UNIQUE COMMENT '邮箱',
    password VARCHAR(128) NOT NULL COMMENT '密码（加密）',
    nickname VARCHAR(50) COMMENT '昵称',
    avatar VARCHAR(255) COMMENT '头像URL',
    gender TINYINT DEFAULT 0 COMMENT '性别：0-未知，1-男，2-女',
    birthday DATE COMMENT '生日',
    school VARCHAR(100) COMMENT '学校',
    major VARCHAR(100) COMMENT '专业',
    phone VARCHAR(20) COMMENT '手机号',
    qq VARCHAR(20) COMMENT 'QQ号',
    wechat VARCHAR(50) COMMENT '微信号',
    github VARCHAR(100) COMMENT 'GitHub用户名',
    blog VARCHAR(255) COMMENT '博客地址',
    signature VARCHAR(255) COMMENT '个性签名',
    role TINYINT DEFAULT 1 COMMENT '角色：1-普通用户，2-管理员，3-超级管理员',
    status TINYINT DEFAULT 1 COMMENT '状态：0-禁用，1-正常',
    last_login_time DATETIME COMMENT '最后登录时间',
    last_login_ip VARCHAR(45) COMMENT '最后登录IP',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
    INDEX idx_username (username),
    INDEX idx_email (email),
    INDEX idx_create_time (create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- 用户统计表
CREATE TABLE IF NOT EXISTS tb_user_stats (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '统计ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    solved_count INT DEFAULT 0 COMMENT '解决题目数',
    submission_count INT DEFAULT 0 COMMENT '提交次数',
    accepted_count INT DEFAULT 0 COMMENT '通过次数',
    wrong_answer_count INT DEFAULT 0 COMMENT '答案错误次数',
    compile_error_count INT DEFAULT 0 COMMENT '编译错误次数',
    time_limit_exceeded_count INT DEFAULT 0 COMMENT '超时次数',
    memory_limit_exceeded_count INT DEFAULT 0 COMMENT '内存超限次数',
    runtime_error_count INT DEFAULT 0 COMMENT '运行错误次数',
    presentation_error_count INT DEFAULT 0 COMMENT '格式错误次数',
    system_error_count INT DEFAULT 0 COMMENT '系统错误次数',
    rating INT DEFAULT 1200 COMMENT '评分',
    max_rating INT DEFAULT 1200 COMMENT '最高评分',
    contest_count INT DEFAULT 0 COMMENT '参赛次数',
    rank_count INT DEFAULT 0 COMMENT '排名统计',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (user_id) REFERENCES tb_user(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_rating (rating)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户统计表';

-- 题目表
CREATE TABLE IF NOT EXISTS tb_problem (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '题目ID',
    title VARCHAR(255) NOT NULL COMMENT '题目标题',
    description TEXT NOT NULL COMMENT '题目描述',
    input_description TEXT COMMENT '输入描述',
    output_description TEXT COMMENT '输出描述',
    sample_input TEXT COMMENT '样例输入',
    sample_output TEXT COMMENT '样例输出',
    hint TEXT COMMENT '提示',
    source VARCHAR(255) COMMENT '题目来源',
    author VARCHAR(100) COMMENT '题目作者',
    difficulty TINYINT NOT NULL COMMENT '难度：1-简单，2-中等，3-困难，4-极难',
    time_limit INT DEFAULT 1000 COMMENT '时间限制（毫秒）',
    memory_limit INT DEFAULT 65536 COMMENT '内存限制（KB）',
    stack_limit INT DEFAULT 8192 COMMENT '栈限制（KB）',
    special_judge TINYINT DEFAULT 0 COMMENT '特判：0-否，1-是',
    spj_language VARCHAR(20) COMMENT '特判语言',
    spj_code TEXT COMMENT '特判代码',
    total_submission INT DEFAULT 0 COMMENT '总提交数',
    accepted_submission INT DEFAULT 0 COMMENT '通过数',
    status TINYINT DEFAULT 1 COMMENT '状态：0-隐藏，1-正常，2-比赛中',
    create_by BIGINT COMMENT '创建者',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
    INDEX idx_difficulty (difficulty),
    INDEX idx_status (status),
    INDEX idx_create_time (create_time),
    INDEX idx_accepted_rate (accepted_submission, total_submission)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='题目表';

-- 测试用例表
CREATE TABLE IF NOT EXISTS tb_test_case (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '测试用例ID',
    problem_id BIGINT NOT NULL COMMENT '题目ID',
    input TEXT COMMENT '输入数据',
    output TEXT COMMENT '期望输出',
    score INT DEFAULT 10 COMMENT '分数',
    is_sample TINYINT DEFAULT 0 COMMENT '是否样例：0-否，1-是',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (problem_id) REFERENCES tb_problem(id) ON DELETE CASCADE,
    INDEX idx_problem_id (problem_id),
    INDEX idx_is_sample (is_sample)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='测试用例表';

-- 提交记录表
CREATE TABLE IF NOT EXISTS tb_submission (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '提交ID',
    problem_id BIGINT NOT NULL COMMENT '题目ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    contest_id BIGINT COMMENT '比赛ID',
    code TEXT NOT NULL COMMENT '提交代码',
    language VARCHAR(20) NOT NULL COMMENT '编程语言',
    result TINYINT DEFAULT 0 COMMENT '判题结果：0-等待，1-正在判题，2-答案正确，3-答案错误，4-时间超限，5-内存超限，6-运行错误，7-编译错误，8-格式错误，9-系统错误',
    score INT DEFAULT 0 COMMENT '得分',
    time_used INT DEFAULT 0 COMMENT '用时（毫秒）',
    memory_used INT DEFAULT 0 COMMENT '内存使用（KB）',
    error_message TEXT COMMENT '错误信息',
    ip VARCHAR(45) COMMENT '提交IP',
    user_agent VARCHAR(255) COMMENT '用户代理',
    submit_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '提交时间',
    judge_time DATETIME COMMENT '判题时间',
    INDEX idx_problem_id (problem_id),
    INDEX idx_user_id (user_id),
    INDEX idx_contest_id (contest_id),
    INDEX idx_result (result),
    INDEX idx_submit_time (submit_time),
    FOREIGN KEY (problem_id) REFERENCES tb_problem(id),
    FOREIGN KEY (user_id) REFERENCES tb_user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='提交记录表';

-- 竞赛表
CREATE TABLE IF NOT EXISTS tb_contest (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '竞赛ID',
    title VARCHAR(255) NOT NULL COMMENT '竞赛标题',
    description TEXT COMMENT '竞赛描述',
    type TINYINT DEFAULT 1 COMMENT '竞赛类型：1-ACM，2-OI',
    status TINYINT DEFAULT 0 COMMENT '状态：0-未开始，1-进行中，2-已结束',
    auth TINYINT DEFAULT 1 COMMENT '权限：1-公开，2-私有，3-保护',
    password VARCHAR(50) COMMENT '密码（私有竞赛）',
    start_time DATETIME NOT NULL COMMENT '开始时间',
    end_time DATETIME NOT NULL COMMENT '结束时间',
    seal_rank_time DATETIME COMMENT '封榜时间',
    unseal_rank_time DATETIME COMMENT '解封时间',
    max_team_size INT DEFAULT 1 COMMENT '最大队伍人数',
    auto_register TINYINT DEFAULT 1 COMMENT '自动注册：0-否，1-是',
    allow_late_submission TINYINT DEFAULT 0 COMMENT '允许迟交：0-否，1-是',
    create_by BIGINT COMMENT '创建者',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
    INDEX idx_status (status),
    INDEX idx_start_time (start_time),
    INDEX idx_end_time (end_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='竞赛表';