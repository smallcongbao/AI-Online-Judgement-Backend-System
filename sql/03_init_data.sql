-- 在线判题系统初始数据脚本

USE online_judge;

-- 插入默认管理员用户
INSERT INTO tb_user (username, email, password, nickname, role, status) VALUES 
('admin', 'admin@online-judge.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8imdqMtcilojqD6c.Xbf0Xzqj1Wwe', '系统管理员', 3, 1),
('judge', 'judge@online-judge.com', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8imdqMtcilojqD6c.Xbf0Xzqj1Wwe', '判题系统', 2, 1);

-- 插入用户统计数据
INSERT INTO tb_user_stats (user_id) VALUES 
(1), (2);

-- 插入默认题目标签
INSERT INTO tb_problem_tag (name, color, description) VALUES
('数据结构', '#28a745', '涉及数据结构的算法题目'),
('算法', '#007bff', '基础算法题目'),
('动态规划', '#ffc107', '动态规划相关题目'),
('图论', '#dc3545', '图论算法题目'),
('字符串', '#6f42c1', '字符串处理题目'),
('数学', '#fd7e14', '数学相关题目'),
('模拟', '#20c997', '模拟类题目'),
('贪心', '#e83e8c', '贪心算法题目'),
('分治', '#6610f2', '分治算法题目'),
('搜索', '#17a2b8', '搜索算法题目');

-- 插入示例题目
INSERT INTO tb_problem (title, description, input_description, output_description, sample_input, sample_output, difficulty, time_limit, memory_limit, create_by) VALUES
('A+B Problem', 
'计算两个整数的和。这是一个经典的入门题目，用于测试判题系统的基本功能。', 
'输入包含两个整数a和b，用空格分隔。', 
'输出a和b的和。', 
'1 2', 
'3', 
1, 1000, 65536, 1),

('Hello World', 
'输出经典的"Hello World!"字符串。这是编程的第一步，让我们从这里开始吧！', 
'无输入。', 
'输出"Hello World!"（不包含引号）。', 
'', 
'Hello World!', 
1, 1000, 65536, 1),

('斐波那契数列', 
'计算斐波那契数列的第n项。斐波那契数列定义为：F(0)=0, F(1)=1, F(n)=F(n-1)+F(n-2) (n>=2)。', 
'输入一个整数n (0 <= n <= 40)。', 
'输出斐波那契数列的第n项。', 
'10', 
'55', 
2, 1000, 65536, 1);

-- 插入测试用例
INSERT INTO tb_test_case (problem_id, input, output, is_sample) VALUES
(1, '1 2', '3', 1),
(1, '10 20', '30', 0),
(1, '-5 5', '0', 0),
(1, '100 200', '300', 0),
(2, '', 'Hello World!', 1),
(3, '0', '0', 0),
(3, '1', '1', 0),
(3, '5', '5', 0),
(3, '10', '55', 1),
(3, '15', '610', 0);

-- 关联题目标签
INSERT INTO tb_problem_tag_relation (problem_id, tag_id) VALUES
(1, 7), -- A+B Problem - 模拟
(2, 7), -- Hello World - 模拟  
(3, 3), -- 斐波那契数列 - 动态规划
(3, 6); -- 斐波那契数列 - 数学

-- 插入示例竞赛
INSERT INTO tb_contest (title, description, type, start_time, end_time, create_by) VALUES
('新手入门赛', 
'欢迎来到在线判题系统！这是一场为新手准备的入门竞赛，包含一些基础的算法题目。', 
1, 
DATE_ADD(NOW(), INTERVAL 7 DAY),
DATE_ADD(NOW(), INTERVAL 7 DAY + INTERVAL 2 HOUR),
1);

-- 关联竞赛题目
INSERT INTO tb_contest_problem (contest_id, problem_id, display_id, score) VALUES
(1, 1, 'A', 100),
(1, 2, 'B', 100),
(1, 3, 'C', 200);

-- 插入系统通知
INSERT INTO tb_notification (title, content, type, target_type, sender_id) VALUES
('欢迎使用在线判题系统！', 
'欢迎来到我们的在线判题平台！这里有丰富的算法题目等待你来挑战。请先阅读使用说明，然后开始你的编程之旅吧！', 
1, 1, 1),
('系统维护通知', 
'系统将在每周日凌晨2:00-4:00进行例行维护，届时可能无法访问，请合理安排时间。如有紧急情况请联系管理员。', 
1, 1, 1);

-- 更新题目统计数据
UPDATE tb_problem SET total_submission = 0, accepted_submission = 0;
UPDATE tb_problem_tag SET usage_count = (
    SELECT COUNT(*) FROM tb_problem_tag_relation WHERE tb_problem_tag_relation.tag_id = tb_problem_tag.id
);