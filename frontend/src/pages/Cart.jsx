import { useCart } from '../context/CartContext'
import api from '../api/axios'
import { useNavigate, Link } from 'react-router-dom'
import { FiTrash2, FiXCircle } from 'react-icons/fi'

export default function Cart() {
  const { items, loading, removeFromCart, clearCart } = useCart()
  const navigate = useNavigate()

  const handleCreateOrder = async () => {
    try {
      const { data } = await api.post('/orders')
      await clearCart()
      alert(`Заказ #${data.id} оформлен! Перейдите к оплате.`)
      navigate('/')
    } catch {
      alert('Ошибка при оформлении заказа')
    }
  }

  if (loading) return <div className="text-center text-neutral-400 py-20">Загрузка...</div>

  const total = items.reduce((sum, item) => sum + item.price * item.quantity, 0)

  return (
    <div className="max-w-2xl mx-auto px-4 py-12">
      <div className="flex items-center justify-between mb-8">
        <h2 className="text-3xl font-semibold">Корзина</h2>
        <div className="flex gap-4">
          <Link to="/products" className="text-neutral-400 hover:text-white transition">
            ← Назад
          </Link>
          {items.length > 0 && (
            <button onClick={() => clearCart()} className="text-neutral-400 hover:text-red-400 transition flex items-center gap-1">
              <FiXCircle size={18} /> Очистить
            </button>
          )}
        </div>
      </div>

      {items.length === 0 ? (
        <p className="text-neutral-500">Корзина пуста</p>
      ) : (
        <div className="space-y-4">
          {items.map(item => (
            <div key={item.productId} className="glass-card p-4 flex justify-between items-center">
              <div>
                <h4 className="font-semibold text-white">{item.productName}</h4>
                <p className="text-neutral-400 text-sm">
                  {item.size && `Размер: ${item.size} | `}{item.quantity} × {item.price} ₽
                </p>
              </div>
              <button
                onClick={() => removeFromCart(item.productId)}
                className="text-neutral-500 hover:text-white transition"
              >
                <FiTrash2 size={18} />
              </button>
            </div>
          ))}

          <div className="flex justify-between items-center pt-4 border-t border-white/10">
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
