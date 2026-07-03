import { createRouter, createWebHistory } from 'vue-router'
import Home from '../views/Home.vue'
import Login from '../views/Login.vue'
import Register from '../views/Register.vue'
import Favorites from '../views/Favorites.vue'
import MovieDetail from '../views/MovieDetail.vue'
import Admin from '../views/Admin.vue'
import AdminMovie from '../views/AdminMovie.vue'

const routes = [
  { path: '/', name: 'Home', component: Home },
  { path: '/login', name: 'Login', component: Login },
  { path: '/register', name: 'Register', component: Register },
  { path: '/favorites', name: 'Favorites', component: Favorites },
  { path: '/movie/:id', name: 'MovieDetail', component: MovieDetail },
  { path: '/admin', name: 'Admin', component: Admin },
  { path: '/admin/movie', name: 'AdminMovie', component: AdminMovie }
]

const router = createRouter({
  history: createWebHistory(),
  routes
})

export default router