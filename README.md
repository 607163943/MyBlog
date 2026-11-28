# MyBlog

> 基于 Spring Boot + Vue 3 的前后端分离个人博客系统

## 项目介绍

MyBlog 是一个前后端分离的个人博客系统，前端采用前后台分离的结构：

- **前台展示**：面向访客，提供首页、分类、标签、归档、搜索、文章详情与评论。
- **后台管理**：面向博主，提供数据总览、文章 / 分类 / 标签 / 评论 / 文件管理与个人中心。
- **后端服务**：Spring Boot 提供 REST 接口，按访问端拆分为 `/admin/**`（需登录）与 `/web/**`（公开）。

## 项目截图

### 前台

| 亮色主题 | 暗色主题 |
| --- | --- |
| ![首页-亮色](img/首页-light.png) | ![首页-暗色](img/首页-dark.png) |

### 后台

| 数据总览 | 文章管理 |
| --- | --- |
| ![后台-首页](img/后台-首页.png) | ![后台-文章](img/后台-文章.png) |

## 功能特性

### 前台展示

- 首页：文章分页、最新文章、站点统计与站长信息
- 分类 / 标签：列表页与对应文章列表
- 归档：按年月浏览文章
- 搜索：按标题、摘要、分类名、标签名匹配
- 文章详情：Markdown 渲染、浏览量统计、上一篇 / 下一篇
- 评论：两级回复，提交后进入待审核，站长评论带「博主」标识
- 亮 / 暗主题切换、侧栏收拢

### 后台管理

- 登录：账号密码 + 图形验证码，Sa-Token JWT 无状态认证
- 数据总览：统计卡片、文章浏览量 Top5、分类文章数排行、近 30 天浏览量趋势、贡献日历热力图
- 文章管理：Markdown 编辑、封面上传、草稿 / 发布、分类与标签维护
- 分类 / 标签管理：增删改查与批量删除
- 评论管理：审核状态切换，删除一级评论时级联删除回复
- 文件管理：图片上传、文件列表与引用次数，被引用的文件禁止删除
- 个人中心：头像 / 昵称 / 邮箱修改，密码修改（旧密码 + 图形验证码）

## 技术栈

| 端 | 主要技术 |
| --- | --- |
| 后端 | Java 8、Spring Boot 2.6.13、MyBatis-Plus 3.5.3.1、MySQL 8.0、Sa-Token 1.45.0（JWT Stateless）、Hutool 5.8.40、Maven |
| 后台管理 | Vue 3.5、Vite 8、TypeScript、Pinia、Vue Router、Element Plus、Milkdown、ECharts、axios、pnpm |
| 前台展示 | Vue 3.5、Vite 8、TypeScript、Pinia、Vue Router、Element Plus、md-editor-v3、remixicon、axios、pnpm |

## 目录结构

### 仓库根目录

```text
MyBlog/
├── backend/                     # Spring Boot 后端
├── frontend/
│   ├── admin/                   # 后台管理
│   └── web/                     # 前台展示
├── sql/
│   ├── myblog.sql               # 建库建表
│   └── mock.sql                 # Mock 数据
└── LICENSE
```

### 后端 backend/

```text
backend/
├── src/
│   ├── main/
│   │   ├── java/com/blog/
│   │   │   ├── BlogApplication.java   # 启动类
│   │   │   ├── annotation/            # 自定义注解（操作日志）
│   │   │   ├── aspect/                # 操作日志切面
│   │   │   ├── common/                # Result 统一响应、常量
│   │   │   ├── config/                # MyBatis-Plus / Web / Sa-Token / 上传配置
│   │   │   ├── controller/
│   │   │   │   ├── admin/             # 后台接口 /admin/**
│   │   │   │   └── web/               # 前台接口 /web/**
│   │   │   ├── enums/                 # 业务异常枚举
│   │   │   ├── exception/             # BusinessException
│   │   │   ├── handler/               # 全局异常处理
│   │   │   ├── mapper/                # Mapper 接口
│   │   │   ├── pojo/
│   │   │   │   ├── po/                # 数据库实体
│   │   │   │   ├── dto/               # 入参（admin / web 分包）
│   │   │   │   └── vo/                # 出参（admin / web 分包）
│   │   │   ├── service/
│   │   │   │   ├── admin/             # 后台业务（impl/ 为实现）
│   │   │   │   └── web/               # 前台业务（impl/ 为实现）
│   │   │   ├── task/                  # 定时任务（浏览量快照）
│   │   │   ├── util/                  # 工具类
│   │   │   └── validation/            # 校验分组
│   │   └── resources/
│   │       ├── application.yaml       # 公共配置
│   │       ├── application-dev.yaml   # dev 数据源与 JWT 密钥
│   │       └── mapper/                # MyBatis XML
│   └── test/                          # 测试
└── pom.xml                            # Maven 配置
```

### 后台

```text
frontend/admin/
├── src/
│   ├── api/                     # 接口请求
│   ├── assets/                  # 静态资源
│   ├── components/              # 公共组件
│   │   └── dashboard/           # 数据总览卡片与图表
│   ├── router/                  # 路由与登录守卫
│   ├── stores/                  # Pinia 状态
│   ├── styles/                  # 全局样式
│   ├── types/                   # 接口类型
│   ├── util/                    # axios 封装、格式化
│   ├── views/                   # 页面组件
│   ├── App.vue                  # 根组件
│   └── main.ts                  # 应用入口
├── public/                      # 静态资源
├── index.html                   # SPA 入口
├── package.json                 # 依赖与脚本
└── vite.config.ts               # Vite 配置与代理
```

### 前台

```text
frontend/web/
├── src/
│   ├── api/                     # 接口请求
│   ├── assets/                  # 静态资源
│   ├── components/              # 公共组件
│   ├── composables/             # 主题 / 侧栏 / 工具组状态
│   ├── config/                  # 站点兜底资料
│   ├── router/                  # 路由
│   ├── stores/                  # Pinia 状态
│   ├── styles/                  # 全局样式与主题变量
│   ├── types/                   # 接口类型
│   ├── util/                    # axios 封装、格式化
│   ├── views/                   # 页面组件
│   ├── App.vue                  # 根组件
│   └── main.ts                  # 应用入口
├── public/                      # 静态资源
├── index.html                   # SPA 入口
├── package.json                 # 依赖与脚本
└── vite.config.ts               # Vite 配置与代理
```

## 快速开始

### 环境要求

- JDK 8
- Maven 3.6+
- MySQL 8.0
- Node.js `^22.18.0 || >=24.12.0`
- pnpm 9+

### 1. 初始化数据库

将 `sql/` 目录下的脚本导入 MySQL：

- `sql/myblog.sql`：建库建表
- `sql/mock.sql`：Mock 数据（可选，含默认管理员账号）

> 建表脚本会先 `DROP TABLE IF EXISTS` 同名表，请勿直接对已有数据的库执行。

### 2. 修改配置

- `backend/src/main/resources/application-dev.yaml`：修改 MySQL 的 `host` / `port` / `database` / `username` / `password`，并替换 `jwt.key`
- `backend/src/main/resources/application.yaml`：图片存储目录 `upload.dir` 默认 `./upload`
- `application.yaml` 已默认激活 `dev` profile

### 3. 启动服务

分别在三个终端中执行：

#### 后端

```bash
cd backend
mvn spring-boot:run
```

#### 前台

```bash
cd frontend/web
pnpm install
pnpm dev
```

#### 后台

```bash
cd frontend/admin
pnpm install
pnpm dev
```

- 前台：`http://localhost:8000`
- 后台：`http://localhost:8001`
- 图片资源路径：`http://localhost:8080/image/**`（后端映射到 `upload.dir` 指定的存储目录）
- 默认账号：`admin` / `123456`（来自 Mock 数据，正式使用请修改）

### 4. 生产构建

```bash
# 后端可执行 jar：backend/target/
cd backend && mvn clean package

# 后台管理静态资源：frontend/admin/dist/
cd frontend/admin && pnpm build

# 前台静态资源：frontend/web/dist/
cd frontend/web && pnpm build
```

生产环境由 Nginx 托管两个 `dist/`，并将 `/api/`（需要配置去掉api前缀）与 `/image/`（保留路径）反向代理到后端 8080。

## 开源协议

本项目基于 [MIT License](LICENSE) 开源。Copyright (c) 2026 607163943.
