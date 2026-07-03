<template>
  <div class="favorites">
    <div class="page-header">
      <h2>❤️ 我的收藏</h2>
      <span class="count">共 {{ favorites.length }} 部电影</span>
    </div>

    <!-- 空状态 -->
    <div v-if="favorites.length === 0" class="empty-state">
      <div class="empty-icon">🎬</div>
      <p>还没有收藏任何电影</p>
      <button @click="goHome" class="go-home-btn">去逛逛</button>
    </div>

    <!-- 收藏列表 -->
    <div class="movie-grid">
      <div v-for="item in favorites" :key="item.id" class="movie-card" @click="goToDetail(item.movieId)">
        <!-- 海报 -->
        <div class="poster-wrapper">
          <img
            :src="item.poster || 'https://via.placeholder.com/200x280/2c3e50/fff?text=No+Poster'"
            :alt="item.title"
            referrerpolicy="no-referrer"
            @error="handleImageError"
          />
          <button @click.stop="removeFavorite(item.id)" class="delete-btn">
            <span>✕</span>
          </button>
        </div>

        <!-- 电影信息 -->
        <div class="movie-info">
          <h3 class="movie-title">{{ item.title || '未知电影' }}</h3>
          <p class="movie-director">🎬 {{ item.director || '未知导演' }}</p>
          <p class="movie-year">📅 {{ item.year || '未知年份' }}</p>
          <div class="movie-rating" v-if="item.rating && item.rating > 0">
            <span class="stars">⭐</span>
            <span class="rating-value">{{ item.rating }}</span>
          </div>
          <p class="favorite-time">❤️ 收藏于 {{ formatTime(item.createTime) }}</p>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import axios from 'axios'

const favorites = ref([])
const router = useRouter()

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

// 图片加载失败时显示占位图
const handleImageError = (e) => {
  e.target.src = 'https://via.placeholder.com/200x280/2c3e50/fff?text=No+Poster'
}

const fetchFavorites = async () => {
  try {
    const token = localStorage.getItem('token')
    if (!token) {
      alert('请先登录')
      router.push('/login')
      return
    }

    const res = await axios.get('/api/favorites', {
      headers: { Authorization: 'Bearer ' + token }
    })

    const favoriteList = res.data.data || []

    // ⭐ 获取每个收藏对应的电影详情
    for (let item of favoriteList) {
      try {
        const movieRes = await axios.get(`/api/movies/${item.movieId}`)
        const movieData = movieRes.data.data
        item.title = movieData.title
        item.poster = movieData.poster
        item.director = movieData.director
        item.year = movieData.year
        item.rating = movieData.rating
        item.description = movieData.description
      } catch (err) {
        console.error('获取电影详情失败:', err)
        item.title = '电影已下架'
        item.poster = ''
      }
    }

    favorites.value = favoriteList
  } catch (err) {
    console.error('获取收藏列表失败:', err)
    if (err.response?.status === 401) {
      alert('请先登录')
      router.push('/login')
    } else {
      alert('获取收藏列表失败，请稍后重试')
    }
  }
}

const removeFavorite = async (id) => {
  try {
    const token = localStorage.getItem('token')
    if (!token) {
      alert('请先登录')
      return
    }

    await axios.delete(`/api/favorites/${id}`, {
      headers: { Authorization: 'Bearer ' + token }
    })
    alert('已取消收藏')
    await fetchFavorites()
  } catch (err) {
    console.error('取消收藏失败:', err)
    alert('取消收藏失败，请稍后重试')
  }
}

const goToDetail = (movieId) => {
  router.push(`/movie/${movieId}`)
}

const goHome = () => {
  router.push('/')
}

onMounted(fetchFavorites)
</script>

<style scoped>
.favorites {
  padding: 20px;
  max-width: 1200px;
  margin: 0 auto;
  min-height: 100vh;
  background: #f8f9fa;
}

/* ========== 页面头部 ========== */
.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 20px 0 30px 0;
  border-bottom: 2px solid #e9ecef;
}

.page-header h2 {
  font-size: 28px;
  color: #2c3e50;
  margin: 0;
}

.page-header .count {
  font-size: 14px;
  color: #6c757d;
  background: #e9ecef;
  padding: 4px 16px;
  border-radius: 20px;
}

/* ========== 空状态 ========== */
.empty-state {
  text-align: center;
  padding: 80px 20px;
  background: white;
  border-radius: 16px;
  box-shadow: 0 2px 12px rgba(0,0,0,0.05);
}

.empty-icon {
  font-size: 64px;
  margin-bottom: 16px;
}

.empty-state p {
  font-size: 18px;
  color: #6c757d;
  margin-bottom: 20px;
}

.go-home-btn {
  padding: 10px 40px;
  background: #42b883;
  color: white;
  border: none;
  border-radius: 8px;
  font-size: 16px;
  cursor: pointer;
  transition: background 0.3s;
}

.go-home-btn:hover {
  background: #359f6e;
}

/* ========== 电影网格 ========== */
.movie-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: 24px;
  padding: 30px 0;
}

/* ========== 电影卡片 ========== */
.movie-card {
  background: white;
  border-radius: 12px;
  overflow: hidden;
  cursor: pointer;
  transition: transform 0.3s, box-shadow 0.3s;
  box-shadow: 0 2px 8px rgba(0,0,0,0.06);
}

.movie-card:hover {
  transform: translateY(-6px);
  box-shadow: 0 8px 24px rgba(0,0,0,0.12);
}

/* 海报 */
.poster-wrapper {
  position: relative;
  padding-top: 140%;
  background: #2c3e50;
  overflow: hidden;
}

.poster-wrapper img {
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.3s;
}

.movie-card:hover .poster-wrapper img {
  transform: scale(1.05);
}

/* 取消收藏按钮（覆盖在海报上） */
.delete-btn {
  position: absolute;
  top: 8px;
  right: 8px;
  width: 32px;
  height: 32px;
  border-radius: 50%;
  background: rgba(231, 76, 60, 0.85);
  color: white;
  border: none;
  cursor: pointer;
  font-size: 18px;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all 0.3s;
  z-index: 2;
}

.delete-btn:hover {
  background: #e74c3c;
  transform: scale(1.15);
}

.delete-btn span {
  line-height: 1;
}

/* 电影信息 */
.movie-info {
  padding: 14px 16px 16px;
}

.movie-title {
  font-size: 16px;
  font-weight: 600;
  color: #2c3e50;
  margin: 0 0 4px 0;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.movie-director {
  font-size: 13px;
  color: #6c757d;
  margin: 2px 0;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.movie-year {
  font-size: 13px;
  color: #6c757d;
  margin: 2px 0;
}

.movie-rating {
  display: flex;
  align-items: center;
  gap: 4px;
  margin: 4px 0 8px 0;
}

.movie-rating .stars {
  font-size: 14px;
}

.movie-rating .rating-value {
  font-size: 15px;
  font-weight: 600;
  color: #f39c12;
}

.favorite-time {
  font-size: 11px;
  color: #adb5bd;
  margin: 4px 0 0 0;
  padding-top: 8px;
  border-top: 1px solid #f1f3f5;
}

/* ========== 响应式 ========== */
@media (max-width: 768px) {
  .favorites {
    padding: 12px;
  }

  .page-header h2 {
    font-size: 20px;
  }

  .movie-grid {
    grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
    gap: 16px;
  }

  .movie-title {
    font-size: 14px;
  }
}

@media (max-width: 480px) {
  .movie-grid {
    grid-template-columns: repeat(2, 1fr);
    gap: 12px;
  }

  .movie-info {
    padding: 10px 12px 12px;
  }

  .movie-title {
    font-size: 13px;
  }

  .favorite-time {
    font-size: 10px;
  }
}
</style>