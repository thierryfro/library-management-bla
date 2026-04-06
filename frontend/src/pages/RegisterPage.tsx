import { useState } from "react"
import type { FormEvent } from "react"
import { Link, useNavigate } from "react-router-dom"
import { useSession } from "../context/SessionContext"
import { ApiError } from "../api/client"
import { ErrorAlert } from "../components/ErrorAlert"

export function RegisterPage() {
  const { register } = useSession()
  const navigate = useNavigate()
  const [email, setEmail] = useState("")
  const [password, setPassword] = useState("")
  const [passwordConfirmation, setPasswordConfirmation] = useState("")
  const [error, setError] = useState<unknown>(null)
  const [pending, setPending] = useState(false)

  async function onSubmit(e: FormEvent) {
    e.preventDefault()
    setError(null)
    setPending(true)
    try {
      await register(email, password, passwordConfirmation)
      navigate("/books")
    } catch (err) {
      setError(err instanceof ApiError ? err : err instanceof Error ? err : new Error("Could not register"))
    } finally {
      setPending(false)
    }
  }

  return (
    <section className="card narrow">
      <h1>Create account</h1>
      <p className="muted">New accounts are created as library members.</p>
      <form onSubmit={onSubmit} className="stack">
        <label>
          Email
          <input
            type="email"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            required
            autoComplete="email"
          />
        </label>
        <label>
          Password
          <input
            type="password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            required
            autoComplete="new-password"
          />
        </label>
        <label>
          Confirm password
          <input
            type="password"
            value={passwordConfirmation}
            onChange={(e) => setPasswordConfirmation(e.target.value)}
            required
            autoComplete="new-password"
          />
        </label>
        <ErrorAlert error={error} onDismiss={() => setError(null)} />
        <button type="submit" className="btn primary" disabled={pending} aria-busy={pending}>
          {pending ? "Creating…" : "Register"}
        </button>
        <p className="muted">
          Already have an account? <Link to="/login">Sign in</Link>
        </p>
      </form>
    </section>
  )
}
