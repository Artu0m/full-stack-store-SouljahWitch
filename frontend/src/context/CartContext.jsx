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
      console.error('Ошибка загрузки корзины:', err)
    } finally {
      setLoading(false)
    }
  }, [user])

  useEffect(() => {
    fetchCart()
  }, [fetchCart])

  const addToCart = async (productId, quantity = 1) => {
    try {
      await api.post('/cart/add', { productId, quantity })
      await fetchCart()
    } catch (err) {
      console.error('Ошибка добавления в корзину:', err)
      alert('Не удалось добавить товар в корзину')
    }
  }

  const removeFromCart = async (productId) => {
    try {
      await api.delete(`/cart/remove/${productId}`)
      await fetchCart()
    } catch (err) {
      console.error('Ошибка удаления из корзины:', err)
    }
  }

  const clearCart = async () => {
    try {
      await api.delete('/cart/clear')
      setItems([])
    } catch (err) {
      console.error('Ошибка очистки корзины:', err)
    }
  }

  return (
    <CartContext.Provider value={{ items, loading, addToCart, removeFromCart, clearCart, fetchCart }}>
      {children}
    </CartContext.Provider>
  )
}

export const useCart = () => useContext(CartContext)