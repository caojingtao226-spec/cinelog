## 🎬 CineLog 影视收藏与影评平台

> 数据 24 级 Web 程序设计期末项目


## 📖 项目简介

CineLog 是一个影视收藏与影评管理平台，支持用户浏览电影、评分、发表评论、收藏电影，管理员可管理电影和分类数据。


## 🛠 技术栈

| 层级 | 技术 |
|------|------|
| 前端 | Vue 3 + Vue Router + Axios + Element Plus |
| 后端 | Spring Boot 2.7 + MyBatis-Plus |
| 数据库 | MySQL 8.0 |
| 认证 | JWT |
| 构建工具 | Maven + Vite |


## 🚀 快速启动

### 1. 环境要求

| 依赖 | 版本 |
|------|------|
| JDK | 11+ |
| MySQL | 8.0+ |
| Node.js | 16+ |
| Maven | 3.6+ |


### 2. 数据库配置

```sql
-- 创建数据库
CREATE DATABASE cinelog DEFAULT CHARACTER SET utf8mb4;

-- 导入 SQL 脚本
mysql -u root -p cinelog < db/cinelog.sql
```

> 📌 SQL 脚本位置：`cinelog-backend/db/cinelog.sql`


### 3. 后端启动

```bash
# 进入后端目录
cd cinelog-backend

# 修改数据库密码（application.yml）
# spring.datasource.password = 你的MySQL密码

# 启动项目
mvn spring-boot:run
```

> ✅ 后端启动后访问：**http://localhost:8080**


### 4. 前端启动

```bash
# 进入前端目录
cd cinelog-frontend

# 安装依赖
npm install

# 启动开发服务器
npm run dev
```

> ✅ 前端启动后访问：**http://localhost:5173**


## 📂 项目结构

```
cinelog/
├── cinelog-backend/          # 后端代码（Spring Boot）
│   ├── src/main/java/        # Java 源码
│   └── pom.xml               # Maven 依赖
├── cinelog-frontend/         # 前端代码（Vue 3）
│   ├── src/                  # Vue 源码
│   └── package.json          # npm 依赖
├── db/
│   └── cinelog.sql           # 数据库脚本
├── 接口测试集/
│   └── cinelog-api.json      # Apifox 测试集
├── README.md                 # 项目运行指南
├── 项目报告.pdf              # 项目报告
├── AI实践记录.md             # AI 辅助编程记录
└── 演示视频.mp4              # 核心功能演示
```


## 🔐 默认账号

| 角色 | 用户名 | 密码 |
|------|--------|------|
| 管理员 | admin | admin123 |


## ✨ 核心功能

| 模块 | 功能 |
|------|------|
| 🔐 用户认证 | 注册、登录、JWT 认证 |
| 🎬 电影浏览 | 列表展示、搜索、分类筛选、排序 |
| ⭐ 评分系统 | 1-10 分评分，自动计算平均分 |
| 💬 评论系统 | 发表评论、查看评论列表 |
| ❤️ 收藏功能 | 收藏/取消收藏、收藏列表 |
| 📊 热门排行 | 收藏数前 5 名 |
| 🔧 管理后台 | 添加/编辑/删除电影、数据统计 |
| 📁 文件上传 | 海报图片上传 |


## 👤 作者信息

| 姓名 | 学号 |
|------|------|
| 曹静韬 | [你的学号] |


## 📅 完成日期

2026 年 7 月

---

这样的格式更清晰美观，直接复制到你的 `README.md` 里就行！
