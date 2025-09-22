-- 在线判题系统数据库初始化脚本（续）

USE online_judge;

-- 讨论表
CREATE TABLE IF NOT EXISTS tb_discussion (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '讨论ID',
    title VARCHAR(255) NOT NULL COMMENT '讨论标题',
    content TEXT NOT NULL COMMENT '讨论内容',
    category TINYINT DEFAULT 1 COMMENT '分类：1-题解，2-求助，3-闲聊，4-公告',
    problem_id BIGINT COMMENT '关联题目ID',
    contest_id BIGINT COMMENT '关联比赛ID',
    user_id BIGINT NOT NULL COMMENT '发布者ID',
    top_level TINYINT DEFAULT 0 COMMENT '置顶级别：0-不置顶，1-普通置顶，2-全局置顶',
    view_count INT DEFAULT 0 COMMENT '浏览次数',
    like_count INT DEFAULT 0 COMMENT '点赞数',
    reply_count INT DEFAULT 0 COMMENT '回复数',
    status TINYINT DEFAULT 1 COMMENT '状态：0-隐藏，1-正常，2-精华',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
    INDEX idx_category (category),
    INDEX idx_problem_id (problem_id),
    INDEX idx_contest_id (contest_id),
    INDEX idx_user_id (user_id),
    INDEX idx_create_time (create_time),
    FOREIGN KEY (user_id) REFERENCES tb_user(id),
    FOREIGN KEY (problem_id) REFERENCES tb_problem(id),
    FOREIGN KEY (contest_id) REFERENCES tb_contest(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='讨论表';

-- 通知表
CREATE TABLE IF NOT EXISTS tb_notification (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '通知ID',
    title VARCHAR(255) NOT NULL COMMENT '通知标题',
    content TEXT COMMENT '通知内容',
    type TINYINT NOT NULL COMMENT '通知类型：1-系统通知，2-竞赛通知，3-判题结果，4-回复通知，5-点赞通知',
    target_type TINYINT COMMENT '目标类型：1-所有用户，2-指定用户，3-用户组',
    target_id BIGINT COMMENT '目标ID',
    sender_id BIGINT COMMENT '发送者ID',
    receiver_id BIGINT COMMENT '接收者ID',
    url VARCHAR(255) COMMENT '跳转链接',
    read_status TINYINT DEFAULT 0 COMMENT '阅读状态：0-未读，1-已读',
    send_status TINYINT DEFAULT 0 COMMENT '发送状态：0-未发送，1-已发送，2-发送失败',
    send_time DATETIME COMMENT '发送时间',
    read_time DATETIME COMMENT '阅读时间',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    deleted TINYINT DEFAULT 0 COMMENT '删除标志：0-未删除，1-已删除',
    INDEX idx_type (type),
    INDEX idx_receiver_id (receiver_id),
    INDEX idx_read_status (read_status),
    INDEX idx_create_time (create_time),
    FOREIGN KEY (sender_id) REFERENCES tb_user(id),
    FOREIGN KEY (receiver_id) REFERENCES tb_user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='通知表';

-- 设备管理表
CREATE TABLE IF NOT EXISTS tb_user_device (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '设备ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    device_id VARCHAR(100) NOT NULL COMMENT '设备唯一标识',
    device_name VARCHAR(100) COMMENT '设备名称',
    device_type TINYINT DEFAULT 1 COMMENT '设备类型：1-Web，2-Android，3-iOS，4-Desktop',
    platform VARCHAR(50) COMMENT '平台信息',
    browser VARCHAR(50) COMMENT '浏览器信息',
    version VARCHAR(20) COMMENT '版本号',
    ip_address VARCHAR(45) COMMENT 'IP地址',
    location VARCHAR(100) COMMENT '地理位置',
    last_active_time DATETIME COMMENT '最后活跃时间',
    login_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '登录时间',
    logout_time DATETIME COMMENT '登出时间',
    status TINYINT DEFAULT 1 COMMENT '状态：0-离线，1-在线，2-被踢出',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_user_id (user_id),
    INDEX idx_device_id (device_id),
    INDEX idx_status (status),
    INDEX idx_last_active_time (last_active_time),
    FOREIGN KEY (user_id) REFERENCES tb_user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='设备管理表';

-- 用户草稿表
CREATE TABLE IF NOT EXISTS tb_user_draft (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '草稿ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    problem_id BIGINT NOT NULL COMMENT '题目ID',
    language VARCHAR(20) NOT NULL COMMENT '编程语言',
    code TEXT COMMENT '代码内容',
    device_id VARCHAR(100) COMMENT '设备ID',
    sync_status TINYINT DEFAULT 0 COMMENT '同步状态：0-本地，1-已同步',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_user_id (user_id),
    INDEX idx_problem_id (problem_id),
    INDEX idx_sync_status (sync_status),
    FOREIGN KEY (user_id) REFERENCES tb_user(id) ON DELETE CASCADE,
    FOREIGN KEY (problem_id) REFERENCES tb_problem(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户草稿表';

-- 题目标签表
CREATE TABLE IF NOT EXISTS tb_problem_tag (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '标签ID',
    name VARCHAR(50) NOT NULL UNIQUE COMMENT '标签名称',
    color VARCHAR(10) DEFAULT '#007bff' COMMENT '标签颜色',
    description VARCHAR(255) COMMENT '标签描述',
    usage_count INT DEFAULT 0 COMMENT '使用次数',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    update_time DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_name (name),
    INDEX idx_usage_count (usage_count)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='题目标签表';

-- 题目标签关联表
CREATE TABLE IF NOT EXISTS tb_problem_tag_relation (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '关联ID',
    problem_id BIGINT NOT NULL COMMENT '题目ID',
    tag_id BIGINT NOT NULL COMMENT '标签ID',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    UNIQUE KEY uk_problem_tag (problem_id, tag_id),
    INDEX idx_problem_id (problem_id),
    INDEX idx_tag_id (tag_id),
    FOREIGN KEY (problem_id) REFERENCES tb_problem(id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tb_problem_tag(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='题目标签关联表';

-- 竞赛题目关联表
CREATE TABLE IF NOT EXISTS tb_contest_problem (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '关联ID',
    contest_id BIGINT NOT NULL COMMENT '竞赛ID',
    problem_id BIGINT NOT NULL COMMENT '题目ID',
    display_id VARCHAR(10) NOT NULL COMMENT '展示ID（如A、B、C）',
    score INT DEFAULT 100 COMMENT '分数',
    first_blood_user_id BIGINT COMMENT '首杀用户ID',
    first_blood_time DATETIME COMMENT '首杀时间',
    accept_count INT DEFAULT 0 COMMENT '通过人数',
    submit_count INT DEFAULT 0 COMMENT '提交人数',
    create_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    UNIQUE KEY uk_contest_problem (contest_id, problem_id),
    UNIQUE KEY uk_contest_display (contest_id, display_id),
    INDEX idx_contest_id (contest_id),
    INDEX idx_problem_id (problem_id),
    FOREIGN KEY (contest_id) REFERENCES tb_contest(id) ON DELETE CASCADE,
    FOREIGN KEY (problem_id) REFERENCES tb_problem(id) ON DELETE CASCADE,
    FOREIGN KEY (first_blood_user_id) REFERENCES tb_user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='竞赛题目关联表';

-- 竞赛参与者表
CREATE TABLE IF NOT EXISTS tb_contest_participant (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '参与ID',
    contest_id BIGINT NOT NULL COMMENT '竞赛ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    team_name VARCHAR(100) COMMENT '队伍名称',
    rank_num INT DEFAULT 0 COMMENT '排名',
    score INT DEFAULT 0 COMMENT '总分',
    penalty_time INT DEFAULT 0 COMMENT '罚时',
    last_submit_time DATETIME COMMENT '最后提交时间',
    register_time DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
    status TINYINT DEFAULT 1 COMMENT '状态：0-未参加，1-参加中，2-已完成',
    UNIQUE KEY uk_contest_user (contest_id, user_id),
    INDEX idx_contest_id (contest_id),
    INDEX idx_user_id (user_id),
    INDEX idx_rank (rank_num),
    FOREIGN KEY (contest_id) REFERENCES tb_contest(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES tb_user(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='竞赛参与者表';