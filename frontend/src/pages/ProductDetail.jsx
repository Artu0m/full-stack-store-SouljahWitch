import { useState, useEffect } from 'react'
import { useParams, Link } from 'react-router-dom'
import api from '../api/axios'
import { useCart } from '../context/CartContext'
import { useAuth } from '../context/AuthContext'

export default function ProductDetail() {
  const { id } = useParams()
  const [product, setProduct] = useState(null)
  const [selectedSize, setSelectedSize] = useState('')
  const { addToCart } = useCart()
  const { user } = useAuth()

  useEffect(() => {
    api.get(`/products/${id}`)
      .then(res => setProduct(res.data))
      .catch(() => alert('Товар не найден'))
  }, [id])

  if (!product) return <div className="text-center text-neutral-400 py-20">Загрузка...</div>

  const handleAdd = () => {
    if (user) {
      addToCart(product.id, 1, selectedSize || undefined)
    } else {
      alert('Войдите в аккаунт')
    }
  }

  const sizes = product.size ? product.size.split(',').map(s => s.trim()).filter(Boolean) : []

  return (
    <div className="max-w-7xl mx-auto px-4 py-8">
      <Link to="/products" className="text-neutral-400 hover:text-white transition mb-6 inline-block">← Назад</Link>
      <div className="grid md:grid-cols-2 gap-8">
        <div className="image-wrap bg-neutral-800/40 flex items-center justify-center rounded-2xl overflow-hidden" style={{ aspectRatio: '3/4' }}>
          {product.imageUrl ? (
            <img src={product.imageUrl} alt={product.name} className="w-full h-full object-cover" />
          ) : (
            <span className="text-9xl text-neutral-600">🖤</span>
          )}
        </div>
        <div className="flex flex-col gap-4">
          <h1 className="text-4xl font-bold text-white">{product.name}</h1>
          {sizes.length > 0 && (
            <p className="text-neutral-400">Доступные размеры: {sizes.join(', ')}</p>
          )}
          <p className="text-neutral-400 text-lg">{product.description}</p>
          <span className="text-3xl font-bold text-white">{product.price} ₽</span>
          
          {sizes.length > 0 && (
            <div className="mt-2">
              <label className="block text-sm text-neutral-400 mb-2">Выберите размер:</label>
              <div className="relative">
                <select 
                  value={selectedSize} 
                  onChange={e => setSelectedSize(e.target.value)}
                  className="w-full bg-neutral-800/80 border border-white/10 rounded-xl px-4 py-3 text-white appearance-none cursor-pointer 
                             focus:outline-none focus:border-white/30 transition hover:border-white/20"
                  style={{
                    backgroundImage: `url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' fill='white' viewBox='0 0 16 16'%3E%3Cpath d='M7.247 11.14 2.451 5.658C1.885 5.013 2.345 4 3.204 4h9.592a1 1 0 0 1 .753 1.659l-4.796 5.48a1 1 0 0 1-1.506 0z'/%3E%3C/svg%3E")`,
                    backgroundRepeat: 'no-repeat',
                    backgroundPosition: 'right 1rem center',
                    paddingRight: '2.5rem'
                  }}
                >
                  <option value="">-- Выберите --</option>
                  {sizes.map(s => (
                    <option key={s} value={s} className="bg-neutral-900">{s}</option>
                  ))}
                </select>
              </div>
            </div>
          )}

          {user && (
            <button onClick={handleAdd} className="btn text-lg px-8 py-3 w-fit mt-4">
              В корзину
            </button>
          )}
        </div>
      </div>
    </div>
  )
}
