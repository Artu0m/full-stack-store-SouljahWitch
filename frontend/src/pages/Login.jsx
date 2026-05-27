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
      if (isRegister) await register(email, password)
      else await login(email, password)
      navigate('/')
    } catch (err) {
      alert('Ошибка: ' + (err.response?.data?.message || 'Неверные данные'))
    }
  }

  return (
    <div className="max-w-md mx-auto mt-20 glass-card p-8">
      <h2 className="text-2xl font-semibold mb-6 text-white">
        {isRegister ? 'Регистрация' : 'Вход'}
      </h2>
      <form onSubmit={handleSubmit} className="space-y-4">
        <input type="email" placeholder="Email" value={email} onChange={e => setEmail(e.target.value)} className="input-field" required />
        <input type="password" placeholder="Пароль" value={password} onChange={e => setPassword(e.target.value)} className="input-field" required />
        <button type="submit" className="btn w-full">
          {isRegister ? 'Зарегистрироваться' : 'Войти'}
        </button>
      </form>
      <p className="text-neutral-500 text-sm mt-4 text-center">
        {isRegister ? 'Уже есть аккаунт?' : 'Нет аккаунта?'}{' '}
        <button onClick={() => setIsRegister(!isRegister)} className="text-white hover:underline">
          {isRegister ? 'Войти' : 'Зарегистрироваться'}
        </button>
      </p>
    </div>
  )
}
