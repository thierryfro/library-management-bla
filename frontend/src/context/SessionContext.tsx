import {
  createContext,
  useCallback,
  useContext,
  useMemo,
  useState,
  type ReactNode,
} from "react"
import type { User } from "../types/domain"
import { loginUser, logoutUser, registerUser } from "../api/libraryApi"
import { setStoredToken, getStoredToken } from "../api/client"

type Session = {
  user: User | null
  token: string | null
  setSession: (user: User | null, token: string | null) => void
  login: (email: string, password: string) => Promise<void>
  register: (email: string, password: string, password_confirmation: string) => Promise<void>
  logout: () => Promise<void>
}

const SessionContext = createContext<Session | undefined>(undefined)

export function SessionProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(() => {
    const raw = localStorage.getItem("library_user")
    if (!raw) return null
    try {
      return JSON.parse(raw) as User
    } catch {
      return null
    }
  })
  const [token, setToken] = useState<string | null>(() => getStoredToken())

  const setSession = useCallback((u: User | null, t: string | null) => {
    setUser(u)
    setToken(t)
    setStoredToken(t)
    if (u) localStorage.setItem("library_user", JSON.stringify(u))
    else localStorage.removeItem("library_user")
  }, [])

  const login = useCallback(
    async (email: string, password: string) => {
      const res = await loginUser({ email, password })
      if (!res?.data) return
      setSession(res.data.user, res.data.token)
    },
    [setSession],
  )

  const register = useCallback(
    async (email: string, password: string, password_confirmation: string) => {
      const res = await registerUser({ email, password, password_confirmation })
      if (!res?.data) return
      setSession(res.data.user, res.data.token)
    },
    [setSession],
  )

  const logout = useCallback(async () => {
    await logoutUser()
    setSession(null, null)
  }, [setSession])

  const value = useMemo(
    () => ({ user, token, setSession, login, register, logout }),
    [user, token, setSession, login, register, logout],
  )

  return <SessionContext.Provider value={value}>{children}</SessionContext.Provider>
}

export function useSession() {
  const ctx = useContext(SessionContext)
  if (!ctx) throw new Error("useSession must be used within SessionProvider")
  return ctx
}
