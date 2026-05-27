import { useState, useEffect } from 'react'
import { Link } from 'react-router-dom'
import { motion } from 'framer-motion'
import api from '../api/axios'
import { useCart } from '../context/CartContext'
import { useAuth } from '../context/AuthContext'

const container = {
  hidden: { opacity: 0 },
  show: { opacity: 1, transition: { staggerChildren: 0.08 } }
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
        <motion.div variants={container} initial="hidden" animate="show"
          className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
          {products.map(product => (
            <motion.div key={product.id} variants={item} className="glass-card p-3">
              <Link to={`/product/${product.id}`} className="image-wrap flex items-center justify-center">
                {product.imageUrl ? (
                  <img src={product.imageUrl} alt={product.name} />
                ) : (
                  <span className="text-6xl text-neutral-600">🖤</span>
                )}
              </Link>
              <div className="p-3 flex flex-col gap-2">
                <Link to={`/product/${product.id}`} className="text-lg font-semibold text-white/90 hover:text-white transition">
                  {product.name}
                </Link>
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
