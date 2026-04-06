import { apiRequest } from "./client"
import type { Book, Borrowing, User } from "../types/domain"

const prefix = "/api/v1"

export async function registerUser(payload: {
  email: string
  password: string
  password_confirmation: string
}) {
  return apiRequest<{ data: { user: User; token: string } }>(
    "POST",
    `${prefix}/auth/register`,
    { user: payload },
  )
}

export async function loginUser(payload: { email: string; password: string }) {
  return apiRequest<{ data: { user: User; token: string } }>("POST", `${prefix}/auth/login`, {
    user: payload,
  })
}

export async function logoutUser() {
  return apiRequest("DELETE", `${prefix}/auth/logout`)
}

export async function fetchBooks(q: string, token: string) {
  const qs = q ? `?q=${encodeURIComponent(q)}` : ""
  return apiRequest<{ data: Book[] }>("GET", `${prefix}/books${qs}`, undefined, token)
}

export async function createBook(body: Omit<Book, "id" | "available_copies">, token: string) {
  return apiRequest<{ data: Book }>("POST", `${prefix}/books`, { book: body }, token)
}

export async function updateBook(
  id: number,
  body: Partial<Omit<Book, "id" | "available_copies">>,
  token: string,
) {
  return apiRequest<{ data: Book }>("PATCH", `${prefix}/books/${id}`, { book: body }, token)
}

export async function deleteBook(id: number, token: string) {
  return apiRequest("DELETE", `${prefix}/books/${id}`, undefined, token)
}

export async function fetchBorrowings(token: string) {
  return apiRequest<{ data: Borrowing[] }>("GET", `${prefix}/borrowings`, undefined, token)
}

export async function borrowBook(bookId: number, token: string) {
  return apiRequest<{ data: Borrowing }>(
    "POST",
    `${prefix}/borrowings`,
    { borrowing: { book_id: bookId } },
    token,
  )
}

export async function markReturned(returningId: number, token: string) {
  return apiRequest<{ data: Borrowing }>(
    "PATCH",
    `${prefix}/borrowings/${returningId}`,
    { borrowing: { returned: true } },
    token,
  )
}

export async function fetchLibrarianDashboard(token: string) {
  return apiRequest<{ data: Record<string, unknown> }>(
    "GET",
    `${prefix}/librarian/dashboard`,
    undefined,
    token,
  )
}

export async function fetchMemberDashboard(token: string) {
  return apiRequest<{ data: { active_borrowings: unknown[] } }>(
    "GET",
    `${prefix}/member/dashboard`,
    undefined,
    token,
  )
}
