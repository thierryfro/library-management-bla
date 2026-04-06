import { useState } from "react"
import type { FormEvent } from "react"
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query"
import { Navigate } from "react-router-dom"
import { useSession } from "../context/SessionContext"
import { borrowBook, createBook, deleteBook, fetchBooks, updateBook } from "../api/libraryApi"
import type { Book } from "../types/domain"
import { ErrorAlert } from "../components/ErrorAlert"

export function BooksPage() {
  const { user, token } = useSession()
  const [q, setQ] = useState("")
  const [search, setSearch] = useState("")
  const qc = useQueryClient()

  if (!token || !user) return <Navigate to="/login" replace />

  const booksQuery = useQuery({
    queryKey: ["books", search],
    queryFn: () => fetchBooks(search, token),
  })

  const borrowMut = useMutation({
    mutationFn: (bookId: number) => borrowBook(bookId, token),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ["books"] })
      qc.invalidateQueries({ queryKey: ["borrowings"] })
      qc.invalidateQueries({ queryKey: ["memberDashboard"] })
    },
  })

  const createMut = useMutation({
    mutationFn: (payload: Omit<Book, "id" | "available_copies">) => createBook(payload, token),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ["books"] })
      setShowForm(false)
    },
  })

  const updateMut = useMutation({
    mutationFn: (vars: { id: number; body: Partial<Omit<Book, "id" | "available_copies">> }) =>
      updateBook(vars.id, vars.body, token),
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ["books"] })
      setEditing(null)
    },
  })

  const deleteMut = useMutation({
    mutationFn: (id: number) => deleteBook(id, token),
    onSuccess: () => qc.invalidateQueries({ queryKey: ["books"] }),
  })

  const isLib = user.role === "librarian"
  const books = booksQuery.data?.data ?? []
  const [showForm, setShowForm] = useState(false)
  const [editing, setEditing] = useState<Book | null>(null)

  return (
    <section className="stack loose">
      <header className="row spread">
        <div>
          <h1>Catalog</h1>
          <p className="muted">Search by title, author, or genre.</p>
        </div>
        {isLib && (
          <button type="button" className="btn primary" onClick={() => setShowForm(true)}>
            New book
          </button>
        )}
      </header>

      <form
        className="row"
        onSubmit={(e) => {
          e.preventDefault()
          setSearch(q)
        }}
      >
        <input
          type="search"
          placeholder="Search…"
          value={q}
          onChange={(e) => setQ(e.target.value)}
          style={{ flex: 1 }}
        />
        <button type="submit" className="btn secondary">
          Search
        </button>
      </form>

      {booksQuery.isLoading && (
        <p className="muted" aria-busy="true">
          Loading…
        </p>
      )}
      <ErrorAlert error={booksQuery.error ?? null} />

      <div className="table-wrap">
        <table className="data-table">
          <thead>
            <tr>
              <th>Title</th>
              <th>Author</th>
              <th>Genre</th>
              <th>ISBN</th>
              <th>Available</th>
              {!isLib && <th>Actions</th>}
              {isLib && <th>Actions</th>}
            </tr>
          </thead>
          <tbody>
            {books.map((b) => (
              <tr key={b.id}>
                <td>{b.title}</td>
                <td>{b.author}</td>
                <td>{b.genre}</td>
                <td>{b.isbn}</td>
                <td>
                  {b.available_copies} / {b.total_copies}
                </td>
                {!isLib && (
                  <td>
                    <button
                      type="button"
                      className="btn primary small"
                      disabled={b.available_copies < 1 || borrowMut.isPending}
                      onClick={() => borrowMut.mutate(b.id)}
                    >
                      Borrow
                    </button>
                  </td>
                )}
                {isLib && (
                  <td className="row tight">
                    <button type="button" className="btn ghost small" onClick={() => setEditing(b)}>
                      Edit
                    </button>
                    <button
                      type="button"
                      className="btn danger small"
                      onClick={() => {
                        if (confirm("Delete this book?")) deleteMut.mutate(b.id)
                      }}
                    >
                      Delete
                    </button>
                  </td>
                )}
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      <ErrorAlert error={borrowMut.error ?? null} onDismiss={() => borrowMut.reset()} />

      {showForm && (
        <BookFormModal
          title="New book"
          initial={null}
          onClose={() => setShowForm(false)}
          onSave={(payload) => createMut.mutateAsync(payload)}
          error={createMut.error ?? null}
          pending={createMut.isPending}
        />
      )}

      {editing && (
        <BookFormModal
          title="Edit book"
          initial={editing}
          onClose={() => setEditing(null)}
          onSave={(payload) =>
            updateMut.mutateAsync({
              id: editing.id,
              body: {
                title: payload.title,
                author: payload.author,
                genre: payload.genre,
                isbn: payload.isbn,
                total_copies: payload.total_copies,
              },
            })
          }
          error={updateMut.error ?? null}
          pending={updateMut.isPending}
        />
      )}
    </section>
  )
}

function BookFormModal({
  title,
  initial,
  onClose,
  onSave,
  error,
  pending,
}: {
  title: string
  initial: Book | null
  onClose: () => void
  onSave: (p: Omit<Book, "id" | "available_copies">) => Promise<unknown>
  error: unknown | null
  pending: boolean
}) {
  const [form, setForm] = useState({
    title: initial?.title ?? "",
    author: initial?.author ?? "",
    genre: initial?.genre ?? "",
    isbn: initial?.isbn ?? "",
    total_copies: initial?.total_copies ?? 1,
  })

  async function submit(e: FormEvent) {
    e.preventDefault()
    await onSave({
      title: form.title,
      author: form.author,
      genre: form.genre,
      isbn: form.isbn,
      total_copies: Number(form.total_copies),
    })
  }

  return (
    <div className="modal-backdrop" role="presentation" onClick={onClose}>
      <div className="modal-panel" role="dialog" aria-modal="true" onClick={(e) => e.stopPropagation()}>
        <h2>{title}</h2>
        <form onSubmit={submit} className="stack">
          <label>
            Title
            <input
              value={form.title}
              onChange={(e) => setForm({ ...form, title: e.target.value })}
              required
            />
          </label>
          <label>
            Author
            <input
              value={form.author}
              onChange={(e) => setForm({ ...form, author: e.target.value })}
              required
            />
          </label>
          <label>
            Genre
            <input
              value={form.genre}
              onChange={(e) => setForm({ ...form, genre: e.target.value })}
              required
            />
          </label>
          <label>
            ISBN
            <input
              value={form.isbn}
              onChange={(e) => setForm({ ...form, isbn: e.target.value })}
              required
            />
          </label>
          <label>
            Total copies
            <input
              type="number"
              min={1}
              value={form.total_copies}
              onChange={(e) => setForm({ ...form, total_copies: Number(e.target.value) })}
              required
            />
          </label>
          <ErrorAlert error={error} />
          <div className="row spread">
            <button type="button" className="btn ghost" onClick={onClose}>
              Cancel
            </button>
            <button type="submit" className="btn primary" disabled={pending} aria-busy={pending}>
              Save
            </button>
          </div>
        </form>
      </div>
    </div>
  )
}
