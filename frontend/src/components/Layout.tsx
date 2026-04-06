import { Link, NavLink, Outlet, useNavigate } from "react-router-dom"
import { useSession } from "../context/SessionContext"

export function Layout() {
  const { user, logout } = useSession()
  const navigate = useNavigate()

  return (
    <div className="app-shell">
      <header className="top-nav">
        <Link to={user ? "/books" : "/"} className="brand">
          Library
        </Link>
        <nav className="nav-links" aria-label="Main">
          {user && (
            <>
              <NavLink to="/borrowings" className="nav-link">
                Borrowings
              </NavLink>
              <NavLink to="/dashboard" className="nav-link">
                Dashboard
              </NavLink>
            </>
          )}
        </nav>
        <div className="nav-actions">
          {user ? (
            <>
              <span className="muted">{user.email}</span>
              <button
                type="button"
                className="btn ghost"
                onClick={async () => {
                  await logout()
                  navigate("/login")
                }}
              >
                Log out
              </button>
            </>
          ) : (
            <>
              <Link to="/login" className="nav-link">
                Sign in
              </Link>
              <Link to="/register" className="nav-link">
                Sign up
              </Link>
            </>
          )}
        </div>
      </header>
      <main className="main-content">
        <Outlet />
      </main>
    </div>
  )
}
