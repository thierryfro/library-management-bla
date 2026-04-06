import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query"
import { Navigate } from "react-router-dom"
import { useSession } from "../context/SessionContext"
import { fetchBorrowings, markReturned } from "../api/libraryApi"
import { ErrorAlert } from "../components/ErrorAlert"

const dateTimeFmt: Intl.DateTimeFormatOptions = { dateStyle: "short", timeStyle: "short" }

function formatDt(iso: string) {
  return new Date(iso).toLocaleString("en-US", dateTimeFmt)
}

export function BorrowingsPage() {
  const { user, token } = useSession()
  const qc = useQueryClient()

  if (!token || !user) return <Navigate to="/login" replace />

  const listQuery = useQuery({
    queryKey: ["borrowings"],
    queryFn: () => fetchBorrowings(token),
  })

  const returnMut = useMutation({
    mutationFn: (id: number) => markReturned(id, token),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ["borrowings"] })
      qc.invalidateQueries({ queryKey: ["books"] })
      qc.invalidateQueries({ queryKey: ["librarianDashboard"] })
    },
  })

  const rows = listQuery.data?.data ?? []
  const isLib = user.role === "librarian"

  return (
    <section className="stack loose">
      <h1>Borrowings</h1>
      {listQuery.isLoading && <p className="muted">Loading…</p>}
      <ErrorAlert error={listQuery.error ?? null} />

      <div className="table-wrap">
        <table className="data-table">
          <thead>
            <tr>
              <th>Book</th>
              <th>Borrowed</th>
              <th>Due</th>
              <th>Returned</th>
              {isLib && <th>Actions</th>}
            </tr>
          </thead>
          <tbody>
            {rows.map((b) => (
              <tr key={b.id}>
                <td>{b.book.title}</td>
                <td>{formatDt(b.borrowed_at)}</td>
                <td>{formatDt(b.due_at)}</td>
                <td>{b.returned_at ? formatDt(b.returned_at) : "—"}</td>
                {isLib && (
                  <td>
                    {b.active ? (
                      <button
                        type="button"
                        className="btn secondary small"
                        disabled={returnMut.isPending}
                        onClick={() => returnMut.mutate(b.id)}
                      >
                        Mark returned
                      </button>
                    ) : (
                      <span className="muted">Closed</span>
                    )}
                  </td>
                )}
              </tr>
            ))}
          </tbody>
        </table>
      </div>
      <ErrorAlert error={returnMut.error ?? null} onDismiss={() => returnMut.reset()} />
    </section>
  )
}
