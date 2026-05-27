import { useState, useEffect } from 'react'
import api from '../api/axios'
import { useAuth } from '../context/AuthContext'
import { FiTrash2 } from 'react-icons/fi'
import { useNavigate } from 'react-router-dom'

export default function Admin() {
  const { user } = useAuth()
  const navigate = useNavigate()
  const [tab, setTab] = useState('products')
  const [products, setProducts] = useState([])
  const [orders, setOrders] = useState([])
  const [users, setUsers] = useState([])
  const [name, setName] = useState('')
  const [description, setDescription] = useState('')
  const [price, setPrice] = useState('')
  const [imageUrl, setImageUrl] = useState('')
  const [size, setSize] = useState('')

  const fetchProducts = () => api.get('/products').then(res => setProducts(res.data))
  const fetchOrders = () => api.get('/orders').then(res => setOrders(res.data))
  const fetchUsers = () => api.get('/admin/users').then(res => setUsers(res.data))

  useEffect(() => {
    fetchProducts()
    fetchOrders()
    fetchUsers()
  }, [])

  const handleAddProduct = async (e) => {
    e.preventDefault()
    try {
      await api.post('/admin/products', { name, description, price: Number(price), imageUrl, size })
      setName(''); setDescription(''); setPrice(''); setImageUrl(''); setSize('')
      fetchProducts()
    } catch { alert('Ошибка при добавлении товара') }
  }

  const handleDeleteProduct = async (id) => {
    await api.delete(`/admin/products/${id}`)
    fetchProducts()
  }

  const handleDeleteAllProducts = async () => {
    if (window.confirm('Удалить ВСЕ товары безвозвратно?')) {
      await api.delete('/admin/products')
      fetchProducts()
    }
  }

  const handleChangeOrderStatus = async (id, status) => {
    await api.put(`/orders/${id}/status?status=${status}`)
    fetchOrders()
  }

  const handlePay = (orderId) => {
    navigate(`/payment?orderId=${orderId}`)
  }

  const handleChangeUserRole = async (id, role) => {
    await api.put(`/admin/users/${id}/role`, { role })
    fetchUsers()
  }

  if (!user) return <p className="text-neutral-400 text-center py-20">Доступ запрещён</p>

  return (
    <div className="max-w-4xl mx-auto px-4 py-12">
      <h2 className="text-3xl font-semibold mb-6">Админ-панель</h2>
      <div className="flex gap-4 mb-8">
        {['products', 'orders', 'users'].map(t => (
          <button
            key={t}
            onClick={() => setTab(t)}
            className={`btn text-xs px-4 py-2 ${tab === t ? 'bg-white/10 border-white/30' : ''}`}
          >
            {t === 'products' ? 'Товары' : t === 'orders' ? 'Заказы' : 'Пользователи'}
          </button>
        ))}
      </div>

      {tab === 'products' && (
        <>
          <form onSubmit={handleAddProduct} className="glass-card p-6 mb-10 space-y-4">
            <input type="text" placeholder="Название" value={name} onChange={e => setName(e.target.value)} className="input-field" required />
            <input type="text" placeholder="Описание" value={description} onChange={e => setDescription(e.target.value)} className="input-field" />
            <input type="number" placeholder="Цена" value={price} onChange={e => setPrice(e.target.value)} className="input-field" required />
            <input type="text" placeholder="Размер (например, M, L, XL)" value={size} onChange={e => setSize(e.target.value)} className="input-field" />
            <input type="text" placeholder="URL изображения (необязательно)" value={imageUrl} onChange={e => setImageUrl(e.target.value)} className="input-field" />
            <button type="submit" className="btn">Добавить товар</button>
          </form>

          {products.length > 0 && (
            <button onClick={handleDeleteAllProducts} className="btn text-xs px-4 py-2 bg-red-500/20 hover:bg-red-500/40 border-red-400/40 mb-4">
              Удалить все товары
            </button>
          )}

          <div className="space-y-3">
            {products.map(p => (
              <div key={p.id} className="glass-card p-4 flex justify-between items-center">
                <div>
                  <h4 className="font-semibold text-white">{p.name}</h4>
                  <p className="text-neutral-400 text-sm">{p.price} ₽ {p.size && `(Размер: ${p.size})`}</p>
                </div>
                <button onClick={() => handleDeleteProduct(p.id)} className="text-neutral-500 hover:text-white transition">
                  <FiTrash2 size={18} />
                </button>
              </div>
            ))}
          </div>
        </>
      )}

      {tab === 'orders' && (
        <div className="space-y-3">
          {orders.map(order => (
            <div key={order.id} className="glass-card p-4">
              <div className="flex justify-between items-center mb-2">
                <h4 className="font-semibold text-white">Заказ #{order.id}</h4>
                <span className="text-neutral-400 text-sm">{order.status}</span>
              </div>
              <div className="text-neutral-300 text-sm space-y-1">
                {order.items?.map(item => (
                  <div key={item.id}>
                    {item.product?.name || "Товар удалён"} {item.size && `(${item.size})`} x{item.quantity} – {item.price} ₽
                  </div>
                ))}
              </div>
              <div className="flex gap-2 mt-3">
                {order.status === 'PENDING' && (
                  <>
                    <button onClick={() => handlePay(order.id)} className="btn text-xs px-3 py-1 bg-green-500/20 hover:bg-green-500/40 border-green-400/40">
                      Оплатить
                    </button>
                    <button onClick={() => handleChangeOrderStatus(order.id, 'PAID')} className="btn text-xs px-3 py-1">
                      PAID вручную
                    </button>
                  </>
                )}
                {order.status === 'PAID' && (
                  <button onClick={() => handleChangeOrderStatus(order.id, 'SHIPPED')} className="btn text-xs px-3 py-1">
                    Отправить
                  </button>
                )}
                {order.status === 'SHIPPED' && (
                  <button onClick={() => handleChangeOrderStatus(order.id, 'DELIVERED')} className="btn text-xs px-3 py-1">
                    Доставлен
                  </button>
                )}
              </div>
            </div>
          ))}
        </div>
      )}

      {tab === 'users' && (
        <div className="space-y-3">
          {users.map(u => (
            <div key={u.id} className="glass-card p-4 flex justify-between items-center">
              <div>
                <h4 className="font-semibold text-white">{u.email}</h4>
                <p className="text-neutral-400 text-sm">Роль: {u.role}</p>
              </div>
              <div className="flex gap-2">
                <button
                  onClick={() => handleChangeUserRole(u.id, u.role === 'ADMIN' ? 'USER' : 'ADMIN')}
                  className="btn text-xs px-3 py-1"
                >
                  Сделать {u.role === 'ADMIN' ? 'USER' : 'ADMIN'}
                </button>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  )
}
