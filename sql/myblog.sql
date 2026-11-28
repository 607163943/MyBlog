-- ==============================================================
-- MyBlog 数据库建表脚本
-- 数据库：MySQL 8.0
-- 字符集：utf8mb4（表、连接均显式指定，避免中文注释乱码）
--
-- 导入方式（建议显式指定客户端字符集）：
--   mysql -u root -p --default-character-set=utf8mb4 < myblog.sql
--
-- 说明：
--   1. 本脚本文件本身以 UTF-8（无 BOM）编码保存
--   2. 表间关联均为逻辑外键，不建立物理外键约束
-- ==============================================================

-- 保证当前连接按 utf8mb4 解释脚本中的中文字节（必须最先执行）
SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS `myblog`
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_general_ci;

USE `myblog`;

SET FOREIGN_KEY_CHECKS = 0;

-- --------------------------------------------------------------
-- 1. 用户表
-- --------------------------------------------------------------
DROP TABLE IF EXISTS `tb_user`;
CREATE TABLE `tb_user` (
    `id`          int          NOT NULL AUTO_INCREMENT COMMENT '用户 ID',
    `username`    varchar(50)  NOT NULL COMMENT '登录用户名',
    `password`    varchar(100) NOT NULL COMMENT '登录密码（加密后存储，如 BCrypt）',
    `nickname`    varchar(50)  NOT NULL COMMENT '用户昵称，用于页面展示',
    `avatar`      varchar(255) DEFAULT NULL COMMENT '头像图片地址',
    `avatar_file_id` int        DEFAULT NULL COMMENT '头像文件 ID，关联 tb_file_asset.id；NULL 表示未关联文件（旧数据或外链头像）',
    `email`       varchar(100) DEFAULT NULL COMMENT '邮箱地址',
    `create_time` datetime     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_username` (`username`),
    KEY `idx_avatar_file_id` (`avatar_file_id`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_general_ci COMMENT = '用户表';

-- --------------------------------------------------------------
-- 2. 文章表
-- --------------------------------------------------------------
DROP TABLE IF EXISTS `tb_article`;
CREATE TABLE `tb_article` (
    `id`          int          NOT NULL AUTO_INCREMENT COMMENT '文章 ID',
    `title`       varchar(200) NOT NULL COMMENT '文章标题',
    `description` varchar(500) DEFAULT NULL COMMENT '文章描述/摘要，用于列表页展示',
    `content`     longtext     NOT NULL COMMENT '文章正文（Markdown 格式）',
    `cover`       varchar(255) DEFAULT NULL COMMENT '封面图片地址',
    `cover_file_id` int        DEFAULT NULL COMMENT '封面文件 ID，关联 tb_file_asset.id；NULL 表示未关联文件（旧数据或外链封面）',
    `category_id` int          NOT NULL DEFAULT 0 COMMENT '所属分类 ID，关联 tb_category.id；0 表示无分类',
    `category_sort` int        DEFAULT NULL COMMENT '分类内排序值，值越小越靠前；NULL 表示未编号或无分类',
    `author_id`   int          NOT NULL COMMENT '作者 ID，关联 tb_user.id',
    `status`      tinyint      NOT NULL DEFAULT 0 COMMENT '文章状态：0-草稿，1-已发布',
    `view_count`  int          NOT NULL DEFAULT 0 COMMENT '浏览量',
    `publish_time` datetime    DEFAULT NULL COMMENT '首次发布时间：草稿为 NULL，首次发布时写入，之后不再变更',
    `create_time` datetime     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_category_sort` (`category_id`, `category_sort`),
    KEY `idx_cover_file_id` (`cover_file_id`),
    KEY `idx_category_id` (`category_id`),
    KEY `idx_category_status_sort` (`category_id`, `status`, `category_sort`),
    KEY `idx_status` (`status`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_general_ci COMMENT = '文章表';

-- --------------------------------------------------------------
-- 3. 分类表
-- --------------------------------------------------------------
DROP TABLE IF EXISTS `tb_category`;
CREATE TABLE `tb_category` (
    `id`          int          NOT NULL AUTO_INCREMENT COMMENT '分类 ID',
    `name`        varchar(50)  NOT NULL COMMENT '分类名称',
    `description` varchar(200) DEFAULT NULL COMMENT '分类描述',
    `sort`        int          NOT NULL DEFAULT 0 COMMENT '排序值，值越小越靠前',
    `create_time` datetime     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_name` (`name`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_general_ci COMMENT = '分类表';

-- --------------------------------------------------------------
-- 4. 标签表
-- --------------------------------------------------------------
DROP TABLE IF EXISTS `tb_tag`;
CREATE TABLE `tb_tag` (
    `id`          int         NOT NULL AUTO_INCREMENT COMMENT '标签 ID',
    `name`        varchar(50) NOT NULL COMMENT '标签名称',
    `create_time` datetime    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_name` (`name`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_general_ci COMMENT = '标签表';

-- --------------------------------------------------------------
-- 5. 文章-标签中间表
-- --------------------------------------------------------------
DROP TABLE IF EXISTS `tb_article_tag`;
CREATE TABLE `tb_article_tag` (
    `id`          int      NOT NULL AUTO_INCREMENT COMMENT '关联记录 ID',
    `article_id`  int      NOT NULL COMMENT '文章 ID，关联 tb_article.id',
    `tag_id`      int      NOT NULL COMMENT '标签 ID，关联 tb_tag.id',
    `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_article_tag` (`article_id`, `tag_id`),
    KEY `idx_tag_id` (`tag_id`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_general_ci COMMENT = '文章-标签中间表';

-- --------------------------------------------------------------
-- 6. 评论表（二级结构：parent_id 分组，reply_to_id 记录 @ 关系）
-- --------------------------------------------------------------
DROP TABLE IF EXISTS `tb_comment`;
CREATE TABLE `tb_comment` (
    `id`          int         NOT NULL AUTO_INCREMENT COMMENT '评论 ID',
    `article_id`  int         NOT NULL COMMENT '所属文章 ID，关联 tb_article.id',
    `parent_id`   int         NOT NULL DEFAULT 0 COMMENT '所属一级评论 ID：0 表示自身为一级评论；二级评论统一记录所属一级评论的 ID',
    `reply_to_id` int         NOT NULL DEFAULT 0 COMMENT '被回复的评论 ID：0 表示无回复对象；可指向本线程的一级评论或同线程的其他二级评论，用于 @ 展示',
    `nickname`    varchar(50) NOT NULL COMMENT '评论者昵称',
    `email`       varchar(100) DEFAULT NULL COMMENT '评论者邮箱，用于展示头像或接收回复通知',
    `content`     text        NOT NULL COMMENT '评论内容',
    `status`      tinyint     NOT NULL DEFAULT 0 COMMENT '审核状态：0-待审核，1-已通过',
    `create_time` datetime    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
    PRIMARY KEY (`id`),
    KEY `idx_article_id` (`article_id`),
    KEY `idx_parent_id` (`parent_id`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_general_ci COMMENT = '评论表';

-- --------------------------------------------------------------
-- 7. 文章总浏览量每日快照表
-- --------------------------------------------------------------
DROP TABLE IF EXISTS `tb_view_snapshot`;
CREATE TABLE `tb_view_snapshot` (
    `id`               int      NOT NULL AUTO_INCREMENT COMMENT '快照记录 ID',
    `snapshot_date`    date     NOT NULL COMMENT '快照日期（自然日），一个自然日只保留一行',
    `total_view_count` bigint   NOT NULL DEFAULT 0 COMMENT '截至快照时刻的全站文章总浏览量',
    `create_time`      datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`      datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_snapshot_date` (`snapshot_date`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_general_ci COMMENT = '文章总浏览量每日快照表';

-- --------------------------------------------------------------
-- 8. 文章每日贡献统计表（后台首页贡献日历热力图数据源）
-- --------------------------------------------------------------
DROP TABLE IF EXISTS `tb_article_contribution`;
CREATE TABLE `tb_article_contribution` (
    `id`                 int      NOT NULL AUTO_INCREMENT COMMENT '贡献记录 ID',
    `user_id`            int      NOT NULL COMMENT '贡献用户 ID，关联 tb_user.id；写入时取当前登录用户',
    `contribution_date`  date     NOT NULL COMMENT '贡献日期（自然日），一个用户一天只保留一行',
    `contribution_count` int      NOT NULL DEFAULT 0 COMMENT '当日文章贡献次数（新增 + 编辑保存，草稿 / 发布均计入）',
    `create_time`        datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`        datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间；同时表示当日最后一次贡献时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_user_date` (`user_id`, `contribution_date`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_general_ci COMMENT = '文章每日贡献统计表';

-- --------------------------------------------------------------
-- 9. 文件资源表（一行对应一个实际存储对象，本地 / OSS 统一描述）
-- --------------------------------------------------------------
DROP TABLE IF EXISTS `tb_file_asset`;
CREATE TABLE `tb_file_asset` (
    `id`            int          NOT NULL AUTO_INCREMENT COMMENT '文件 ID',
    `storage_type`  tinyint      NOT NULL DEFAULT 0 COMMENT '存储类型：0-本地存储，1-OSS',
    `bucket`        varchar(100) NOT NULL DEFAULT '' COMMENT 'OSS Bucket 名称；本地存储为空串',
    `object_key`    varchar(255) NOT NULL COMMENT '存储对象键：OSS 为 object key；本地为相对存储根目录的路径，不含协议、域名和 MVC 前缀',
    `original_name` varchar(255) NOT NULL COMMENT '原始文件名，用于展示与下载',
    `content_type`  varchar(100) NOT NULL DEFAULT '' COMMENT 'MIME 类型，如 image/png',
    `file_size`     bigint       NOT NULL DEFAULT 0 COMMENT '文件大小（字节）',
    `uploader_id`   int          NOT NULL COMMENT '上传用户 ID，关联 tb_user.id',
    `create_time`   datetime     NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time`   datetime     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_storage_object` (`storage_type`, `bucket`, `object_key`),
    KEY `idx_uploader_id` (`uploader_id`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_general_ci COMMENT = '文件资源表';

-- --------------------------------------------------------------
-- 10. 文件引用表（记录业务数据对文件的使用关系）
-- --------------------------------------------------------------
DROP TABLE IF EXISTS `tb_file_ref`;
CREATE TABLE `tb_file_ref` (
    `id`          int         NOT NULL AUTO_INCREMENT COMMENT '引用记录 ID',
    `file_id`     int         NOT NULL COMMENT '文件 ID，关联 tb_file_asset.id',
    `biz_type`    varchar(32) NOT NULL COMMENT '业务类型：article-文章，user-用户，category-分类，comment-评论，site-站点配置',
    `biz_id`      int         NOT NULL DEFAULT 0 COMMENT '业务数据 ID，如文章 ID、用户 ID；0 表示站点级配置等无具体业务记录的场景',
    `create_time` datetime    NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    `update_time` datetime    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '修改时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uk_file_biz` (`file_id`, `biz_type`, `biz_id`),
    KEY `idx_biz` (`biz_type`, `biz_id`)
) ENGINE = InnoDB
  DEFAULT CHARSET = utf8mb4
  COLLATE = utf8mb4_general_ci COMMENT = '文件引用表';

SET FOREIGN_KEY_CHECKS = 1;
