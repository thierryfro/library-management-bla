# Library Management System

**User story (product guide):** as a *member*, I want to search the catalog and borrow books when copies are available, while tracking due dates and overdue status; as a *librarian*, I want to manage the catalog, register returns, and monitor circulation, due-today items, and overdue members.

BLA technical exercise monorepo: **Rails 7 API** + **React SPA (Vite)** with PostgreSQL, **JWT** (Bearer) authentication via **Devise**, **Pundit** authorization, borrowing integrity with row locking + partial unique index, and an **RSpec** suite covering auth, books, borrowings, and dashboards.

## Business rules (summary)

- **Roles:** `librarian` and `member`. Public registration always creates a `member`.
- **Books:** only librarians can create/update/delete. Deletion is blocked when related borrowings exist (`restrict_with_error`).
- **Search:** `q` parameter on `GET /api/v1/books` (title, author, or genre using `ILIKE`).
- **Borrowing:** only `member`; `due_at` is always `borrowed_at + 2 weeks` (never accepted from the client); no more than one **active** borrowing per `(user, book)`; availability = `total_copies` - active borrowings.
- **Returning:** `PATCH /api/v1/borrowings/:id` with `{ "borrowing": { "returned": true } }` - librarian only.
- **DELETE** on borrowings: **403** (explicit policy; no business deletion flow).
- **Librarian dashboard:** total books, active borrowings, due-today count (`Time.zone` calendar), and members with active overdue borrowings (`due_at` before start of current day).
- **Member dashboard:** active borrowings, `due_at`, and `overdue` flag.

## Prerequisites

- Ruby 3.2+
- PostgreSQL available in development (socket or configure `database.yml`)
- Node 20+ (recommended) for frontend

## Backend

```bash
bundle install
bin/rails db:create db:migrate db:seed
JWT_SECRET=a_long_secure_string bin/rails s -p 3000
```

Useful variables:

- `JWT_SECRET` - optional in development (fallback: `secret_key_base` from credentials).
- `FRONTEND_ORIGIN` - CORS origin (default `http://localhost:5173`).

### Demo credentials (after `db:seed`)

- Librarian: `librarian@demo.local` / `demo123456`
- Member: `alice.member@demo.local` or `bob.member@demo.local` / `demo123456`

### Tests

```bash
bundle exec rspec
```

### PDF traceability -> specs (main)

| PDF topic | Coverage |
|-----------|----------|
| Auth register/login/logout | `spec/requests/api/v1/auth_spec.rb` |
| Roles librarian/member | factories + `book_policy` / `borrowing_policy` |
| Only librarian mutates books | `spec/requests/api/v1/books_spec.rb`, `spec/policies/book_policy_spec.rb` |
| Book search | `spec/models/book_spec.rb`, `spec/requests/api/v1/books_spec.rb` |
| Books CRUD (HTTP) | `books_spec` (index/show/create/update/delete) |
| Borrow / rules / 2 weeks | `spec/services/library/borrow_book_spec.rb`, `borrow_book_concurrency_spec.rb`, `borrowings_spec` |
| Return flow | `return_book_spec`, `borrowings_spec` |
| Borrowings scope (index/show) | `spec/requests/api/v1/borrowings_spec.rb` |
| Dashboards + due today / overdue | `spec/requests/api/v1/dashboards_spec.rb` (`travel_to`) |

## Frontend

```bash
cd frontend
npm install
echo 'VITE_API_URL=http://localhost:3000' > .env.local
npm run dev
```

Open `http://localhost:5173`. A proxy is not required because the client uses `VITE_API_URL`.

## API (prefix `/api/v1`)

| Method | Path | Usage |
|--------|------|-------|
| POST | `/auth/register` | JSON `user: { email, password, password_confirmation }` |
| POST | `/auth/login` | same shape as register |
| DELETE | `/auth/logout` | Stateless JWT - client discards token |
| CRUD | `/books` | See policies above |
| CRUD | `/borrowings` | `create` for member; `update` return for librarian; `destroy` forbidden |
| GET | `/librarian/dashboard` | Librarian JWT |
| GET | `/member/dashboard` | Member JWT |

Error responses use `{ "errors": [ { "code", "title", "field?" } ] }`.

## Architecture (layers)

- **Controllers** (`app/controllers/api/v1`) - JWT auth, `authorize`, orchestration.
- **Policies** - Pundit per resource/dashboard.
- **Use cases** - `Library::BorrowBook`, `Library::ReturnBook` (transaction + row lock).
- **Aggregate queries** - `Library::LibrarianDashboard`, `Library::MemberDashboard`.

## GenAI documentation

See [GENAI_TASK_API.md](GENAI_TASK_API.md) for prompt, representative output, validation steps, and critical review of AI-generated code for a task API.
