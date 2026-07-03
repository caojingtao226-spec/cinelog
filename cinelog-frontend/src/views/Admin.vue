<template>
  <div class="admin">
    <h2>🔧 管理员后台</h2>

    <!-- 统计信息 -->
    <div class="stats">
      <div class="stat-card">
        <span class="stat-number">{{ movies.length }}</span>
        <span class="stat-label">总电影</span>
      </div>
      <div class="stat-card">
        <span class="stat-number">{{ categories.length }}</span>
        <span class="stat-label">总分类</span>
      </div>
      <div class="stat-card">
        <span class="stat-number">{{ users.length }}</span>
        <span class="stat-label">总用户</span>
      </div>
    </div>

    <!-- 操作按钮 -->
    <div class="actions">
      <button @click="showAddForm = !showAddForm" class="add-btn">
        {{ showAddForm ? '收起表单' : '➕ 添加电影' }}
      </button>
      <button @click="fetchData" class="refresh-btn">🔄 刷新</button>
    </div>

    <!-- ========== 添加电影表单 ========== -->
    <div v-if="showAddForm" class="form">
      <h3>📝 添加新电影</h3>
      <div class="form-row">
        <div class="form-group">
          <label>电影标题 <span class="required">*</span></label>
          <input v-model="newMovie.title" placeholder="请输入电影标题" />
        </div>
        <div class="form-group">
          <label>导演 <span class="required">*</span></label>
          <input v-model="newMovie.director" placeholder="请输入导演姓名" />
        </div>
      </div>

      <div class="form-row">
        <div class="form-group">
          <label>年份 <span class="required">*</span></label>
          <input v-model.number="newMovie.year" type="number" placeholder="2024" />
        </div>
        <div class="form-group">
          <label>评分</label>
          <input v-model.number="newMovie.rating" type="number" step="0.1" placeholder="0-10" />
        </div>
      </div>

      <div class="form-group">
        <label>分类 <span class="required">*</span></label>
        <div class="category-checkboxes">
          <label v-for="cat in categories" :key="cat.id" class="category-checkbox">
            <input type="checkbox" :value="cat.id" v-model="newMovieCategoryIds" />
            <span>{{ cat.name }}</span>
          </label>
        </div>
      </div>

      <div class="form-group">
        <label>剧情简介 <span class="required">*</span></label>
        <textarea v-model="newMovie.description" rows="3" placeholder="请输入电影简介"></textarea>
      </div>

      <div class="form-group">
        <label>电影海报</label>
        <div class="upload-area" @dragover.prevent @drop.prevent="handleDrop" @click="triggerFileInput">
          <input type="file" ref="fileInput" accept="image/*" @change="handleFileChange" style="display: none" />
          <div v-if="!newMoviePreview" class="upload-placeholder">
            <span class="icon">🖼️</span>
            <p>点击或拖拽上传海报</p>
            <span class="hint">支持 JPG、PNG，不超过 5MB</span>
          </div>
          <div v-else class="upload-preview">
            <img :src="newMoviePreview" alt="海报预览" />
            <button @click.stop="removeNewImage" class="remove-img">✕</button>
          </div>
        </div>
      </div>

      <div class="form-actions">
        <button @click="addMovie" class="submit-btn">提交电影</button>
        <button @click="resetNewForm" class="cancel-btn">重置</button>
      </div>
    </div>

    <!-- ========== 编辑电影表单 ========== -->
    <div v-if="showEditForm" class="form edit-form">
      <h3>✏️ 编辑电影</h3>
      <div class="form-row">
        <div class="form-group">
          <label>电影标题 <span class="required">*</span></label>
          <input v-model="editMovie.title" placeholder="请输入电影标题" />
        </div>
        <div class="form-group">
          <label>导演 <span class="required">*</span></label>
          <input v-model="editMovie.director" placeholder="请输入导演姓名" />
        </div>
      </div>

      <div class="form-row">
        <div class="form-group">
          <label>年份 <span class="required">*</span></label>
          <input v-model.number="editMovie.year" type="number" placeholder="2024" />
        </div>
        <div class="form-group">
          <label>评分</label>
          <input v-model.number="editMovie.rating" type="number" step="0.1" placeholder="0-10" />
        </div>
      </div>

      <div class="form-group">
        <label>剧情简介 <span class="required">*</span></label>
        <textarea v-model="editMovie.description" rows="3" placeholder="请输入电影简介"></textarea>
      </div>

      <div class="form-actions">
        <button @click="updateMovie" class="submit-btn">更新电影</button>
        <button @click="showEditForm = false" class="cancel-btn">取消</button>
      </div>
    </div>

    <!-- ========== 电影列表 ========== -->
    <div class="table-wrapper">
      <h3>🎬 电影列表</h3>
      <table>
        <thead>
          <tr>
            <th>ID</th>
            <th>海报</th>
            <th>标题</th>
            <th>导演</th>
            <th>年份</th>
            <th>评分</th>
            <th>分类</th>
            <th>操作</th>
          </tr>
        </thead>
        <tbody>
          <tr v-for="m in movies" :key="m.id">
            <td>{{ m.id }}</td>
            <td>
              <img :src="m.poster || 'https://via.placeholder.com/50x70/2c3e50/fff?text=No'" class="mini-poster" />
            </td>
            <td>{{ m.title }}</td>
            <td>{{ m.director }}</td>
            <td>{{ m.year }}</td>
            <td>⭐ {{ m.rating || '暂无' }}</td>
            <td>
              <span v-for="cat in m.categories" :key="cat.id" class="category-tag">
                {{ cat.name }}
              </span>
            </td>
            <td>
              <button @click="openEdit(m)" class="edit-btn">编辑</button>
              <button @click="deleteMovie(m.id)" class="delete-btn">删除</button>
              <button @click="openPosterUpdate(m)" class="poster-btn">海报</button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- ========== 更新海报弹窗 ========== -->
    <div v-if="showPosterModal" class="modal-overlay" @click="showPosterModal = false">
      <div class="modal" @click.stop>
        <h3>🖼️ 更新海报 - {{ posterMovie?.title }}</h3>
        <div class="upload-area" @dragover.prevent @drop.prevent="handlePosterDrop" @click="triggerPosterInput">
          <input type="file" ref="posterInput" accept="image/*" @change="handlePosterChange" style="display: none" />
          <div v-if="!posterPreview" class="upload-placeholder">
            <span class="icon">🖼️</span>
            <p>点击或拖拽上传新海报</p>
          </div>
          <div v-else class="upload-preview">
            <img :src="posterPreview" alt="新海报预览" />
          </div>
        </div>
        <div class="form-actions">
          <button @click="updatePoster" class="submit-btn">更新海报</button>
          <button @click="showPosterModal = false" class="cancel-btn">取消</button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import axios from 'axios'

const movies = ref([])
const categories = ref([])
const users = ref([])

// ========== 添加表单 ==========
const showAddForm = ref(false)
const newMovie = ref({ title: '', director: '', year: '', rating: '', description: '' })
const newMovieCategoryIds = ref([])
const newMovieFile = ref(null)
const newMoviePreview = ref(null)
const fileInput = ref(null)

// ========== 编辑表单 ==========
const showEditForm = ref(false)
const editMovie = ref({ id: '', title: '', director: '', year: '', rating: '', description: '' })

// ========== 海报更新 ==========
const showPosterModal = ref(false)
const posterMovie = ref(null)
const posterFile = ref(null)
const posterPreview = ref(null)
const posterInput = ref(null)

// ========== 获取所有数据 ==========
const fetchData = async () => {
  try {
    const token = localStorage.getItem('token')
    const headers = { Authorization: 'Bearer ' + token }

    const [moviesRes, categoriesRes, usersRes] = await Promise.all([
      axios.get('/api/movies', { headers }),
      axios.get('/api/categories', { headers }),
      axios.get('/api/users', { headers })
    ])

    movies.value = moviesRes.data.data || []
    categories.value = categoriesRes.data.data || []
    users.value = usersRes.data.data || []
  } catch (err) {
    console.error('获取数据失败:', err)
    alert('获取数据失败，请检查网络或登录状态')
  }
}

// ========== 添加电影 ==========
const addMovie = async () => {
  if (!newMovie.value.title.trim()) {
    alert('请输入电影标题')
    return
  }
  if (!newMovie.value.director.trim()) {
    alert('请输入导演姓名')
    return
  }
  if (!newMovie.value.year) {
    alert('请输入年份')
    return
  }
  if (newMovieCategoryIds.value.length === 0) {
    alert('请至少选择一个分类')
    return
  }
  if (!newMovie.value.description.trim()) {
    alert('请输入剧情简介')
    return
  }

  try {
    const token = localStorage.getItem('token')
    const formData = new FormData()
    formData.append('title', newMovie.value.title)
    formData.append('director', newMovie.value.director)
    formData.append('year', newMovie.value.year)
    formData.append('rating', newMovie.value.rating || 0)
    formData.append('categoryIds', newMovieCategoryIds.value.join(','))
    formData.append('description', newMovie.value.description)
    if (newMovieFile.value) {
      formData.append('file', newMovieFile.value)
    }

    const res = await axios.post('/api/movies/admin/add', formData, {
      headers: {
        'Authorization': 'Bearer ' + token,
        'Content-Type': 'multipart/form-data'
      }
    })

    if (res.data.code === 200) {
      alert('✅ 电影添加成功！')
      resetNewForm()
      fetchData()
    } else {
      alert('❌ ' + res.data.message)
    }
  } catch (err) {
    console.error(err)
    alert('添加失败：' + (err.response?.data?.message || '网络错误'))
  }
}

const resetNewForm = () => {
  newMovie.value = { title: '', director: '', year: '', rating: '', description: '' }
  newMovieCategoryIds.value = []
  newMovieFile.value = null
  newMoviePreview.value = null
  if (fileInput.value) fileInput.value.value = ''
  showAddForm.value = false
}

// ========== 编辑电影 ==========
const openEdit = (movie) => {
  editMovie.value = { ...movie }
  showEditForm.value = true
}

const updateMovie = async () => {
  if (!editMovie.value.title.trim()) {
    alert('请输入电影标题')
    return
  }
  if (!editMovie.value.director.trim()) {
    alert('请输入导演姓名')
    return
  }
  if (!editMovie.value.year) {
    alert('请输入年份')
    return
  }

  try {
    const token = localStorage.getItem('token')
    const res = await axios.put('/api/movies', editMovie.value, {
      headers: { Authorization: 'Bearer ' + token }
    })

    if (res.data.code === 200 && res.data.data) {
      alert('✅ 更新成功！')
      showEditForm.value = false
      fetchData()
    } else {
      alert('❌ 更新失败')
    }
  } catch (err) {
    console.error(err)
    alert('更新失败：' + (err.response?.data?.message || '网络错误'))
  }
}

// ========== 删除电影 ==========
const deleteMovie = async (id) => {
  if (!confirm('确定要删除这部电影吗？此操作不可恢复！')) return

  try {
    const token = localStorage.getItem('token')
    const res = await axios.delete(`/api/movies/${id}`, {
      headers: { Authorization: 'Bearer ' + token }
    })

    if (res.data.code === 200 && res.data.data) {
      alert('✅ 删除成功！')
      fetchData()
    } else {
      alert('❌ 删除失败：' + res.data.message)
    }
  } catch (err) {
    console.error(err)
    alert('删除失败：' + (err.response?.data?.message || '网络错误'))
  }
}

// ========== 打开海报更新弹窗 ==========
const openPosterUpdate = (movie) => {
  posterMovie.value = movie
  posterPreview.value = null
  posterFile.value = null
  showPosterModal.value = true
  // 重置 input
  if (posterInput.value) {
    posterInput.value.value = ''
  }
}

// ========== ⭐ 更新海报（修复版） ==========
const updatePoster = async () => {
  console.log('🔄 点击更新海报')
  console.log('📁 posterFile.value:', posterFile.value)

  if (!posterFile.value) {
    alert('请先选择一张图片')
    return
  }

  try {
    const token = localStorage.getItem('token')
    const formData = new FormData()
    formData.append('file', posterFile.value)

    console.log('📤 发送请求...')

    const res = await axios.put(`/api/movies/${posterMovie.value.id}/poster`, formData, {
      headers: {
        'Authorization': 'Bearer ' + token,
        'Content-Type': 'multipart/form-data'
      }
    })

    console.log('📥 响应:', res.data)

    if (res.data.code === 200) {
      alert('✅ 海报更新成功！')
      showPosterModal.value = false
      posterFile.value = null
      posterPreview.value = null
      if (posterInput.value) posterInput.value.value = ''
      fetchData()
    } else {
      alert('❌ ' + res.data.message)
    }
  } catch (err) {
    console.error('❌ 错误:', err)
    alert('更新海报失败：' + (err.response?.data?.message || '网络错误'))
  }
}

// ========== 文件处理 ==========
const triggerFileInput = () => {
  if (fileInput.value) fileInput.value.click()
}

const triggerPosterInput = () => {
  console.log('🖱️ 触发文件选择')
  if (posterInput.value) {
    posterInput.value.click()
  }
}

const handleFileChange = (e) => {
  const file = e.target.files[0]
  if (file) processNewFile(file)
}

const handleDrop = (e) => {
  const file = e.dataTransfer.files[0]
  if (file) processNewFile(file)
}

const processNewFile = (file) => {
  if (!file.type.startsWith('image/')) {
    alert('请上传图片文件')
    return
  }
  if (file.size > 5 * 1024 * 1024) {
    alert('文件大小不能超过5MB')
    return
  }
  newMovieFile.value = file
  const reader = new FileReader()
  reader.onload = (e) => newMoviePreview.value = e.target.result
  reader.readAsDataURL(file)
}

const removeNewImage = () => {
  newMovieFile.value = null
  newMoviePreview.value = null
  if (fileInput.value) fileInput.value.value = ''
}

// ⭐ 海报文件处理（修复版）
const handlePosterChange = (e) => {
  console.log('📁 handlePosterChange 触发')
  const file = e.target.files[0]
  console.log('📁 选择的文件:', file)
  if (file) processPosterFile(file)
}

const handlePosterDrop = (e) => {
  console.log('📁 handlePosterDrop 触发')
  const file = e.dataTransfer.files[0]
  console.log('📁 拖拽的文件:', file)
  if (file) processPosterFile(file)
}

// ⭐ 关键修复：处理海报文件
const processPosterFile = (file) => {
  console.log('📁 processPosterFile 开始处理')
  console.log('📁 文件:', file)

  if (!file.type.startsWith('image/')) {
    alert('请上传图片文件')
    return
  }
  if (file.size > 5 * 1024 * 1024) {
    alert('文件大小不能超过5MB')
    return
  }

  // ⭐ 关键：赋值给 posterFile
  posterFile.value = file
  console.log('✅ posterFile.value 已设置:', posterFile.value)

  const reader = new FileReader()
  reader.onload = (e) => {
    posterPreview.value = e.target.result
    console.log('✅ 预览已生成')
  }
  reader.readAsDataURL(file)
}

onMounted(fetchData)
</script>

<style scoped>
/* ... 样式保持不变 ... */
.admin {
  padding: 20px;
  max-width: 1200px;
  margin: 0 auto;
  min-height: 100vh;
  background: #f8f9fa;
}

h2 {
  color: #2c3e50;
  margin-bottom: 20px;
}

.stats {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 16px;
  margin-bottom: 24px;
}

.stat-card {
  background: white;
  padding: 20px;
  border-radius: 12px;
  text-align: center;
  box-shadow: 0 2px 8px rgba(0,0,0,0.06);
}

.stat-number {
  font-size: 32px;
  font-weight: 700;
  color: #42b883;
  display: block;
}

.stat-label {
  font-size: 14px;
  color: #6c757d;
}

.actions {
  display: flex;
  gap: 12px;
  margin-bottom: 20px;
}

.add-btn {
  padding: 10px 24px;
  background: #42b883;
  color: white;
  border: none;
  border-radius: 8px;
  cursor: pointer;
  font-size: 14px;
  font-weight: 600;
}

.add-btn:hover {
  background: #359f6e;
}

.refresh-btn {
  padding: 10px 24px;
  background: #6c757d;
  color: white;
  border: none;
  border-radius: 8px;
  cursor: pointer;
  font-size: 14px;
}

.refresh-btn:hover {
  background: #5a6268;
}

.form {
  background: white;
  padding: 24px;
  border-radius: 12px;
  margin-bottom: 20px;
  box-shadow: 0 2px 8px rgba(0,0,0,0.06);
}

.form h3 {
  margin-top: 0;
  color: #2c3e50;
}

.form-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 16px;
}

.form-group {
  margin-bottom: 14px;
}

.form-group label {
  display: block;
  font-size: 13px;
  font-weight: 600;
  color: #2c3e50;
  margin-bottom: 4px;
}

.required {
  color: #e74c3c;
}

.form-group input,
.form-group textarea {
  width: 100%;
  padding: 8px 12px;
  border: 1px solid #dee2e6;
  border-radius: 6px;
  font-size: 14px;
  box-sizing: border-box;
}

.form-group input:focus,
.form-group textarea:focus {
  outline: none;
  border-color: #42b883;
}

.form-group textarea {
  resize: vertical;
  font-family: inherit;
}

.category-checkboxes {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
  padding-top: 4px;
}

.category-checkbox {
  display: flex;
  align-items: center;
  gap: 4px;
  padding: 4px 12px;
  background: #f1f3f5;
  border-radius: 16px;
  cursor: pointer;
  font-size: 13px;
  transition: background 0.3s;
}

.category-checkbox:hover {
  background: #e9ecef;
}

.category-checkbox input[type="checkbox"] {
  width: 14px;
  height: 14px;
  cursor: pointer;
}

.category-checkbox span {
  user-select: none;
}

.form-actions {
  display: flex;
  gap: 12px;
  margin-top: 10px;
}

.submit-btn {
  padding: 8px 28px;
  background: #42b883;
  color: white;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-size: 14px;
  font-weight: 600;
}

.submit-btn:hover {
  background: #359f6e;
}

.cancel-btn {
  padding: 8px 28px;
  background: #6c757d;
  color: white;
  border: none;
  border-radius: 6px;
  cursor: pointer;
  font-size: 14px;
}

.cancel-btn:hover {
  background: #5a6268;
}

.upload-area {
  border: 2px dashed #dee2e6;
  border-radius: 10px;
  padding: 20px;
  text-align: center;
  cursor: pointer;
  transition: border-color 0.3s;
  min-height: 120px;
  display: flex;
  align-items: center;
  justify-content: center;
}

.upload-area:hover {
  border-color: #42b883;
}

.upload-placeholder .icon {
  font-size: 36px;
  display: block;
  margin-bottom: 4px;
}

.upload-placeholder p {
  color: #6c757d;
  margin: 0;
}

.upload-placeholder .hint {
  font-size: 12px;
  color: #adb5bd;
}

.upload-preview {
  position: relative;
  max-width: 150px;
  margin: 0 auto;
}

.upload-preview img {
  width: 100%;
  border-radius: 6px;
}

.remove-img {
  position: absolute;
  top: -8px;
  right: -8px;
  width: 24px;
  height: 24px;
  border-radius: 50%;
  background: #e74c3c;
  color: white;
  border: none;
  cursor: pointer;
  font-size: 12px;
}

.table-wrapper {
  background: white;
  padding: 20px;
  border-radius: 12px;
  box-shadow: 0 2px 8px rgba(0,0,0,0.06);
  overflow-x: auto;
}

.table-wrapper h3 {
  margin-top: 0;
  color: #2c3e50;
}

table {
  width: 100%;
  border-collapse: collapse;
  font-size: 14px;
}

th, td {
  padding: 10px 12px;
  text-align: left;
  border-bottom: 1px solid #f1f3f5;
}

th {
  background: #f8f9fa;
  font-weight: 600;
  color: #2c3e50;
}

tr:hover {
  background: #f8f9fa;
}

.mini-poster {
  width: 40px;
  height: 56px;
  object-fit: cover;
  border-radius: 4px;
}

.category-tag {
  display: inline-block;
  background: #e8f5e9;
  color: #2e7d32;
  padding: 1px 8px;
  border-radius: 10px;
  font-size: 11px;
  margin-right: 4px;
}

.edit-btn {
  padding: 4px 12px;
  background: #f39c12;
  color: white;
  border: none;
  border-radius: 4px;
  cursor: pointer;
  font-size: 12px;
  margin-right: 4px;
}

.edit-btn:hover {
  background: #d68910;
}

.delete-btn {
  padding: 4px 12px;
  background: #e74c3c;
  color: white;
  border: none;
  border-radius: 4px;
  cursor: pointer;
  font-size: 12px;
  margin-right: 4px;
}

.delete-btn:hover {
  background: #c0392b;
}

.poster-btn {
  padding: 4px 12px;
  background: #3498db;
  color: white;
  border: none;
  border-radius: 4px;
  cursor: pointer;
  font-size: 12px;
}

.poster-btn:hover {
  background: #2980b9;
}

.modal-overlay {
  position: fixed;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: rgba(0,0,0,0.5);
  display: flex;
  align-items: center;
  justify-content: center;
  z-index: 1000;
}

.modal {
  background: white;
  padding: 30px;
  border-radius: 16px;
  max-width: 450px;
  width: 90%;
  box-shadow: 0 8px 32px rgba(0,0,0,0.2);
}

.modal h3 {
  margin-top: 0;
  color: #2c3e50;
  text-align: center;
}

@media (max-width: 768px) {
  .stats {
    grid-template-columns: 1fr 1fr;
  }
  .form-row {
    grid-template-columns: 1fr;
  }
  .actions {
    flex-direction: column;
  }
  .add-btn, .refresh-btn {
    width: 100%;
    text-align: center;
  }
  table {
    font-size: 12px;
  }
  th, td {
    padding: 6px 8px;
  }
  .mini-poster {
    width: 30px;
    height: 42px;
  }
}

@media (max-width: 480px) {
  .stats {
    grid-template-columns: 1fr;
  }
  .admin {
    padding: 10px;
  }
}
</style>