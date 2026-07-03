AI 实践记录
一、使用的 AI 工具
工具	用途
Trae	代码生成、Bug修复
通义灵码	代码补全
二、核心 Prompts（8个）
序号	Prompt	AI 产出
1	"帮我生成 Spring Boot 项目，包含用户注册登录功能，使用 JWT 认证"	UserController、UserService、JwtUtil
2	"生成电影增删改查接口，包含分类关联，管理员权限控制"	MovieController、MovieService
3	"生成 Vue 3 电影列表页面，使用 Element Plus，支持搜索和分类筛选"	Home.vue
4	"生成电影详情页，包含评分和评论功能"	MovieDetail.vue
5	"生成收藏功能的后端接口"	FavoriteController
6	"帮我写文件上传接口，用于上传海报图片"	UploadController
7	"给后端添加全局异常处理"	GlobalExceptionHandler
8	"生成管理员后台页面，包含数据统计和电影管理"	Admin/Dashboard.vue
三、AI 代码修正案例
案例1：文件上传 404 问题
项目	内容
问题描述	前端上传海报时后端返回404，接口 /api/upload/poster 不存在
问题原因	AI 未生成文件上传接口
解决过程	手动创建 UploadController
修改前	无（接口不存在）
修改后	@PostMapping("/upload/poster") public Result<String> upload(@RequestParam("file") MultipartFile file) { ... }
案例2：跨域问题
项目	内容
问题描述	前端请求后端时浏览器报 CORS 错误
问题原因	前后端分离，后端未配置跨域
解决过程	创建 WebConfig 配置 CORS
修改前	无
修改后	registry.addMapping("/**").allowedOriginPatterns("*")
案例3：分类关联未保存
项目	内容
问题描述	添加电影时传了 categoryIds，但关联表无数据
问题原因	AI 只保存了 movie 表
解决过程	在保存电影后增加循环插入关联表
修改前	this.save(movie);
修改后	this.save(movie); for (Integer cid : dto.getCategoryIds()) { movieCategoryMapper.insert(...); }
四、总结
通过本次 Vibe Coding 实践，掌握了：

使用 AI 辅助生成代码的基本流程

如何审查和修正 AI 生成的代码

常见问题的排查和解决能力

前后端联调的基本方法