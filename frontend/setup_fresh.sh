#!/bin/bash
mkdir -p src/api src/components src/pages src/context

# index.css
cat > src/index.css << 'EOF'
@tailwind base;
@tailwind components;
@tailwind utilities;

@layer base {
  body {
    background: #0a0a0a;
    color: #ffffff;
    font-family: 'Inter', system-ui, -apple-system, sans-serif;
    min-height: 100vh;
    overflow-x: hidden;
    -webkit-font-smoothing: antialiased;
    -moz-osx-font-smoothing: grayscale;
  }
}

.glass {
  background: rgba(20, 20, 20, 0.5);
  backdrop-filter: blur(24px) saturate(180%);
  -webkit-backdrop-filter: blur(24px) saturate(180%);
  border: 1px solid rgba(255, 255, 255, 0.06);
}

.glass-card {
  background: rgba(20, 20, 20, 0.4);
  backdrop-filter: blur(16px);
  -webkit-backdrop-filter: blur(16px);
  border: 1px solid rgba(255, 255, 255, 0.05);
  border-radius: 1.5rem;
  transition: all 0.4s cubic-bezier(0.2, 0.8, 0.2, 1);
  overflow: hidden;
}

.glass-card:hover {
  background: rgba(28, 28, 28, 0.6);
  border-color: rgba(255, 255, 255, 0.15);
  transform: translateY(-4px);
  box-shadow: 0 25px 40px -15px rgba(0, 0, 0, 0.6);
}

.image-wrap {
  overflow: hidden;
  border-radius: 1.25rem;
  aspect-ratio: 3 / 4;
  background: rgba(30, 30, 30, 0.5);
}

.image-wrap img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  transition: transform 0.6s cubic-bezier(0.2, 0.8, 0.2, 1);
}

.glass-card:hover .image-wrap img {
  transform: scale(1.04);
}

.btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: 0.5rem;
  padding: 0.6rem 1.8rem;
  border-radius: 2.5rem;
  font-weight: 500;
  font-size: 0.8rem;
  letter-spacing: 0.05em;
  text-transform: uppercase;
  transition: all 0.3s ease;
  border: 1px solid rgba(255, 255, 255, 0.2);
  background: transparent;
  color: #fff;
  cursor: pointer;
}

.btn:hover {
  background: rgba(255, 255, 255, 0.06);
  border-color: rgba(255, 255, 255, 0.4);
}

.input-field {
  width: 100%;
  background: rgba(255, 255, 255, 0.04);
  border: 1px solid rgba(255, 255, 255, 0.08);
  border-radius: 0.75rem;
  padding: 0.8rem 1rem;
  color: #fff;
  outline: none;
  transition: border-color 0.2s;
}

.input-field::placeholder {
  color: rgba(255, 255, 255, 0.25);
}

.input-field:focus {
  border-color: rgba(255, 255, 255, 0.3);
}
EOF

# main.jsx
cat > src/main.jsx << 'EOF'
import React from 'react'
import ReactDOM from 'react-dom/client'
import App from './App'
import './index.css'
import { BrowserRouter } from 'react-router-dom'

ReactDOM.createRoot(document.getElementById('root')).render(
  <BrowserRouter>
    <App />
  </BrowserRouter>
)
EOF

# App.jsx
cat > src/App.jsx << 'EOF'
import { Routes, Route } from 'react-router-dom'
import Navbar from './components/Navbar'
import Home from './pages/Home'
import Cart from './pages/Cart'
import Login from './pages/Login'
import Admin from './pages/Admin'
import { AuthProvider } from './context/AuthContext'
import { CartProvider } from './context/CartContext'

export default function App() {
  return (
    <AuthProvider>
      <CartProvider>
        <div className="min-h-screen">
          <Navbar />
          <main>
            <Routes>
              <Route path="/" element={<Home />} />
              <Route path="/cart" element={<Cart />} />
              <Route path="/login" element={<Login />} />
              <Route path="/admin" element={<Admin />} />
            </Routes>
          </main>
        </div>
      </CartProvider>
    </AuthProvider>
  )
}
EOF

# axios.js
cat > src/api/axios.js << 'EOF'
import axios from 'axios'

const api = axios.create({
  baseURL: '/api',
  headers: { 'Content-Type': 'application/json' }
})

api.interceptors.request.use(config => {
  const token = localStorage.getItem('token')
  if (token) config.headers.Authorization = `Bearer ${token}`
  return config
})

export default api
EOF

# AuthContext.jsx
cat > src/context/AuthContext.jsx << 'EOF'
import { createContext, useState, useContext, useEffect } from 'react'
import api from '../api/axios'

const AuthContext = createContext()

export function AuthProvider({ children }) {
  const [user, setUser] = useState(null)
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    const token = localStorage.getItem('token')
    if (token) {
      api.get('/auth/me')
        .then(res => setUser(res.data))
        .catch(() => localStorage.removeItem('token'))
        .finally(() => setLoading(false))
    } else {
      setLoading(false)
    }
  }, [])

  const login = async (email, password) => {
    const res = await api.post('/auth/login', { email, password })
    localStorage.setItem('token', res.data.token)
    setUser(res.data.user)
    return res.data
  }

  const register = async (email, password) => {
    const res = await api.post('/auth/register', { email, password })
    localStorage.setItem('token', res.data.token)
    setUser(res.data.user)
    return res.data
  }

  const logout = () => {
    localStorage.removeItem('token')
    setUser(null)
  }

  return (
    <AuthContext.Provider value={{ user, login, register, logout, loading }}>
      {children}
    </AuthContext.Provider>
  )
}

export const useAuth = () => useContext(AuthContext)
EOF

# CartContext.jsx
cat > src/context/CartContext.jsx << 'EOF'
import { createContext, useState, useContext, useEffect, useCallback } from 'react'
import api from '../api/axios'
import { useAuth } from './AuthContext'

const CartContext = createContext()

export function CartProvider({ children }) {
  const [items, setItems] = useState([])
  const [loading, setLoading] = useState(false)
  const { user } = useAuth()

  const fetchCart = useCallback(async () => {
    if (!user) return
    try {
      setLoading(true)
      const res = await api.get('/cart')
      setItems(res.data.items || [])
    } catch (err) {
      console.error('Cart fetch error', err)
    } finally {
      setLoading(false)
    }
  }, [user])

  useEffect(() => {
    fetchCart()
  }, [fetchCart])

  const addToCart = async (productId, quantity = 1) => {
    await api.post('/cart/add', { productId, quantity })
    await fetchCart()
  }

  const removeFromCart = async (productId) => {
    await api.delete(`/cart/remove/${productId}`)
    await fetchCart()
  }

  const clearCart = async () => {
    await api.delete('/cart/clear')
    setItems([])
  }

  return (
    <CartContext.Provider value={{ items, loading, addToCart, removeFromCart, clearCart, fetchCart }}>
      {children}
    </CartContext.Provider>
  )
}

export const useCart = () => useContext(CartContext)
EOF

# Navbar.jsx
cat > src/components/Navbar.jsx << 'EOF'
import { Link, useNavigate } from 'react-router-dom'
import { useAuth } from '../context/AuthContext'
import { useCart } from '../context/CartContext'
import { FiShoppingCart, FiUser, FiLogOut } from 'react-icons/fi'

export default function Navbar() {
  const { user, logout } = useAuth()
  const { items } = useCart()
  const navigate = useNavigate()

  return (
    <nav className="glass sticky top-0 z-50 w-full px-6 py-4 flex items-center justify-between">
      <Link to="/" className="text-lg font-bold tracking-[0.2em] text-white/90 hover:text-white transition">
        SW
      </Link>
      <div className="flex gap-6 items-center text-sm text-neutral-400">
        {user ? (
          <>
            <Link to="/cart" className="hover:text-white transition relative">
              <FiShoppingCart size={18} />
              {items.length > 0 && (
                <span className="absolute -top-2 -right-3 bg-white text-black text-[10px] w-5 h-5 flex items-center justify-center rounded-full font-bold">
                  {items.length}
                </span>
              )}
            </Link>
            {user.role === 'ADMIN' && (
              <Link to="/admin" className="hover:text-white transition">
                <FiUser size={18} />
              </Link>
            )}
            <button
              onClick={() => { logout(); navigate('/') }}
              className="hover:text-white transition flex items-center gap-1"
            >
              <FiLogOut size={18} />
              <span className="hidden sm:inline">Выйти</span>
            </button>
          </>
        ) : (
          <Link to="/login" className="btn text-xs px-4 py-1.5">
            Войти
          </Link>
        )}
      </div>
    </nav>
  )
}
EOF

# Home.jsx
cat > src/pages/Home.jsx << 'EOF'
import { useState, useEffect } from 'react'
import { motion } from 'framer-motion'
import api from '../api/axios'
import { useCart } from '../context/CartContext'
import { useAuth } from '../context/AuthContext'

const container = {
  hidden: { opacity: 0 },
  show: {
    opacity: 1,
    transition: { staggerChildren: 0.08 }
  }
}

const item = {
  hidden: { opacity: 0, y: 20 },
  show: { opacity: 1, y: 0, transition: { duration: 0.5, ease: 'easeOut' } }
}

export default function Home() {
  const [products, setProducts] = useState([])
  const { addToCart } = useCart()
  const { user } = useAuth()

  useEffect(() => {
    api.get('/products').then(res => setProducts(res.data))
  }, [])

  return (
    <div className="max-w-7xl mx-auto px-4 py-8">
      {products.length === 0 ? (
        <div className="flex flex-col items-center justify-center min-h-[60vh] text-neutral-500">
          <p className="text-xl">Нет товаров</p>
          {user?.role === 'ADMIN' && (
            <p className="text-sm mt-2">Добавьте первый товар в админ-панели.</p>
          )}
        </div>
      ) : (
        <motion.div
          variants={container}
          initial="hidden"
          animate="show"
          className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6"
        >
          {products.map(product => (
            <motion.div key={product.id} variants={item} className="glass-card p-3">
              <div className="image-wrap flex items-center justify-center">
                {product.imageUrl ? (
                  <img src={product.imageUrl} alt={product.name} />
                ) : (
                  <span className="text-6xl text-neutral-600">🖤</span>
                )}
              </div>
              <div className="p-3 flex flex-col gap-2">
                <h3 className="text-lg font-semibold text-white/90">{product.name}</h3>
                <p className="text-neutral-500 text-sm line-clamp-2">{product.description}</p>
                <div className="flex justify-between items-center mt-2">
                  <span className="text-white font-bold text-xl">{product.price} ₽</span>
                  {user && (
                    <button onClick={() => addToCart(product.id)} className="btn text-xs px-5 py-2">
                      В корзину
                    </button>
                  )}
                </div>
              </div>
            </motion.div>
          ))}
        </motion.div>
      )}
    </div>
  )
}
EOF

# Cart.jsx
cat > src/pages/Cart.jsx << 'EOF'
import { useCart } from '../context/CartContext'
import api from '../api/axios'
import { useNavigate } from 'react-router-dom'
import { FiTrash2 } from 'react-icons/fi'

export default function Cart() {
  const { items, loading, removeFromCart, clearCart } = useCart()
  const navigate = useNavigate()

  const handleCreateOrder = async () => {
    try {
      await api.post('/orders')
      await clearCart()
      navigate('/')
    } catch {
      alert('Ошибка при оформлении заказа')
    }
  }

  if (loading) return <div className="text-center text-neutral-400 py-20">Загрузка...</div>

  const total = items.reduce((sum, i) => sum + i.product.price * i.quantity, 0)

  return (
    <div className="max-w-2xl mx-auto px-4 py-12">
      <h2 className="text-3xl font-semibold mb-8">Корзина</h2>
      {items.length === 0 ? (
        <p className="text-neutral-500">Корзина пуста</p>
      ) : (
        <div className="space-y-4">
          {items.map(item => (
            <div key={item.product.id} className="glass-card p-4 flex justify-between items-center">
              <div>
                <h4 className="font-semibold text-white">{item.product.name}</h4>
                <p className="text-neutral-400 text-sm">{item.quantity} × {item.product.price} ₽</p>
              </div>
              <button onClick={() => removeFromCart(item.product.id)} className="text-neutral-500 hover:text-white transition">
                <FiTrash2 size={18} />
              </button>
            </div>
          ))}
          <div className="flex justify-between items-center pt-4 border-t border-white/10">
            <span className="text-xl font-bold text-white">Итого: {total} ₽</span>
            <button onClick={handleCreateOrder} className="btn">Оформить заказ</button>
          </div>
        </div>
      )}
    </div>
  )
}
EOF

# Login.jsx
cat > src/pages/Login.jsx << 'EOF'
import { useState } from 'react'
import { useAuth } from '../context/AuthContext'
import { useNavigate } from 'react-router-dom'

export default function Login() {
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [isRegister, setIsRegister] = useState(false)
  const { login, register } = useAuth()
  const navigate = useNavigate()

  const handleSubmit = async (e) => {
    e.preventDefault()
    try {
      if (isRegister) await register(email, password)
      else await login(email, password)
      navigate('/')
    } catch (err) {
      alert('Ошибка: ' + (err.response?.data?.message || 'Неверные данные'))
    }
  }

  return (
    <div className="max-w-md mx-auto mt-20 glass-card p-8">
      <h2 className="text-2xl font-semibold mb-6 text-white">
        {isRegister ? 'Регистрация' : 'Вход'}
      </h2>
      <form onSubmit={handleSubmit} className="space-y-4">
        <input type="email" placeholder="Email" value={email} onChange={e => setEmail(e.target.value)} className="input-field" required />
        <input type="password" placeholder="Пароль" value={password} onChange={e => setPassword(e.target.value)} className="input-field" required />
        <button type="submit" className="btn w-full">
          {isRegister ? 'Зарегистрироваться' : 'Войти'}
        </button>
      </form>
      <p className="text-neutral-500 text-sm mt-4 text-center">
        {isRegister ? 'Уже есть аккаунт?' : 'Нет аккаунта?'}{' '}
        <button onClick={() => setIsRegister(!isRegister)} className="text-white hover:underline">
          {isRegister ? 'Войти' : 'Зарегистрироваться'}
        </button>
      </p>
    </div>
  )
}
EOF

# Admin.jsx
cat > src/pages/Admin.jsx << 'EOF'
import { useState, useEffect } from 'react'
import api from '../api/axios'
import { useAuth } from '../context/AuthContext'
import { FiTrash2 } from 'react-icons/fi'

export default function Admin() {
  const { user } = useAuth()
  const [products, setProducts] = useState([])
  const [name, setName] = useState('')
  const [description, setDescription] = useState('')
  const [price, setPrice] = useState('')

  const fetchProducts = () => api.get('/products').then(res => setProducts(res.data))

  useEffect(() => { fetchProducts() }, [])

  const handleAdd = async (e) => {
    e.preventDefault()
    try {
      await api.post('/admin/products', { name, description, price: Number(price) })
      setName(''); setDescription(''); setPrice('')
      fetchProducts()
    } catch { alert('Ошибка при добавлении товара') }
  }

  const handleDelete = async (id) => {
    await api.delete(`/admin/products/${id}`)
    fetchProducts()
  }

  if (!user || user.role !== 'ADMIN') return <p className="text-neutral-400 text-center py-20">Доступ запрещён</p>

  return (
    <div className="max-w-2xl mx-auto px-4 py-12">
      <h2 className="text-3xl font-semibold mb-8">Админ-панель</h2>
      <form onSubmit={handleAdd} className="glass-card p-6 mb-10 space-y-4">
        <input type="text" placeholder="Название" value={name} onChange={e => setName(e.target.value)} className="input-field" required />
        <input type="text" placeholder="Описание" value={description} onChange={e => setDescription(e.target.value)} className="input-field" />
        <input type="number" placeholder="Цена" value={price} onChange={e => setPrice(e.target.value)} className="input-field" required />
        <button type="submit" className="btn">Добавить товар</button>
      </form>

      <div className="space-y-3">
        {products.map(p => (
          <div key={p.id} className="glass-card p-4 flex justify-between items-center">
            <div>
              <h4 className="font-semibold text-white">{p.name}</h4>
              <p className="text-neutral-400 text-sm">{p.price} ₽</p>
            </div>
            <button onClick={() => handleDelete(p.id)} className="text-neutral-500 hover:text-white transition">
              <FiTrash2 size={18} />
            </button>
          </div>
        ))}
      </div>
    </div>
  )
}
EOF

echo "✅ Все файлы созданы успешно!"
