-- =============================================
-- CineLog 影视收藏与影评平台 - 数据库脚本
-- 版本：1.0
-- 日期：2026年7月
-- =============================================

CREATE DATABASE IF NOT EXISTS `cinelog` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE `cinelog`;

-- =============================================
-- 1. 用户表
-- =============================================
DROP TABLE IF EXISTS `user`;
CREATE TABLE `user` (
    `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
    `username` VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名',
    `password` VARCHAR(255) NOT NULL COMMENT '密码(BCrypt加密)',
    `email` VARCHAR(100) NOT NULL COMMENT '邮箱',
    `nickname` VARCHAR(50) DEFAULT NULL COMMENT '昵称',
    `avatar` VARCHAR(255) DEFAULT NULL COMMENT '头像URL',
    `role` TINYINT DEFAULT 0 COMMENT '角色: 0-普通用户, 1-管理员',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- =============================================
-- 2. 分类表
-- =============================================
DROP TABLE IF EXISTS `category`;
CREATE TABLE `category` (
    `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '分类ID',
    `name` VARCHAR(30) NOT NULL UNIQUE COMMENT '分类名称',
    `description` VARCHAR(100) DEFAULT NULL COMMENT '分类描述',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='分类表';

-- =============================================
-- 3. 电影表
-- =============================================
DROP TABLE IF EXISTS `movie`;
CREATE TABLE `movie` (
    `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '电影ID',
    `title` VARCHAR(100) NOT NULL COMMENT '电影标题',
    `director` VARCHAR(50) DEFAULT NULL COMMENT '导演',
    `year` INT DEFAULT NULL COMMENT '上映年份',
    `rating` DECIMAL(3,1) DEFAULT 0.0 COMMENT '平均评分',
    `poster` VARCHAR(255) DEFAULT NULL COMMENT '海报URL',
    `description` TEXT DEFAULT NULL COMMENT '剧情简介',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='电影表';

-- =============================================
-- 4. 电影-分类关联表（多对多）
-- =============================================
DROP TABLE IF EXISTS `movie_category`;
CREATE TABLE `movie_category` (
    `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '关联ID',
    `movie_id` INT NOT NULL COMMENT '电影ID',
    `category_id` INT NOT NULL COMMENT '分类ID',
    UNIQUE KEY `uk_movie_category` (`movie_id`, `category_id`),
    FOREIGN KEY (`movie_id`) REFERENCES `movie`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`category_id`) REFERENCES `category`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='电影-分类关联表';

-- =============================================
-- 5. 影评表
-- =============================================
DROP TABLE IF EXISTS `review`;
CREATE TABLE `review` (
    `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '影评ID',
    `user_id` INT NOT NULL COMMENT '用户ID',
    `movie_id` INT NOT NULL COMMENT '电影ID',
    `rating` INT NOT NULL COMMENT '评分 1-10',
    `content` VARCHAR(500) NOT NULL COMMENT '影评内容',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    FOREIGN KEY (`user_id`) REFERENCES `user`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`movie_id`) REFERENCES `movie`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='影评表';

-- =============================================
-- 6. 收藏表
-- =============================================
DROP TABLE IF EXISTS `favorite`;
CREATE TABLE `favorite` (
    `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '收藏ID',
    `user_id` INT NOT NULL COMMENT '用户ID',
    `movie_id` INT NOT NULL COMMENT '电影ID',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
    UNIQUE KEY `uk_user_movie` (`user_id`, `movie_id`),
    FOREIGN KEY (`user_id`) REFERENCES `user`(`id`) ON DELETE CASCADE,
    FOREIGN KEY (`movie_id`) REFERENCES `movie`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='收藏表';

-- =============================================
-- 7. 操作日志表
-- =============================================
DROP TABLE IF EXISTS `operation_log`;
CREATE TABLE `operation_log` (
    `id` INT PRIMARY KEY AUTO_INCREMENT COMMENT '日志ID',
    `user_id` INT DEFAULT NULL COMMENT '操作人ID',
    `username` VARCHAR(50) DEFAULT NULL COMMENT '操作人用户名',
    `operation_type` VARCHAR(20) NOT NULL COMMENT '操作类型: INSERT/UPDATE/DELETE',
    `target_table` VARCHAR(50) NOT NULL COMMENT '操作目标表',
    `target_id` INT DEFAULT NULL COMMENT '操作目标记录ID',
    `detail` JSON DEFAULT NULL COMMENT '操作详情(JSON格式)',
    `ip` VARCHAR(50) DEFAULT NULL COMMENT 'IP地址',
    `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='操作日志表';

-- =============================================
-- 8. 初始数据：分类
-- =============================================
INSERT INTO `category` (`name`, `description`) VALUES
('动作', '充满打斗和冒险的电影'),
('喜剧', '令人捧腹的搞笑电影'),
('科幻', '探索未来与科技的电影'),
('爱情', '浪漫动人的爱情故事'),
('悬疑', '充满谜题和反转的电影'),
('动画', '精彩的动画电影'),
('纪录片', '真实记录世界的影片'),
('恐怖', '令人毛骨悚然的电影');

-- =============================================
-- 9. 初始数据：管理员账号（密码: admin123）
-- =============================================
INSERT INTO `user` (`username`, `password`, `email`, `nickname`, `role`) VALUES
('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iAt6Z5E', 'admin@cinelog.com', '系统管理员', 1);

-- =============================================
-- 10. 初始数据：示例电影
-- =============================================
INSERT INTO `movie` (`title`, `director`, `year`, `description`, `poster`) VALUES
('盗梦空间', '克里斯托弗·诺兰', 2010, '道姆·柯布是一位技艺高超的盗贼，他的专长是在人们梦境中盗取潜意识里的秘密。为了回家与孩子团聚，他接受了一个看似不可能完成的任务。', '/uploads/inception.jpg'),
('阿甘正传', '罗伯特·泽米吉斯', 1994, '阿甘于二战结束后不久出生在美国南方阿拉巴马州一个闭塞的小镇，他先天弱智，但母亲不断鼓励他，使他先后成为大学橄榄球明星、越战英雄、乒乓球外交使者、亿万富翁。', '/uploads/forrest_gump.jpg'),
('肖申克的救赎', '弗兰克·德拉邦特', 1994, '一场谋杀案使银行家安迪蒙冤入狱，在监狱中他凭借自己的专业知识帮助狱警避税，逐渐获得典狱长的信任，最终成功越狱并揭露了监狱的腐败。', '/uploads/shawshank.jpg'),
('星际穿越', '克里斯托弗·诺兰', 2014, '近未来地球黄沙遍野，小麦、秋葵等基础农作物相继因枯萎病灭绝。前NASA宇航员库珀发现了一个神秘的时空裂缝，他和儿女穿越虫洞前往未知的星系寻找人类的新家园。', '/uploads/interstellar.jpg');

-- =============================================
-- 11. 初始数据：电影-分类关联
-- =============================================
INSERT INTO `movie_category` (`movie_id`, `category_id`) VALUES
(1, (SELECT id FROM category WHERE name='科幻')),
(1, (SELECT id FROM category WHERE name='悬疑')),
(2, (SELECT id FROM category WHERE name='爱情')),
(2, (SELECT id FROM category WHERE name='喜剧')),
(3, (SELECT id FROM category WHERE name='悬疑')),
(4, (SELECT id FROM category WHERE name='科幻')),
(4, (SELECT id FROM category WHERE name='悬疑'));