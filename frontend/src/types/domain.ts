export type UserRole = "librarian" | "member"

export interface User {
  id: number
  email: string
  role: UserRole
}

export interface Book {
  id: number
  title: string
  author: string
  genre: string
  isbn: string
  total_copies: number
  available_copies: number
}

export interface Borrowing {
  id: number
  user_id: number
  book: Book
  borrowed_at: string
  due_at: string
  returned_at: string | null
  active: boolean
  overdue: boolean
}

export interface ApiErrorItem {
  code: string
  field?: string
  title: string
}
