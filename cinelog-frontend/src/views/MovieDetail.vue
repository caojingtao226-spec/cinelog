<template>
  <div v-if="movie" class="detail-page">
    <!-- 返回按钮 -->
    <button @click="goBack" class="back-btn">← 返回</button>

    <!-- 电影信息区 -->
    <div class="movie-container">
      <!-- 左侧：海报 -->
      <div class="poster-wrapper">
        <img
          :src="movie.poster"
          :alt="movie.title"
          referrerpolicy="no-referrer"
          @error="handleImageError"
        />
      </div>

      <!-- 右侧：电影信息 -->
      <div class="movie-info">
        <h1 class="movie-title">{{ movie.title }}</h1>

        <div class="meta-grid">
          <div class="meta-item">
            <span class="meta-label">🎬 导演</span>
            <span class="meta-value">{{ movie.director || '未知' }}</span>
          </div>
          <div class="meta-item">
            <span class="meta-label">📅 年份</span>
            <span class="meta-value">{{ movie.year || '未知' }}</span>
          </div>
          <div class="meta-item">
            <span class="meta-label">⭐ 评分</span>
            <span class="meta-value rating-value">{{ movie.rating || '暂无' }}</span>
          </div>
          <div class="meta-item">
            <span class="meta-label">📂 分类</span>
            <span class="meta-value">
              <span v-for="(cat, index) in movie.categories" :key="cat.id" class="category-tag">
                {{ cat.name }}
              </span>
              <span v-if="!movie.categories || movie.categories.length === 0">未分类</span>
            </span>
          </div>
        </div>

        <!-- 简介 -->
        <div class="description">
          <h3>📖 剧情简介</h3>
          <p>{{ movie.description || '暂无简介' }}</p>
        </div>

        <!-- 收藏按钮 -->
        <button @click="toggleFavorite" class="fav-btn" :class="{ favorited: isFavorited }">
          {{ isFavorited ? '❤️ 已收藏' : '🤍 收藏' }}
        </button>
      </div>
    </div>

    <!-- ⭐ 评分区域 -->
    <div class="rating-section">
      <h3>⭐ 评分</h3>
      <div class="stars">
        <span v-for="star in 10" :key="star" @click="rate(star)" class="star">
          {{ star <= userRating ? '⭐' : '☆' }}
        </span>
      </div>
      <p v-if="userRating">你给了 {{ userRating }} 分</p>
      <button @click="submitRating" class="submit-btn">提交评分</button>
    </div>

    <!-- ⭐ 评分分布图 -->
    <div v-if="totalRatings > 0" class="rating-distribution">
      <h4>📊 评分分布（共 {{ totalRatings }} 人评分）</h4>
      <div v-for="score in 10" :key="score" class="distribution-row">
        <span class="score-label">{{ score }}分</span>
        <div class="bar-track">
          <div
            class="bar-fill"
            :style="{ width: getPercent(score) + '%' }"
          ></div>
        </div>
        <span class="count-label">{{ getCount(score) }}人</span>
      </div>
    </div>

    <!-- 💬 评论区域 -->
    <div class="review-section">
      <h3>💬 发表评论</h3>
      <textarea v-model="reviewContent" placeholder="写点什么..." rows="3"></textarea>
      <button @click="submitReview" class="submit-btn">发表评论</button>
    </div>

    <!-- 评论列表 -->
    <div class="review-list">
      <h4>已有评论（{{ reviews.length }}）</h4>
      <div v-if="reviews.length === 0" class="empty-reviews">还没有评论，快来发表第一条吧！</div>
      <div v-for="r in reviews" :key="r.id" class="review-item">
        <div class="review-header">
          <strong class="username">{{ r.username || '匿名用户' }}</strong>
          <span class="review-time">{{ formatTime(r.createTime) }}</span>
        </div>
        <div class="review-body">
          <span v-if="r.rating > 0" class="review-rating">⭐ {{ r.rating }} 分</span>
          <span v-else>{{ r.content }}</span>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import axios from 'axios'

const movie = ref(null)
const reviews = ref([])
const userRating = ref(0)
const reviewContent = ref('')
const isFavorited = ref(false)
const route = useRoute()
const router = useRouter()
const isLogin = !!localStorage.getItem('token')

// ⭐ 评分分布
const ratingDistribution = ref({})
const totalRatings = ref(0)

// 图片加载失败时显示占位图
const handleImageError = (e) => {
  e.target.src = 'https://via.placeholder.com/300x420/2c3e50/fff?text=No+Poster'
}

// 格式化时间
const formatTime = (time) => {
  if (!time) return ''
  const date = new Date(time)
  const year = date.getFullYear()
  const month = String(date.getMonth() + 1).padStart(2, '0')
  const day = String(date.getDate()).padStart(2, '0')
  const hours = String(date.getHours()).padStart(2, '0')
  const minutes = String(date.getMinutes()).padStart(2, '0')
  return `${year}-${month}-${day} ${hours}:${minutes}`
}

// ⭐ 获取评分分布
const fetchRatingDistribution = async () => {
  try {
    const res = await axios.get(`/api/reviews/${route.params.id}/ratings/distribution`)
    const data = res.data.data
    totalRatings.value = data[0] || 0
    delete data[0]
    ratingDistribution.value = data
  } catch (err) {
    console.error('获取评分分布失败:', err)
  }
}

// ⭐ 计算百分比
const getPercent = (score) => {
  if (totalRatings.value === 0) return 0
  const count = ratingDistribution.value[score] || 0
  return (count / totalRatings.value * 100).toFixed(1)
}

// ⭐ 获取某分数的票数
const getCount = (score) => {
  return ratingDistribution.value[score] || 0
}

const fetchMovie = async () => {
  const res = await axios.get(`/api/movies/${route.params.id}`)
  movie.value = res.data.data
}

const fetchReviews = async () => {
  const res = await axios.get('/api/reviews')
  const allReviews = res.data.data.filter(r => r.movieId == route.params.id)

  for (let r of allReviews) {
    if (r.userId) {
      try {
        const userRes = await axios.get(`/api/users/${r.userId}`)
        r.username = userRes.data.data?.username || '用户' + r.userId
      } catch {
        r.username = '用户' + r.userId
      }
    } else {
      r.username = '匿名用户'
    }
  }

  allReviews.sort((a, b) => {
    return new Date(b.createTime) - new Date(a.createTime)
  })

  reviews.value = allReviews
}

const checkFavorite = async () => {
  if (!isLogin) return
  const res = await axios.get('/api/favorites', {
    headers: { Authorization: 'Bearer ' + localStorage.getItem('token') }
  })
  isFavorited.value = res.data.data.some(f => f.movieId == route.params.id)
}

const toggleFavorite = async () => {
  if (!isLogin) {
    alert('请先登录')
    return
  }
  if (isFavorited.value) {
    const res = await axios.get('/api/favorites', {
      headers: { Authorization: 'Bearer ' + localStorage.getItem('token') }
    })
    const fav = res.data.data.find(f => f.movieId == route.params.id)
    if (fav) {
      await axios.delete(`/api/favorites/${fav.id}`, {
        headers: { Authorization: 'Bearer ' + localStorage.getItem('token') }
      })
      isFavorited.value = false
      alert('已取消收藏')
    }
  } else {
    await axios.post('/api/favorites', {
      movieId: parseInt(route.params.id)
    }, {
      headers: { Authorization: 'Bearer ' + localStorage.getItem('token') }
    })
    isFavorited.value = true
    alert('收藏成功！')
  }
}

const rate = (star) => {
  userRating.value = star
}

const submitRating = async () => {
  if (!isLogin) {
    alert('请先登录')
    return
  }
  if (userRating.value === 0) {
    alert('请先选分')
    return
  }
  await axios.post('/api/reviews', {
    movieId: parseInt(route.params.id),
    rating: userRating.value,
    content: ''
  }, {
    headers: { Authorization: 'Bearer ' + localStorage.getItem('token') }
  })
  alert('评分成功！')
  userRating.value = 0
  await fetchMovie()
  await fetchReviews()
  await fetchRatingDistribution()
}

const submitReview = async () => {
  if (!isLogin) {
    alert('请先登录')
    return
  }
  if (!reviewContent.value.trim()) {
    alert('请写点什么')
    return
  }
  await axios.post('/api/reviews', {
    movieId: parseInt(route.params.id),
    rating: 0,
    content: reviewContent.value
  }, {
    headers: { Authorization: 'Bearer ' + localStorage.getItem('token') }
  })
  reviewContent.value = ''
  alert('评论成功！')
  await fetchReviews()
}

const goBack = () => {
  router.push('/')
}

onMounted(async () => {
  await fetchMovie()
  await fetchReviews()
  await checkFavorite()
  await fetchRatingDistribution()
})
</script>

<style scoped>
/* ========== 页面整体 ========== */
.detail-page {
  max-width: 1000px;
  margin: 0 auto;
  padding: 24px 20px 40px;
  min-height: 100vh;
  background: #f8f9fa;
}

/* ========== 返回按钮 ========== */
.back-btn {
  padding: 8px 20px;
  background: #42b883;
  color: white;
  border: none;
  border-radius: 8px;
  font-size: 14px;
  cursor: pointer;
  transition: background 0.3s;
  margin-bottom: 24px;
}

.back-btn:hover {
  background: #359f6e;
}

/* ========== 电影容器（左右布局） ========== */
.movie-container {
  display: flex;
  gap: 40px;
  background: white;
  border-radius: 16px;
  padding: 30px;
  box-shadow: 0 2px 12px rgba(0,0,0,0.06);
}

/* ========== 左侧海报 ========== */
.poster-wrapper {
  flex-shrink: 0;
  width: 260px;
  border-radius: 12px;
  overflow: hidden;
  box-shadow: 0 4px 16px rgba(0,0,0,0.12);
}

.poster-wrapper img {
  width: 100%;
  height: auto;
  display: block;
}

/* ========== 右侧电影信息 ========== */
.movie-info {
  flex: 1;
  min-width: 0;
}

.movie-title {
  font-size: 28px;
  font-weight: 700;
  color: #2c3e50;
  margin: 0 0 16px 0;
}

/* 信息网格 */
.meta-grid {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 8px 24px;
  margin-bottom: 16px;
}

.meta-item {
  display: flex;
  align-items: baseline;
  gap: 4px;
  padding: 6px 0;
  border-bottom: 1px solid #f1f3f5;
}

.meta-label {
  font-size: 13px;
  color: #6c757d;
  min-width: 50px;
}

.meta-value {
  font-size: 14px;
  color: #2c3e50;
  font-weight: 500;
}

.rating-value {
  color: #f39c12;
  font-weight: 700;
}

/* 分类标签 */
.category-tag {
  display: inline-block;
  background: #e8f5e9;
  color: #2e7d32;
  padding: 2px 10px;
  border-radius: 12px;
  font-size: 12px;
  font-weight: 500;
  margin-right: 4px;
}

/* 简介 */
.description {
  margin: 12px 0 20px 0;
}

.description h3 {
  font-size: 15px;
  color: #2c3e50;
  margin: 0 0 8px 0;
}

.description p {
  font-size: 14px;
  color: #555;
  line-height: 1.8;
  margin: 0;
  padding: 12px 16px;
  background: #f8f9fa;
  border-radius: 8px;
  border-left: 4px solid #42b883;
}

/* ========== 收藏按钮 ========== */
.fav-btn {
  padding: 10px 40px;
  font-size: 16px;
  font-weight: 600;
  border: none;
  border-radius: 8px;
  cursor: pointer;
  background: #e9ecef;
  color: #495057;
  transition: all 0.3s;
  margin-top: 4px;
}

.fav-btn:hover {
  transform: scale(1.02);
}

.fav-btn.favorited {
  background: #ff6b6b;
  color: white;
}

/* ========== 评分区域 ========== */
.rating-section {
  margin-top: 24px;
  padding: 20px 24px;
  background: white;
  border-radius: 12px;
  box-shadow: 0 2px 8px rgba(0,0,0,0.04);
}

.rating-section h3 {
  font-size: 16px;
  color: #2c3e50;
  margin: 0 0 12px 0;
}

.stars {
  font-size: 28px;
  display: flex;
  gap: 2px;
  flex-wrap: wrap;
}

.star {
  cursor: pointer;
  transition: transform 0.2s;
  user-select: none;
}

.star:hover {
  transform: scale(1.2);
}

/* ========== 评分分布 ========== */
.rating-distribution {
  margin-top: 20px;
  padding: 20px 24px;
  background: white;
  border-radius: 12px;
  box-shadow: 0 2px 8px rgba(0,0,0,0.04);
}

.rating-distribution h4 {
  margin: 0 0 12px 0;
  color: #2c3e50;
  font-size: 15px;
}

.distribution-row {
  display: flex;
  align-items: center;
  gap: 10px;
  margin-bottom: 4px;
}

.score-label {
  width: 40px;
  font-size: 13px;
  color: #555;
  text-align: right;
  flex-shrink: 0;
}

.bar-track {
  flex: 1;
  height: 18px;
  background: #f0f0f0;
  border-radius: 10px;
  overflow: hidden;
}

.bar-fill {
  height: 100%;
  background: linear-gradient(90deg, #f39c12, #e67e22);
  border-radius: 10px;
  transition: width 0.6s ease;
}

.count-label {
  width: 40px;
  font-size: 12px;
  color: #999;
  flex-shrink: 0;
}

/* ========== 评论区域 ========== */
.review-section {
  margin-top: 16px;
  padding: 20px 24px;
  background: white;
  border-radius: 12px;
  box-shadow: 0 2px 8px rgba(0,0,0,0.04);
}

.review-section h3 {
  font-size: 16px;
  color: #2c3e50;
  margin: 0 0 12px 0;
}

.review-section textarea {
  width: 100%;
  padding: 12px 16px;
  border: 1px solid #dee2e6;
  border-radius: 8px;
  font-size: 14px;
  font-family: inherit;
  resize: vertical;
  transition: border-color 0.3s;
  box-sizing: border-box;
}

.review-section textarea:focus {
  outline: none;
  border-color: #42b883;
}

/* ========== 提交按钮 ========== */
.submit-btn {
  margin-top: 10px;
  padding: 8px 28px;
  background: #409eff;
  color: white;
  border: none;
  border-radius: 6px;
  font-size: 14px;
  cursor: pointer;
  transition: background 0.3s;
}

.submit-btn:hover {
  background: #337ecc;
}

/* ========== 评论列表 ========== */
.review-list {
  margin-top: 16px;
  padding: 20px 24px;
  background: white;
  border-radius: 12px;
  box-shadow: 0 2px 8px rgba(0,0,0,0.04);
}

.review-list h4 {
  font-size: 16px;
  color: #2c3e50;
  margin: 0 0 16px 0;
  padding-bottom: 12px;
  border-bottom: 2px solid #f1f3f5;
}

.empty-reviews {
  text-align: center;
  color: #adb5bd;
  padding: 30px 0;
}

.review-item {
  padding: 12px 0;
  border-bottom: 1px solid #f1f3f5;
}

.review-item:last-child {
  border-bottom: none;
}

.review-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 4px;
}

.username {
  color: #2c3e50;
  font-size: 14px;
  font-weight: 600;
}

.review-time {
  color: #adb5bd;
  font-size: 12px;
}

.review-body {
  color: #555;
  font-size: 14px;
  padding-left: 2px;
}

.review-rating {
  color: #f39c12;
  font-weight: 600;
}

/* ========== 响应式 ========== */
@media (max-width: 768px) {
  .movie-container {
    flex-direction: column;
    padding: 20px;
    gap: 20px;
  }

  .poster-wrapper {
    width: 200px;
    margin: 0 auto;
  }

  .movie-title {
    font-size: 22px;
    text-align: center;
  }

  .meta-grid {
    grid-template-columns: 1fr 1fr;
    gap: 4px 16px;
  }

  .fav-btn {
    width: 100%;
  }

  .detail-page {
    padding: 16px 12px 30px;
  }

  .rating-section,
  .review-section,
  .review-list {
    padding: 16px;
  }
}

@media (max-width: 480px) {
  .poster-wrapper {
    width: 160px;
  }

  .movie-title {
    font-size: 18px;
  }

  .meta-grid {
    grid-template-columns: 1fr;
  }

  .stars {
    font-size: 22px;
  }
}
</style>