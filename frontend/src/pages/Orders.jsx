import { useState, useEffect } from 'react'
import api from '../api/axios'
import { Link } from 'react-router-dom'

export default function Orders() {
  const [orders, setOrders] = useState([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    api.get('/orders/my')
      .then(res => setOrders(res.data))
      .catch(() => alert('Ошибка загрузки заказов'))
      .finally(() => setLoading(false))
  }, [])

  if (loading) return <div className="text-center text-neutral-400 py-20">Загрузка...</div>

  return (
    <div className="max-w-2xl mx-auto px-4 py-12">
      <h2 className="text-3xl font-semibold mb-8">Мои заказы</h2>
      {orders.length === 0 ? (
        <p className="text-neutral-500">У вас пока нет заказов.</p>
      ) : (
        <div className="space-y-4">
          {orders.map(order => (
            <div key={order.id} className="glass-card p-4 flex justify-between items-center">
              <div>
                <h4 className="font-semibold text-white">Заказ #{order.id}</h4>
                <p className="text-neutral-400 text-sm">Статус: {order.status}</p>
              </div>
              <Link to={`/payment?orderId=${order.id}`} className="btn text-xs px-4 py-2">
                {order.status === 'PENDING' ? 'Оплатить' : 'Детали'}
              </Link>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}