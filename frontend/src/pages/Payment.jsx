import { useState } from 'react'
import { useSearchParams, useNavigate } from 'react-router-dom'
import api from '../api/axios'

export default function Payment() {
  const [searchParams] = useSearchParams()
  const orderId = searchParams.get('orderId')
  const navigate = useNavigate()
  const [card, setCard] = useState('')
  const [expiry, setExpiry] = useState('')
  const [cvv, setCvv] = useState('')
  const [processing, setProcessing] = useState(false)
  const [error, setError] = useState('')

  const handleSubmit = async (e) => {
    e.preventDefault()
    // Простая валидация
    if (!card || !expiry || !cvv) {
      setError('Заполните все поля')
      return
    }
    setProcessing(true)
    setError('')
    try {
      // Имитация оплаты
      await api.post(`/payment/pay?orderId=${orderId}&success=true`)
      navigate('/orders')
    } catch {
      setError('Ошибка при оплате')
    } finally {
      setProcessing(false)
    }
  }

  return (
    <div className="max-w-md mx-auto px-4 py-12">
      <div className="glass-card p-8">
        <h2 className="text-2xl font-semibold mb-4">Оплата заказа #{orderId}</h2>
        <form onSubmit={handleSubmit} className="space-y-4">
          <div>
            <label className="block text-sm text-neutral-400 mb-1">Номер карты</label>
            <input
              type="text"
              value={card}
              onChange={e => setCard(e.target.value)}
              placeholder="4242 4242 4242 4242"
              className="input-field"
              maxLength="19"
            />
          </div>
          <div className="flex gap-4">
            <div className="flex-1">
              <label className="block text-sm text-neutral-400 mb-1">Срок (MM/YY)</label>
              <input
                type="text"
                value={expiry}
                onChange={e => setExpiry(e.target.value)}
                placeholder="12/28"
                className="input-field"
                maxLength="5"
              />
            </div>
            <div className="flex-1">
              <label className="block text-sm text-neutral-400 mb-1">CVV</label>
              <input
                type="text"
                value={cvv}
                onChange={e => setCvv(e.target.value)}
                placeholder="123"
                className="input-field"
                maxLength="3"
              />
            </div>
          </div>
          {error && <p className="text-red-400 text-sm">{error}</p>}
          <button type="submit" disabled={processing} className="btn w-full">
            {processing ? 'Обработка...' : 'Оплатить'}
          </button>
        </form>
      </div>
    </div>
  )
}