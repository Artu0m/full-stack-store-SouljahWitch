#!/bin/bash
mkdir -p src/components src/pages src/api src/context

# index.css
cat > src/index.css << 'EOF'
@tailwind base;
@tailwind components;
@tailwind utilities;

body {
  background: #0f0f1a;
  color: #ffffff;
  font-family: 'Inter', system-ui, sans-serif;
  min-height: 100vh;
  overflow-x: hidden;
}

.glass {
  background: rgba(255, 255, 255, 0.05);
  backdrop-filter: blur(16px);
  -webkit-backdrop-filter: blur(16px);
  border: 1px solid rgba(255, 255, 255, 0.1);
  border-radius: 24px;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.3);
}

.glass-card {
  background: rgba(20, 20, 40, 0.5);
  backdrop-filter: blur(20px);
  -webkit-backdrop-filter: blur(20px);
  border: 1px solid rgba(255, 255, 255, 0.08);
  border-radius: 20px;
  transition: all 0.3s ease;
}

.glass-card:hover {
  border-color: rgba(0, 255, 255, 0.3);
  box-shadow: 0 0 20px rgba(0, 255, 255, 0.15);
}

.neon-text {
  background: linear-gradient(135deg, #00ffff, #ff00ff);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.neon-btn {
  background: linear-gradient(135deg, #00ffff20, #ff00ff20);
  border: 1px solid rgba(0, 255, 255, 0.4);
  color: #00ffff;
  padding: 0.5rem 1.5rem;
  border-radius: 9999px;
  font-weight: 500;
  transition: all 0.3s ease;
}

.neon-btn:hover {
  background: rgba(0, 255, 255, 0.15);
  box-shadow: 0 0 25px rgba(0, 255, 255, 0.3);
}
EOF

# App.jsx
cat > src/App.jsx << 'EOF'
import { Routes, Route } from 'react-router-dom'
import Navbar from './components/Navbar'
import Home from './pages/Home'
import Products from './pages/Products'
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
          <main className="container mx-auto px-4 py-8">
            <Routes>
              <Route path="/" element={<Home />} />
              <Route path="/products" element={<Products />} />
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

# Navbar.jsx
cat > src/components/Navbar.jsx << 'EOF'
import { Link, useNavigate } from 'react-router-dom'
import { useAuth } from '../context/AuthContext'
import { useCart } from '../context/CartContext'

export default function Navbar() {
  const { user, logout } = useAuth()
  const { items } = useCart()
  const navigate = useNavigate()

  const handleLogout = () => {
    logout()
    navigate('/')
  }

  return (
    <nav className="glass sticky top-4 z-50 mx-4 my-4 px-6 py-3 flex items-center justify-between">
      <Link to="/" className="text-2xl font-bold neon-text">
        SouljahWitch
      </Link>
      <div className="flex gap-6 items-center">
        <Link to="/products" className="text-white/80 hover:text-cyan-300 transition">Товары</Link>
        {user ? (
          <>
            <Link to="/cart" className="text-white/80 hover:text-cyan-300 transition">
              Корзина ({items.length})
            </Link>
            {user.role === 'ADMIN' && (
              <Link to="/admin" className="text-white/80 hover:text-cyan-300 transition">Админ</Link>
            )}
            <button onClick={handleLogout} className="text-white/60 hover:text-red-400 transition">
              Выйти
            </button>
          </>
        ) : (
          <Link to="/login" className="neon-btn">
            Войти
          </Link>
        )}
      </div>
    </nav>
  )
}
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

# Home.jsx
cat > src/pages/Home.jsx << 'EOF'
import { Link } from 'react-router-dom'

export default function Home() {
  return (
    <div className="flex flex-col items-center justify-center min-h-[80vh] text-center">
      <h1 className="text-5xl font-bold neon-text mb-6">
        SouljahWitch
      </h1>
      <p className="text-xl text-white/60 mb-8 max-w-xl">
        Магазин уличной одежды с душой. Стекло, неон, стиль.
      </p>
      <Link to="/products" className="neon-btn text-lg">
        Смотреть товары
      </Link>
    </div>
  )
}
EOF

# Products.jsx
cat > src/pages/Products.jsx << 'EOF'
import { useState, useEffect } from 'react'
import api from '../api/axios'
import { useCart } from '../context/CartContext'
import { useAuth } from '../context/AuthContext'

export default function Products() {
  const [products, setProducts] = useState([])
  const { addToCart } = useCart()
  const { user } = useAuth()

  useEffect(() => {
    api.get('/products').then(res => setProducts(res.data))
  }, [])

  return (
    <div>
      <h2 className="text-3xl font-bold mb-8 neon-text">Товары</h2>
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
        {products.map(product => (
          <div key={product.id} className="glass-card p-4 flex flex-col">
            <div className="h-40 bg-white/5 rounded-xl mb-4 flex items-center justify-center text-white/30">
              {product.imageUrl ? (
                <img src={product.imageUrl} alt={product.name} className="h-full w-full object-cover rounded-xl" />
              ) : (
                <span className="text-4xl">👕</span>
              )}
            </div>
            <h3 className="text-xl font-semibold">{product.name}</h3>
            <p className="text-white/60 text-sm mt-1">{product.description}</p>
            <div className="flex justify-between items-center mt-4">
              <span className="text-cyan-400 font-bold text-lg">{product.price} ₽</span>
              {user && (
                <button
                  onClick={() => addToCart(product.id)}
                  className="bg-cyan-500/20 hover:bg-cyan-500/40 border border-cyan-400/40 text-cyan-300 px-3 py-1 rounded-full text-sm transition"
                >
                  В корзину
                </button>
              )}
            </div>
          </div>
        ))}
      </div>
    </div>
  )
}
EOF

# Cart.jsx
cat > src/pages/Cart.jsx << 'EOF'
import { useCart } from '../context/CartContext'
import api from '../api/axios'
import { useNavigate } from 'react-router-dom'

export default function Cart() {
  const { items, loading, removeFromCart, clearCart, fetchCart } = useCart()
  const navigate = useNavigate()

  const handleCreateOrder = async () => {
    try {
      await api.post('/orders')
      await clearCart()
      navigate('/')
      alert('Заказ оформлен!')
    } catch (err) {
      alert('Ошибка при оформлении заказа')
    }
  }

  if (loading) return <div className="text-white/60">Загрузка...</div>

  const total = items.reduce((sum, item) => sum + item.product.price * item.quantity, 0)

  return (
    <div>
      <h2 className="text-3xl font-bold mb-8 neon-text">Корзина</h2>
      {items.length === 0 ? (
        <p className="text-white/60">Корзина пуста</p>
      ) : (
        <div className="space-y-4">
          {items.map(item => (
            <div key={item.product.id} className="glass-card p-4 flex justify-between items-center">
              <div>
                <h4 className="font-semibold">{item.product.name}</h4>
                <p className="text-white/60 text-sm">
                  {item.quantity} × {item.product.price} ₽
                </p>
              </div>
              <button
                onClick={() => removeFromCart(item.product.id)}
                className="text-red-400 hover:text-red-300 text-sm"
              >
                Удалить
              </button>
            </div>
          ))}
          <div className="flex justify-between items-center mt-6">
            <span className="text-xl font-bold neon-text">Итого: {total} ₽</span>
            <button onClick={handleCreateOrder} className="neon-btn">
              Оформить заказ
            </button>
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
      if (isRegister) {
        await register(email, password)
      } else {
        await login(email, password)
      }
      navigate('/products')
    } catch (err) {
      alert('Ошибка: ' + (err.response?.data?.message || 'Неверные данные'))
    }
  }

  return (
    <div className="max-w-md mx-auto mt-20 glass-card p-8">
      <h2 className="text-2xl font-bold neon-text mb-6">
        {isRegister ? 'Регистрация' : 'Вход'}
      </h2>
      <form onSubmit={handleSubmit} className="space-y-4">
        <input
          type="email"
          placeholder="Email"
          value={email}
          onChange={e => setEmail(e.target.value)}
          className="w-full bg-white/5 border border-white/10 rounded-lg px-4 py-2 text-white placeholder-white/40 focus:outline-none focus:border-cyan-400"
          required
        />
        <input
          type="password"
          placeholder="Пароль"
          value={password}
          onChange={e => setPassword(e.target.value)}
          className="w-full bg-white/5 border border-white/10 rounded-lg px-4 py-2 text-white placeholder-white/40 focus:outline-none focus:border-cyan-400"
          required
        />
        <button type="submit" className="neon-btn w-full">
          {isRegister ? 'Зарегистрироваться' : 'Войти'}
        </button>
      </form>
      <p className="text-white/60 text-sm mt-4 text-center">
        {isRegister ? 'Уже есть аккаунт?' : 'Нет аккаунта?'}{' '}
        <button
          onClick={() => setIsRegister(!isRegister)}
          className="text-cyan-400 hover:underline"
        >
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

export default function Admin() {
  const { user } = useAuth()
  const [products, setProducts] = useState([])
  const [name, setName] = useState('')
  const [description, setDescription] = useState('')
  const [price, setPrice] = useState('')

  const fetchProducts = () => {
    api.get('/products').then(res => setProducts(res.data))
  }

  useEffect(() => {
    fetchProducts()
  }, [])

  const handleAdd = async (e) => {
    e.preventDefault()
    try {
      await api.post('/admin/products', { name, description, price: Number(price) })
      setName('')
      setDescription('')
      setPrice('')
      fetchProducts()
    } catch (err) {
      alert('Ошибка при добавлении товара')
    }
  }

  const handleDelete = async (id) => {
    await api.delete(`/admin/products/${id}`)
    fetchProducts()
  }

  if (!user || user.role !== 'ADMIN') {
    return <p className="text-white/60">Доступ запрещён</p>
  }

  return (
    <div>
      <h2 className="text-3xl font-bold neon-text mb-8">Админ-панель</h2>
      <form onSubmit={handleAdd} className="glass-card p-6 mb-8 space-y-4 max-w-md">
        <input
          type="text"
          placeholder="Название"
          value={name}
          onChange={e => setName(e.target.value)}
          className="w-full bg-white/5 border border-white/10 rounded-lg px-4 py-2 text-white placeholder-white/40 focus:outline-none focus:border-cyan-400"
          required
        />
        <input
          type="text"
          placeholder="Описание"
          value={description}
          onChange={e => setDescription(e.target.value)}
          className="w-full bg-white/5 border border-white/10 rounded-lg px-4 py-2 text-white placeholder-white/40 focus:outline-none focus:border-cyan-400"
        />
        <input
          type="number"
          placeholder="Цена"
          value={price}
          onChange={e => setPrice(e.target.value)}
          className="w-full bg-white/5 border border-white/10 rounded-lg px-4 py-2 text-white placeholder-white/40 focus:outline-none focus:border-cyan-400"
          required
        />
        <button type="submit" className="neon-btn">Добавить товар</button>
      </form>

      <div className="space-y-3">
        {products.map(p => (
          <div key={p.id} className="glass-card p-4 flex justify-between items-center">
            <div>
              <h4 className="font-semibold">{p.name}</h4>
              <p className="text-white/60 text-sm">{p.price} ₽</p>
            </div>
            <button
              onClick={() => handleDelete(p.id)}
              className="text-red-400 hover:text-red-300 text-sm"
            >
              Удалить
            </button>
          </div>
        ))}
      </div>
    </div>
  )
}
EOF

echo "✅ Все файлы созданы!"
