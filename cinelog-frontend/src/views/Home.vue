<template>
  <div class="home-container">
    <!-- 左侧主内容 -->
    <div class="main-content">
      <h1>🎬 CineLog 影视收藏</h1>

      <!-- ⭐ 搜索框 -->
      <div class="search-bar">
        <input
          v-model="searchKeyword"
          type="text"
          placeholder="🔍 搜索电影或导演..."
          @keyup.enter="searchMovies"
          class="search-input"
        />
        <button @click="searchMovies" class="search-btn">搜索</button>
        <button v-if="searchKeyword" @click="clearSearch" class="clear-btn">✕ 清除</button>
      </div>

      <!-- 分类筛选 -->
      <div class="filter">
        <select v-model="selectedCategory" @change="filterMovies">
          <option value="">全部电影</option>
          <option v-for="c in categories" :key="c.id" :value="c.id">{{ c.name }}</option>
        </select>

        <select v-model="sortBy" @change="filterMovies">
          <option value="">默认排序</option>
          <option value="rating_desc">评分最高</option>
          <option value="rating_asc">评分最低</option>
          <option value="year_desc">最新上映</option>
          <option value="year_asc">最早上映</option>
        </select>
      </div>

      <!-- 搜索结果提示 -->
      <div v-if="searchKeyword" class="search-info">
        找到 <strong>{{ filteredMovies.length }}</strong> 部与 "<strong>{{ searchKeyword }}</strong>" 相关的电影
      </div>

      <div class="movie-grid">
        <div v-for="movie in filteredMovies" :key="movie.id" class="movie-card" @click="goToDetail(movie.id)">
          <img
            :src="movie.poster"
            :alt="movie.title"
            referrerpolicy="no-referrer"
            @error="e => e.target.src = 'https://via.placeholder.com/200x280/2c3e50/fff?text=' + encodeURIComponent(movie.title)"
          />
          <h3>{{ movie.title }}</h3>
          <p>{{ movie.director }} · {{ movie.year }}</p>
          <div class="categories">
            <span v-for="cat in movie.categories" :key="cat.id" class="category-tag">
              {{ cat.name }}
            </span>
          </div>
          <p>⭐ {{ movie.rating || '暂无评分' }}</p>
        </div>
      </div>

      <!-- 空状态 -->
      <div v-if="filteredMovies.length === 0 && searchKeyword" class="empty-state">
        <p>😅 没有找到与 "<strong>{{ searchKeyword }}</strong>" 相关的电影</p>
        <button @click="clearSearch" class="clear-btn">返回全部电影</button>
      </div>
    </div>

    <!-- ⭐ 右侧：热门电影排行榜 -->
    <div class="sidebar">
      <div class="hot-list">
        <h3>🔥 热门电影</h3>
        <div v-if="hotMovies.length === 0" class="hot-empty">
          <p>暂无数据</p>
        </div>
        <div
          v-for="(movie, index) in hotMovies"
          :key="movie.id"
          class="hot-item"
          @click="goToDetail(movie.id)"
        >
          <span class="rank" :class="getRankClass(index)">{{ index + 1 }}</span>
          <span class="hot-title">{{ movie.title }}</span>
          <span class="hot-count">❤️ {{ movie.favoriteCount }}</span>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import axios from 'axios'

const allMovies = ref([])
const filteredMovies = ref([])
const categories = ref([])
const selectedCategory = ref('')
const sortBy = ref('')
const searchKeyword = ref('')
const router = useRouter()

// ⭐ 热门电影
const hotMovies = ref([])

// ⭐ 获取排名样式
const getRankClass = (index) => {
  if (index < 3) return 'rank-gold'   // 前三名金色
  return 'rank-normal'                 // 4-5名灰色
}

const fetchCategories = async () => {
  try {
    const res = await axios.get('/api/categories')
    categories.value = res.data.data || []
  } catch (err) {
    console.error('获取分类失败:', err)
    categories.value = []
  }
}

const fetchMovies = async () => {
  try {
    const res = await axios.get('/api/movies')
    console.log('📁 电影数据:', res.data)
    allMovies.value = res.data.data || []
    filterMovies()
  } catch (err) {
    console.error('加载电影失败:', err)
    allMovies.value = []
    filteredMovies.value = []
  }
}

// ⭐ 获取热门电影
const fetchHotMovies = async () => {
  try {
    const res = await axios.get('/api/movies/hot')
    hotMovies.value = res.data.data || []
    console.log('🔥 热门电影:', hotMovies.value)
  } catch (err) {
    console.error('获取热门电影失败:', err)
    hotMovies.value = []
  }
}

// ⭐ 搜索电影
const searchMovies = async () => {
  const keyword = searchKeyword.value.trim()
  if (!keyword) {
    fetchMovies()
    return
  }

  try {
    const res = await axios.get(`/api/movies/search?keyword=${encodeURIComponent(keyword)}`)
    allMovies.value = res.data.data || []
    filterMovies()
  } catch (err) {
    console.error('搜索失败:', err)
    alert('搜索失败，请稍后重试')
  }
}

// ⭐ 清除搜索
const clearSearch = () => {
  searchKeyword.value = ''
  fetchMovies()
}

const filterMovies = () => {
  let data = [...allMovies.value]

  if (selectedCategory.value) {
    data = data.filter(m =>
      m.categories && m.categories.some(c => c.id == selectedCategory.value)
    )
  }

  if (sortBy.value) {
    switch (sortBy.value) {
      case 'rating_desc':
        data.sort((a, b) => (b.rating || 0) - (a.rating || 0))
        break
      case 'rating_asc':
        data.sort((a, b) => (a.rating || 0) - (b.rating || 0))
        break
      case 'year_desc':
        data.sort((a, b) => b.year - a.year)
        break
      case 'year_asc':
        data.sort((a, b) => a.year - b.year)
        break
    }
  }

  filteredMovies.value = data
}

const goToDetail = (id) => {
  if (id) {
    router.push(`/movie/${id}`)
  } else {
    console.error('电影ID无效:', id)
  }
}

onMounted(async () => {
  await fetchCategories()
  await fetchMovies()
  await fetchHotMovies()
})
</script>

<style scoped>
.home-container {
  display: flex;
  gap: 30px;
  padding: 0 20px;
  max-width: 1200px;
  margin: 0 auto;
}

.main-content {
  flex: 1;
  min-width: 0;
}

.sidebar {
  width: 220px;
  flex-shrink: 0;
  padding-top: 20px;
}

h1 { text-align: center; padding: 20px 0 0 0; }

.search-bar {
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 10px;
  padding: 15px 0 15px 0;
  max-width: 600px;
  margin: 0 auto;
}

.search-input {
  flex: 1;
  padding: 10px 16px;
  border: 2px solid #ddd;
  border-radius: 8px;
  font-size: 15px;
  transition: border-color 0.3s;
  outline: none;
}

.search-input:focus {
  border-color: #42b883;
}

.search-btn {
  padding: 10px 24px;
  background: #42b883;
  color: white;
  border: none;
  border-radius: 8px;
  cursor: pointer;
  font-size: 15px;
  white-space: nowrap;
}

.search-btn:hover {
  background: #359f6e;
}

.clear-btn {
  padding: 10px 16px;
  background: #e74c3c;
  color: white;
  border: none;
  border-radius: 8px;
  cursor: pointer;
  font-size: 14px;
  white-space: nowrap;
}

.clear-btn:hover {
  background: #c0392b;
}

.search-info {
  text-align: center;
  padding: 8px 0;
  color: #555;
  font-size: 14px;
}

.filter {
  display: flex;
  gap: 15px;
  justify-content: center;
  padding: 10px 0;
  flex-wrap: wrap;
}

.filter select {
  padding: 8px 16px;
  border-radius: 6px;
  border: 1px solid #ddd;
  font-size: 14px;
  background: white;
}

.movie-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(200px, 1fr));
  gap: 20px;
  padding: 20px 0;
}

.movie-card {
  border: 1px solid #ddd;
  border-radius: 8px;
  padding: 10px;
  cursor: pointer;
  transition: transform 0.2s;
  background: white;
}

.movie-card:hover {
  transform: scale(1.05);
  box-shadow: 0 4px 12px rgba(0,0,0,0.15);
}

.movie-card img {
  width: 100%;
  height: 280px;
  object-fit: cover;
  border-radius: 4px;
}

.movie-card h3 {
  margin: 10px 0 5px;
  font-size: 16px;
}

.movie-card p {
  margin: 3px 0;
  color: #666;
  font-size: 14px;
}

.categories {
  display: flex;
  flex-wrap: wrap;
  gap: 5px;
  margin: 5px 0;
}

.category-tag {
  background: #42b883;
  color: white;
  padding: 2px 10px;
  border-radius: 12px;
  font-size: 12px;
}

.empty-state {
  text-align: center;
  padding: 60px 20px;
  color: #999;
}

.empty-state .clear-btn {
  margin-top: 10px;
}

/* ⭐ 热门电影排行榜样式 */
.hot-list {
  background: white;
  border-radius: 12px;
  padding: 20px;
  box-shadow: 0 2px 8px rgba(0,0,0,0.06);
  position: sticky;
  top: 20px;
}

.hot-list h3 {
  margin: 0 0 16px 0;
  color: #2c3e50;
  font-size: 18px;
  border-bottom: 2px solid #f1f3f5;
  padding-bottom: 10px;
}

.hot-empty {
  text-align: center;
  color: #999;
  padding: 20px 0;
  font-size: 14px;
}

.hot-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 8px 0;
  border-bottom: 1px solid #f8f9fa;
  cursor: pointer;
  transition: all 0.2s;
}

.hot-item:hover {
  background: #f8f9fa;
  margin: 0 -10px;
  padding: 8px 10px;
  border-radius: 6px;
}

.hot-item:last-child {
  border-bottom: none;
}

/* ⭐ 排名样式 */
.rank {
  width: 24px;
  font-weight: 700;
  font-size: 14px;
  text-align: center;
  flex-shrink: 0;
}

/* ⭐ 前三名金色 */
.rank-gold { color: #f39c12 !important; }

/* ⭐ 第4、5名灰色 */
.rank-normal { color: #adb5bd !important; }

.hot-title {
  flex: 1;
  font-size: 14px;
  color: #2c3e50;
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

.hot-count {
  font-size: 12px;
  color: #e74c3c;
  flex-shrink: 0;
}

/* ========== 响应式 ========== */
@media (max-width: 768px) {
  .home-container {
    flex-direction: column;
    padding: 0 12px;
  }

  .sidebar {
    width: 100%;
    padding-top: 0;
  }

  .hot-list {
    position: static;
  }

  .movie-grid {
    grid-template-columns: repeat(auto-fill, minmax(150px, 1fr));
    gap: 12px;
  }

  .movie-card img {
    height: 200px;
  }
}

@media (max-width: 480px) {
  .movie-grid {
    grid-template-columns: repeat(2, 1fr);
  }

  .search-bar {
    flex-wrap: wrap;
  }

  .search-btn, .clear-btn {
    flex: 1;
    text-align: center;
  }
}
</style>