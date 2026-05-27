#!/bin/bash

# ---------------------------
# index.css
# ---------------------------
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
  border-radius: 20px;
  transition: border-color 0.3s ease, background 0.3s ease;
}

.glass-card:hover {
  background: rgba(28, 28, 28, 0.5);
  border-color: rgba(255, 255, 255, 0.1);
}

.btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  padding: 0.5rem 1.5rem;
  border-radius: 9999px;
  font-weight: 500;
  font-size: 0.875rem;
  transition: all 0.3s ease;
  border: 1px solid rgba(255, 255, 255, 0.15);
  background: transparent;
  color: #ffffff;
  cursor: pointer;
}

.btn:hover {
  background: rgba(255, 255, 255, 0.05);
  border-color: rgba(255, 255, 255, 0.3);
}

.input-field {
  width: 100%;
  background: rgba(255, 255, 255, 0.03);
  border: 1px solid rgba(255, 255, 255, 0.08);
  border-radius: 12px;
  padding: 0.75rem 1rem;
  color: #ffffff;
  outline: none;
  transition: border-color 0.2s;
}

.input-field::placeholder {
  color: rgba(255, 255, 255, 0.3);
}

.input-field:focus {
  border-color: rgba(255, 255, 255, 0.25);
}
EOF

# ---------------------------
# Navbar.jsx
# ---------------------------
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
    <nav className="glass sticky top-4 z-50 mx-4 my-4 px-6 py-3 flex items-center justify-between rounded-2xl">
      <Link to="/" className="text-xl font-semibold tracking-tight text-white">
        SouljahWitch
      </Link>
      <div className="flex gap-6 items-center text-sm text-neutral-400">
        <Link to="/products" className="hover:text-white transition">Товары</Link>
        {user ? (
          <>
            <Link to="/cart" className="hover:text-white transition">
              Корзина ({items.length})
            </Link>
            {user.role === 'ADMIN' && (
              <Link to="/admin" className="hover:text-white transition">Админ</Link>
            )}
            <button onClick={handleLogout} className="hover:text-white transition">
              Выйти
            </button>
          </>
        ) : (
          <Link to="/login" className="btn">
            Войти
          </Link>
        )}
      </div>
    </nav>
  )
}
EOF

# ---------------------------
# Home.jsx
# ---------------------------
cat > src/pages/Home.jsx << 'EOF'
import { Link } from 'react-router-dom'

export default function Home() {
  return (
    <div className="flex flex-col items-center justify-center min-h-[80vh] text-center">
      <h1 className="text-5xl font-bold tracking-tight text-white mb-6">
        SouljahWitch
      </h1>
      <p className="text-lg text-neutral-400 mb-8 max-w-xl">
        Магазин уличной одежды. Стекло. Стиль. Минимализм.
      </p>
      <Link to="/products" className="btn">
        Смотреть товары
      </Link>
    </div>
  )
}
EOF

# ---------------------------
# Products.jsx
# ---------------------------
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
      <h2 className="text-3xl font-bold mb-8 text-white">Товары</h2>
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
        {products.map(product => (
          <div key={product.id} className="glass-card p-4 flex flex-col">
            <div className="h-40 bg-neutral-800 rounded-xl mb-4 flex items-center justify-center text-neutral-600">
              {product.imageUrl ? (
                <img src={product.imageUrl} alt={product.name} className="h-full w-full object-cover rounded-xl" />
              ) : (
                <span className="text-4xl">👕</span>
              )}
            </div>
            <h3 className="text-xl font-semibold text-white">{product.name}</h3>
            <p className="text-neutral-500 text-sm mt-1">{product.description}</p>
            <div className="flex justify-between items-center mt-4">
              <span className="text-white font-bold text-lg">{product.price} ₽</span>
              {user && (
                <button
                  onClick={() => addToCart(product.id)}
                  className="btn text-xs px-4 py-1"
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

# ---------------------------
# Cart.jsx
# ---------------------------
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

  if (loading) return <div className="text-neutral-400">Загрузка...</div>

  const total = items.reduce((sum, item) => sum + item.product.price * item.quantity, 0)

  return (
    <div>
      <h2 className="text-3xl font-bold mb-8 text-white">Корзина</h2>
      {items.length === 0 ? (
        <p className="text-neutral-400">Корзина пуста</p>
      ) : (
        <div className="space-y-4">
          {items.map(item => (
            <div key={item.product.id} className="glass-card p-4 flex justify-between items-center">
              <div>
                <h4 className="font-semibold text-white">{item.product.name}</h4>
                <p className="text-neutral-400 text-sm">
                  {item.quantity} × {item.product.price} ₽
                </p>
              </div>
              <button
                onClick={() => removeFromCart(item.product.id)}
                className="text-neutral-500 hover:text-white text-sm transition"
              >
                Удалить
              </button>
            </div>
          ))}
          <div className="flex justify-between items-center mt-6">
            <span className="text-xl font-bold text-white">Итого: {total} ₽</span>
            <button onClick={handleCreateOrder} className="btn">
              Оформить заказ
            </button>
          </div>
        </div>
      )}
    </div>
  )
}
EOF

# ---------------------------
# Login.jsx
# ---------------------------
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
      <h2 className="text-2xl font-bold text-white mb-6">
        {isRegister ? 'Регистрация' : 'Вход'}
      </h2>
      <form onSubmit={handleSubmit} className="space-y-4">
        <input
          type="email"
          placeholder="Email"
          value={email}
          onChange={e => setEmail(e.target.value)}
          className="input-field"
          required
        />
        <input
          type="password"
          placeholder="Пароль"
          value={password}
          onChange={e => setPassword(e.target.value)}
          className="input-field"
          required
        />
        <button type="submit" className="btn w-full">
          {isRegister ? 'Зарегистрироваться' : 'Войти'}
        </button>
      </form>
      <p className="text-neutral-500 text-sm mt-4 text-center">
        {isRegister ? 'Уже есть аккаунт?' : 'Нет аккаунта?'}{' '}
        <button
          onClick={() => setIsRegister(!isRegister)}
          className="text-white hover:underline"
        >
          {isRegister ? 'Войти' : 'Зарегистрироваться'}
        </button>
      </p>
    </div>
  )
}
EOF

# ---------------------------
# Admin.jsx
# ---------------------------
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
    return <p className="text-neutral-400">Доступ запрещён</p>
  }

  return (
    <div>
      <h2 className="text-3xl font-bold text-white mb-8">Админ-панель</h2>
      <form onSubmit={handleAdd} className="glass-card p-6 mb-8 space-y-4 max-w-md">
        <input
          type="text"
          placeholder="Название"
          value={name}
          onChange={e => setName(e.target.value)}
          className="input-field"
          required
        />
        <input
          type="text"
          placeholder="Описание"
          value={description}
          onChange={e => setDescription(e.target.value)}
          className="input-field"
        />
        <input
          type="number"
          placeholder="Цена"
          value={price}
          onChange={e => setPrice(e.target.value)}
          className="input-field"
          required
        />
        <button type="submit" className="btn">Добавить товар</button>
      </form>

      <div className="space-y-3">
        {products.map(p => (
          <div key={p.id} className="glass-card p-4 flex justify-between items-center">
            <div>
              <h4 className="font-semibold text-white">{p.name}</h4>
              <p className="text-neutral-400 text-sm">{p.price} ₽</p>
            </div>
            <button
              onClick={() => handleDelete(p.id)}
              className="text-neutral-500 hover:text-white text-sm transition"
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

echo "✅ Все файлы обновлены (минималистичный стиль)!"
