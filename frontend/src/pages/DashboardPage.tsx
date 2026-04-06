import { useQuery } from "@tanstack/react-query"
import { Navigate } from "react-router-dom"
import { useSession } from "../context/SessionContext"
import { fetchLibrarianDashboard, fetchMemberDashboard } from "../api/libraryApi"
import { ErrorAlert } from "../components/ErrorAlert"

type LibrarianDash = {
  total_books: number
  total_borrowed_active: number
  due_today_count: number
  overdue_members: {
    user_id: number
    email: string
    overdue_borrowings: { id: number; book_title: string; due_at: string }[]
  }[]
}

const dateFmt: Intl.DateTimeFormatOptions = { dateStyle: "short" }
const dateTimeFmt: Intl.DateTimeFormatOptions = { dateStyle: "short", timeStyle: "short" }

export function DashboardPage() {
  const { user, token } = useSession()

  if (!token || !user) return <Navigate to="/login" replace />

  if (user.role === "librarian") {
    return <LibrarianView token={token} />
  }
  return <MemberView token={token} />
}

function LibrarianView({ token }: { token: string }) {
  const q = useQuery({
    queryKey: ["librarianDashboard"],
    queryFn: () => fetchLibrarianDashboard(token),
  })
  const d = q.data?.data as LibrarianDash | undefined

  if (q.isLoading) return <p className="muted">Loading dashboard…</p>
  if (q.error) {
    return (
      <section className="stack loose">
        <h1>Dashboard — Librarian</h1>
        <ErrorAlert error={q.error} />
      </section>
    )
  }
  if (!d) return null

  return (
    <section className="stack loose">
      <h1>Dashboard — Librarian</h1>
      <div className="stat-grid">
        <div className="stat-card">
          <span className="stat-label">Total books</span>
          <strong className="stat-value">{d.total_books}</strong>
        </div>
        <div className="stat-card">
          <span className="stat-label">On loan</span>
          <strong className="stat-value">{d.total_borrowed_active}</strong>
        </div>
        <div className="stat-card">
          <span className="stat-label">Due today</span>
          <strong className="stat-value">{d.due_today_count}</strong>
        </div>
      </div>
      <h2>Members overdue</h2>
      {d.overdue_members.length === 0 ? (
        <p className="muted">No active overdue borrowings.</p>
      ) : (
        <ul className="stack">
          {d.overdue_members.map((m) => (
            <li key={m.user_id} className="card">
              <strong>{m.email}</strong>
              <ul>
                {m.overdue_borrowings.map((ob) => (
                  <li key={ob.id}>
                    {ob.book_title} — due {new Date(ob.due_at).toLocaleString("en-US", dateFmt)}
                  </li>
                ))}
              </ul>
            </li>
          ))}
        </ul>
      )}
    </section>
  )
}

function MemberView({ token }: { token: string }) {
  const q = useQuery({
    queryKey: ["memberDashboard"],
    queryFn: () => fetchMemberDashboard(token),
  })
  const list = q.data?.data.active_borrowings as
    | {
        id: number
        book: { title: string; author: string }
        borrowed_at: string
        due_at: string
        overdue: boolean
      }[]
    | undefined

  if (q.isLoading) return <p className="muted">Loading dashboard…</p>
  if (q.error) {
    return (
      <section className="stack loose">
        <h1>Dashboard — Member</h1>
        <ErrorAlert error={q.error} />
      </section>
    )
  }

  return (
    <section className="stack loose">
      <h1>Dashboard — Member</h1>
      {!list?.length ? (
        <p className="muted">You have no active borrowings.</p>
      ) : (
        <div className="table-wrap">
          <table className="data-table">
            <thead>
              <tr>
                <th>Book</th>
                <th>Due</th>
                <th>Status</th>
              </tr>
            </thead>
            <tbody>
              {list.map((row) => (
                <tr key={row.id}>
                  <td>
                    {row.book.title} — {row.book.author}
                  </td>
                  <td>{new Date(row.due_at).toLocaleString("en-US", dateTimeFmt)}</td>
                  <td>
                    {row.overdue ? <span className="badge danger">Overdue</span> : "On time"}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </section>
  )
}
