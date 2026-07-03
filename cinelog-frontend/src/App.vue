<template>
  <div id="app">
    <nav>
      <router-link to="/">🏠 首页</router-link>
      <router-link v-if="!isLogin" to="/login">🔑 登录</router-link>
      <router-link v-if="!isLogin" to="/register">📝 注册</router-link>
      <router-link v-if="isLogin" to="/favorites">❤️ 收藏</router-link>
      <router-link v-if="isAdmin" to="/admin">🔧 管理</router-link>
      <router-link v-if="isAdmin" to="/admin/movie" class="admin-link">➕ 添加电影</router-link>
      <button @click="logout" v-if="isLogin" class="logout-btn">退出</button>
    </nav>
    <router-view />
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'

const router = useRouter()
const isLogin = ref(false)
const isAdmin = ref(false)

const checkAuth = () => {
  const token = localStorage.getItem('token')
  isLogin.value = !!token
  if (token) {
    try {
      const payload = JSON.parse(atob(token.split('.')[1]))
      isAdmin.value = payload.role === 1
      console.log('✅ 用户信息:', payload)
      console.log('✅ isAdmin:', isAdmin.value)
    } catch (e) {
      console.error('解析 Token 失败:', e)
      isAdmin.value = false
    }
  } else {
    isAdmin.value = false
  }
}

const logout = () => {
  localStorage.removeItem('token')
  isLogin.value = false
  isAdmin.value = false
  router.push('/login')
}

onMounted(checkAuth)
</script>

<style>
* { margin: 0; padding: 0; box-sizing: border-box; }
body { font-family: Arial, sans-serif; background: #f5f5f5; }

nav {
  background: #42b883;
  padding: 12px 30px;
  display: flex;
  align-items: center;
  gap: 24px;
  flex-wrap: wrap;
}

nav a {
  color: white;
  text-decoration: none;
  font-size: 15px;
  padding: 6px 4px;
  white-space: nowrap;
}

nav a:hover {
  text-decoration: underline;
}

/* ⭐ 去掉激活状态的下划线 */
nav a.router-link-active {
  font-weight: bold;
  text-decoration: none;
}

/* ⭐ 添加电影 - 和普通链接一样 */
.admin-link {
  color: white;
  font-weight: bold;
  padding: 6px 4px;
  border-radius: 0;
  background: transparent;
}

.admin-link:hover {
  text-decoration: underline;
}

.logout-btn {
  background: rgba(255,255,255,0.2);
  color: white;
  border: none;
  padding: 6px 18px;
  border-radius: 4px;
  cursor: pointer;
  font-size: 15px;
  margin-left: auto;
  white-space: nowrap;
}

.logout-btn:hover {
  background: rgba(255,255,255,0.3);
}
</style>