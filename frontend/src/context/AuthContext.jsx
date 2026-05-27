import { createContext, useState, useContext, useEffect } from 'react'
import api from '../api/axios'
const AuthContext = createContext()
export function AuthProvider({ children }) {
  const [user, setUser] = useState(() => JSON.parse(localStorage.getItem('user') || 'null'))
  const [loading, setLoading] = useState(true)
  useEffect(() => {
    const token = localStorage.getItem('token')
    if (token) { api.get('/auth/me').then(res => { if (res.data && res.data.email) { setUser(res.data); localStorage.setItem('user', JSON.stringify(res.data)) } }).catch(() => { localStorage.removeItem('token'); localStorage.removeItem('user') }).finally(() => setLoading(false)) }
    else setLoading(false)
  }, [])
  const login = async (email, password) => { const res = await api.post('/auth/login', { email, password }); localStorage.setItem('token', res.data.token); const u = res.data.user || res.data; localStorage.setItem('user', JSON.stringify(u)); setUser(u); return res.data }
  const register = async (email, password) => { const res = await api.post('/auth/register', { email, password }); localStorage.setItem('token', res.data.token); const u = res.data.user || res.data; localStorage.setItem('user', JSON.stringify(u)); setUser(u); return res.data }
  const logout = () => { localStorage.removeItem('token'); localStorage.removeItem('user'); setUser(null) }
  return (<AuthContext.Provider value={{ user, login, register, logout, loading }}>{children}</AuthContext.Provider>)
}
export const useAuth = () => useContext(AuthContext)
