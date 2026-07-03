<template>
  <div class="auth">
    <h2>🔑 登录</h2>
    <input v-model="form.username" placeholder="用户名" />
    <input v-model="form.password" type="password" placeholder="密码" />
    <button @click="login">登录</button>
    <p><router-link to="/register">还没有账号？去注册</router-link></p>
  </div>
</template>

<script setup>
import { reactive } from 'vue'
import { useRouter } from 'vue-router'
import axios from 'axios'

const form = reactive({ username: '', password: '' })
const router = useRouter()

const login = async () => {
  try {
    const res = await axios.post('/api/auth/login', form)
    if (res.data.code === 200) {
      localStorage.setItem('token', res.data.data.token)
      alert('登录成功！')
      router.push('/')
    } else {
      alert(res.data.message)
    }
  } catch (err) {
    alert('登录失败')
  }
}
</script>

<style scoped>
.auth { max-width: 400px; margin: 50px auto; text-align: center; }
.auth input { display: block; width: 100%; padding: 10px; margin: 10px 0; border: 1px solid #ddd; border-radius: 4px; }
.auth button { width: 100%; padding: 10px; background: #42b883; color: white; border: none; border-radius: 4px; cursor: pointer; }
</style>