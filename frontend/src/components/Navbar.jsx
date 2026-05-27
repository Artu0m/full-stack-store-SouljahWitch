import { Link, useNavigate } from 'react-router-dom'
import { useAuth } from '../context/AuthContext'
import { useCart } from '../context/CartContext'
import { FiShoppingCart, FiUser, FiLogOut, FiList } from 'react-icons/fi'

export default function Navbar() {
  const { user, logout } = useAuth()
  const { items } = useCart()
  const navigate = useNavigate()

  return (
    <nav className="glass sticky top-0 z-50 w-full px-6 py-4 flex items-center justify-between">
      <Link to="/" className="text-lg font-bold tracking-[0.2em] text-white/90 hover:text-white transition">
        SW
      </Link>
      <div className="flex gap-6 items-center text-sm text-neutral-400">
        {user ? (
          <>
            <Link to="/cart" className="hover:text-white transition relative">
              <FiShoppingCart size={18} />
              {items.length > 0 && (
                <span className="absolute -top-2 -right-3 bg-white text-black text-[10px] w-5 h-5 flex items-center justify-center rounded-full font-bold">
                  {items.length}
                </span>
              )}
            </Link>
            <Link to="/orders" className="hover:text-white transition">
              <FiList size={18} />
            </Link>
            {user.role === 'ADMIN' && (
              <Link to="/admin" className="hover:text-white transition">
                <FiUser size={18} />
              </Link>
            )}
            <button
              onClick={() => { logout(); navigate('/') }}
              className="hover:text-white transition flex items-center gap-1"
            >
              <FiLogOut size={18} />
              <span className="hidden sm:inline">Выйти</span>
            </button>
          </>
        ) : (
          <Link to="/login" className="btn text-xs px-4 py-1.5">
            Войти
          </Link>
        )}
      </div>
    </nav>
  )
}