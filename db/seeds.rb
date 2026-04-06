# frozen_string_literal: true

Borrowing.destroy_all
Book.destroy_all
User.destroy_all

librarian = User.create!(
  email: "librarian@demo.local",
  password: "demo123456",
  password_confirmation: "demo123456",
  role: :librarian
)

alice = User.create!(
  email: "alice.member@demo.local",
  password: "demo123456",
  password_confirmation: "demo123456",
  role: :member
)

bob = User.create!(
  email: "bob.member@demo.local",
  password: "demo123456",
  password_confirmation: "demo123456",
  role: :member
)

books = [
  { title: "Design Patterns", author: "Gang of Four", genre: "Software", isbn: "9780201633619", total_copies: 3 },
  { title: "Clean Architecture", author: "Robert C. Martin", genre: "Software", isbn: "9780134494166", total_copies: 2 },
  { title: "The Dispossessed", author: "Ursula K. Le Guin", genre: "Sci-Fi", isbn: "9780061054884", total_copies: 4 },
  { title: "Dune", author: "Frank Herbert", genre: "Sci-Fi", isbn: "9780441172719", total_copies: 5 },
  { title: "Pride and Prejudice", author: "Jane Austen", genre: "Classic", isbn: "9780141439518", total_copies: 2 },
  { title: "1984", author: "George Orwell", genre: "Classic", isbn: "9780451524935", total_copies: 6 },
  { title: "Sapiens", author: "Yuval Noah Harari", genre: "History", isbn: "9780062316103", total_copies: 3 },
  { title: "Thinking, Fast and Slow", author: "Daniel Kahneman", genre: "Psychology", isbn: "9780374533557", total_copies: 2 },
  { title: "Database Internals", author: "Alex Petrov", genre: "Software", isbn: "9781492040349", total_copies: 1 },
  { title: "Ruby Under a Microscope", author: "Pat Shaughnessy", genre: "Software", isbn: "9781593275273", total_copies: 2 }
].map { |attrs| Book.create!(attrs) }

today = Time.zone.today
now = Time.zone.now

# Active loans — one due today (for librarian dashboard)
Borrowing.create!(
  user: alice,
  book: books[0],
  borrowed_at: now - 13.days,
  due_at: today.end_of_day - 1.hour
)

# Overdue for Alice (second book)
Borrowing.create!(
  user: alice,
  book: books[1],
  borrowed_at: now - 20.days,
  due_at: now - 5.days
)

# Bob — active, not overdue
Borrowing.create!(
  user: bob,
  book: books[2],
  borrowed_at: now - 3.days,
  due_at: now + 10.days
)

# Returned loan (history)
Borrowing.create!(
  user: bob,
  book: books[3],
  borrowed_at: now - 40.days,
  due_at: now - 30.days,
  returned_at: now - 29.days
)

puts <<~MSG
  Seed complete.

  Librarian: librarian@demo.local / demo123456
  Member:    alice.member@demo.local / demo123456
  Member:    bob.member@demo.local / demo123456
MSG
