<template>
  <div class="admin-movie">
    <h2>🎬 管理员 - 添加电影</h2>

    <div class="form-container">
      <!-- 电影标题 -->
      <div class="form-group">
        <label>电影标题 <span class="required">*</span></label>
        <input v-model="movieData.title" type="text" placeholder="请输入电影标题" />
      </div>

      <!-- 导演 -->
      <div class="form-group">
        <label>导演 <span class="required">*</span></label>
        <input v-model="movieData.director" type="text" placeholder="请输入导演姓名" />
      </div>

      <!-- 年份 -->
      <div class="form-row">
        <div class="form-group">
          <label>年份 <span class="required">*</span></label>
          <input v-model="movieData.year" type="number" placeholder="2024" />
        </div>
        <div class="form-group">
          <label>评分</label>
          <input v-model="movieData.rating" type="number" step="0.1" placeholder="0-10" />
        </div>
      </div>

      <!-- 分类 -->
      <div class="form-group">
        <label>分类 <span class="required">*</span></label>
        <div class="category-checkboxes">
          <label v-for="cat in categories" :key="cat.id" class="category-checkbox">
            <input type="checkbox" :value="cat.id" v-model="selectedCategories" />
            <span>{{ cat.name }}</span>
          </label>
        </div>
      </div>

      <!-- 简介 -->
      <div class="form-group">
        <label>剧情简介 <span class="required">*</span></label>
        <textarea v-model="movieData.description" rows="4" placeholder="请输入电影简介"></textarea>
      </div>

      <!-- 海报上传 -->
      <div class="form-group">
        <label>电影海报</label>
        <div class="upload-area" @dragover.prevent @drop.prevent="handleDrop" @click="triggerFileInput">
          <input
            type="file"
            ref="fileInput"
            accept="image/*"
            @change="handleFileChange"
            style="display: none"
          />
          <div v-if="!previewImage" class="upload-placeholder">
            <span class="icon">🖼️</span>
            <p>点击或拖拽上传海报</p>
            <span class="hint">支持 JPG、PNG，不超过 5MB</span>
          </div>
          <div v-else class="upload-preview">
            <img :src="previewImage" alt="海报预览" />
            <button @click.stop="removeImage" class="remove-img">✕</button>
          </div>
        </div>
      </div>

      <!-- 提交按钮 -->
      <button @click="submitMovie" class="submit-btn" :disabled="loading">
        {{ loading ? '提交中...' : '添加电影' }}
      </button>

      <!-- 提示信息 -->
      <div v-if="message" class="message" :class="messageType">
        {{ message }}
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import axios from 'axios'
import { useRouter } from 'vue-router'

const router = useRouter()
const loading = ref(false)
const message = ref('')
const messageType = ref('success')
const fileInput = ref(null)
const previewImage = ref(null)
const uploadFile = ref(null)

// 电影数据
const movieData = ref({
  title: '',
  director: '',
  year: '',
  rating: '',
  description: '',
})

// 分类列表
const categories = ref([])
const selectedCategories = ref([])

// 获取分类列表
const fetchCategories = async () => {
  const res = await axios.get('/api/categories')
  categories.value = res.data.data
}

// 触发文件选择
const triggerFileInput = () => {
  fileInput.value.click()
}

// 处理文件选择
const handleFileChange = (e) => {
  const file = e.target.files[0]
  if (file) {
    processFile(file)
  }
}

// 处理拖拽
const handleDrop = (e) => {
  const file = e.dataTransfer.files[0]
  if (file) {
    processFile(file)
  }
}

// 处理文件
const processFile = (file) => {
  if (!file.type.startsWith('image/')) {
    alert('请上传图片文件')
    return
  }
  if (file.size > 5 * 1024 * 1024) {
    alert('文件大小不能超过5MB')
    return
  }
  uploadFile.value = file
  const reader = new FileReader()
  reader.onload = (e) => {
    previewImage.value = e.target.result
  }
  reader.readAsDataURL(file)
}

// 移除图片
const removeImage = () => {
  previewImage.value = null
  uploadFile.value = null
  fileInput.value.value = ''
}

// 提交电影
const submitMovie = async () => {
  if (!movieData.value.title.trim()) {
    message.value = '请输入电影标题'
    messageType.value = 'error'
    return
  }
  if (!movieData.value.director.trim()) {
    message.value = '请输入导演姓名'
    messageType.value = 'error'
    return
  }
  if (!movieData.value.year) {
    message.value = '请输入年份'
    messageType.value = 'error'
    return
  }
  if (selectedCategories.value.length === 0) {
    message.value = '请至少选择一个分类'
    messageType.value = 'error'
    return
  }
  if (!movieData.value.description.trim()) {
    message.value = '请输入剧情简介'
    messageType.value = 'error'
    return
  }

  loading.value = true
  message.value = ''

  try {
    const formData = new FormData()
    formData.append('title', movieData.value.title)
    formData.append('director', movieData.value.director)
    formData.append('year', movieData.value.year)
    formData.append('rating', movieData.value.rating || 0)
    formData.append('categoryIds', selectedCategories.value.join(','))
    formData.append('description', movieData.value.description)
    if (uploadFile.value) {
      formData.append('file', uploadFile.value)
    }

    const token = localStorage.getItem('token')
    const res = await axios.post('/api/movies/admin/add', formData, {
      headers: {
        'Authorization': 'Bearer ' + token,
        'Content-Type': 'multipart/form-data'
      }
    })

    if (res.data.code === 200) {
      message.value = '✅ 电影添加成功！'
      messageType.value = 'success'
      movieData.value = { title: '', director: '', year: '', rating: '', description: '' }
      selectedCategories.value = []
      removeImage()
      setTimeout(() => {
        router.push('/')
      }, 1500)
    } else {
      message.value = '❌ ' + res.data.message
      messageType.value = 'error'
    }
  } catch (err) {
    console.error(err)
    message.value = '❌ 添加失败：' + (err.response?.data?.message || '网络错误')
    messageType.value = 'error'
  } finally {
    loading.value = false
  }
}

onMounted(fetchCategories)
</script>

<style scoped>
.admin-movie {
  max-width: 700px;
  margin: 0 auto;
  padding: 30px 20px;
  min-height: 100vh;
  background: #f8f9fa;
}

h2 {
  text-align: center;
  color: #2c3e50;
  margin-bottom: 30px;
}

.form-container {
  background: white;
  padding: 30px;
  border-radius: 16px;
  box-shadow: 0 2px 12px rgba(0,0,0,0.06);
}

.form-group {
  margin-bottom: 20px;
}

.form-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 20px;
}

label {
  display: block;
  font-size: 14px;
  font-weight: 600;
  color: #2c3e50;
  margin-bottom: 6px;
}

.required {
  color: #e74c3c;
}

input, textarea {
  width: 100%;
  padding: 10px 14px;
  border: 1px solid #dee2e6;
  border-radius: 8px;
  font-size: 14px;
  transition: border-color 0.3s;
  box-sizing: border-box;
  font-family: inherit;
}

input:focus, textarea:focus {
  outline: none;
  border-color: #42b883;
}

.category-checkboxes {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
  padding-top: 4px;
}

.category-checkbox {
  display: flex;
  align-items: center;
  gap: 4px;
  padding: 6px 14px;
  background: #f1f3f5;
  border-radius: 20px;
  cursor: pointer;
  font-size: 14px;
  transition: background 0.3s;
}

.category-checkbox:hover {
  background: #e9ecef;
}

.category-checkbox input[type="checkbox"] {
  width: 16px;
  height: 16px;
  cursor: pointer;
}

.category-checkbox span {
  user-select: none;
}

.upload-area {
  border: 2px dashed #dee2e6;
  border-radius: 12px;
  padding: 30px;
  text-align: center;
  cursor: pointer;
  transition: border-color 0.3s, background 0.3s;
  min-height: 180px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.upload-area:hover {
  border-color: #42b883;
  background: #f8f9fa;
}

.upload-placeholder .icon {
  font-size: 48px;
  display: block;
  margin-bottom: 10px;
}

.upload-placeholder p {
  color: #6c757d;
  margin: 0 0 4px 0;
}

.upload-placeholder .hint {
  font-size: 12px;
  color: #adb5bd;
}

.upload-preview {
  position: relative;
  max-width: 200px;
  margin: 0 auto;
}

.upload-preview img {
  width: 100%;
  border-radius: 8px;
  box-shadow: 0 4px 12px rgba(0,0,0,0.1);
}

.remove-img {
  position: absolute;
  top: -10px;
  right: -10px;
  width: 28px;
  height: 28px;
  border-radius: 50%;
  background: #e74c3c;
  color: white;
  border: none;
  cursor: pointer;
  font-size: 14px;
  transition: transform 0.3s;
}

.remove-img:hover {
  transform: scale(1.1);
}

.submit-btn {
  width: 100%;
  padding: 12px;
  background: #42b883;
  color: white;
  border: none;
  border-radius: 8px;
  font-size: 16px;
  font-weight: 600;
  cursor: pointer;
  transition: background 0.3s;
  margin-top: 10px;
}

.submit-btn:hover:not(:disabled) {
  background: #359f6e;
}

.submit-btn:disabled {
  background: #adb5bd;
  cursor: not-allowed;
}

.message {
  margin-top: 16px;
  padding: 12px 16px;
  border-radius: 8px;
  text-align: center;
  font-size: 14px;
}

.message.success {
  background: #d4edda;
  color: #155724;
}

.message.error {
  background: #f8d7da;
  color: #721c24;
}

@media (max-width: 600px) {
  .form-row {
    grid-template-columns: 1fr;
  }
  .form-container {
    padding: 20px;
  }
}
</style>