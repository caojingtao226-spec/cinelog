<template>
  <div class="auth">
    <h2>📝 注册</h2>
    <input v-model="form.username" placeholder="用户名" />
    <input v-model="form.password" type="password" placeholder="密码" />
    <input v-model="form.email" placeholder="邮箱" />
    <input v-model="form.nickname" placeholder="昵称" />
    <button @click="register">注册</button>
    <p><router-link to="/login">已有账号？去登录</router-link></p>
  </div>
</template>

<script setup>
import { reactive } from 'vue'
import { useRouter } from 'vue-router'
import axios from 'axios'

const form = reactive({ username: '', password: '', email: '', nickname: '' })
const router = useRouter()

const register = async () => {
  try {
    const res = await axios.post('/api/auth/register', form)
    alert(res.data.message)
    if (res.data.code === 200) router.push('/login')
  } catch (err) {
    alert('注册失败')
  }
}
</script>

<style scoped>
.auth { max-width: 400px; margin: 50px auto; text-align: center; }
.auth input { display: block; width: 100%; padding: 10px; margin: 10px 0; border: 1px solid #ddd; border-radius: 4px; }
.auth button { width: 100%; padding: 10px; background: #409eff; color: white; border: none; border-radius: 4px; cursor: pointer; }
</style>