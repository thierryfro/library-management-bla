import { Navigate } from "react-router-dom"
import { useSession } from "../context/SessionContext"

export function HomePage() {
  const { user } = useSession()
  if (user) return <Navigate to="/books" replace />
  return <Navigate to="/login" replace />
}
