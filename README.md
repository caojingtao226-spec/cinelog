🎬 CineLog 影视收藏与影评平台
📌 项目简介
CineLog 是一个影视收藏与影评管理平台，支持用户浏览电影、评分、发表评论、收藏电影，管理员可管理电影和分类数据。

🛠 技术栈
层级	技术
前端	Vue 3 + Vue Router + Axios + Element Plus
后端	Spring Boot 2.7 + MyBatis-Plus
数据库	MySQL 8.0
认证	JWT
构建工具	Maven + Vite


🚀 快速启动
1. 环境要求
   JDK 11+

MySQL 8.0+

Node.js 16+

Maven 3.6+

2. 数据库配置
   bash
# 1. 创建数据库
CREATE DATABASE cinelog DEFAULT CHARACTER SET utf8mb4;

# 2. 导入 SQL 脚本
mysql -u root -p cinelog < db/cinelog.sql
SQL 脚本位置：cinelog-backend/db/cinelog.sql

3. 后端启动
   bash
# 进入后端目录
cd cinelog-backend

# 修改 application.yml 中的数据库密码
# spring.datasource.password = 你的MySQL密码

# 启动项目
mvn spring-boot:run
后端启动后访问：http://localhost:8080

4. 前端启动
   bash
# 进入前端目录
cd cinelog-frontend

# 安装依赖
npm install

# 启动开发服务器
npm run dev
前端启动后访问：http://localhost:5173






📂 项目结构
text
cinelog-backend/          # 后端代码
├── src/main/java/com/cinelog/
│   ├── controller/       # 控制器层
│   ├── service/          # 业务逻辑层
│   ├── mapper/           # 数据访问层
│   ├── entity/           # 实体类
│   ├── dto/              # 数据传输对象
│   ├── config/           # 配置类
│   ├── common/           # 通用类
│   ├── interceptor/      # 拦截器（JWT认证）
│   └── util/             # 工具类
└── src/main/resources/
└── application.yml   # 配置文件

cinelog-frontend/          # 前端代码
├── src/
│   ├── views/            # 页面组件
│   ├── components/       # 公共组件
│   ├── api/              # API 请求封装
│   ├── router/           # 路由配置
│   └── App.vue
└── package.json


🔐 默认账号
角色	用户名	密码
管理员	admin	admin123
👤 作者信息
姓名	学号
曹静韬	202412904102
📅 完成日期
2026 年 7 月