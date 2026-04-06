# Presentation Notes — Thought Process

## 1) Objective and product framing

This exercise asks for a full-stack library management system with two user types (`librarian` and `member`), clear borrowing/returning rules, role-based dashboards, and RSpec coverage.

Product framing used during implementation:

- As a **member**, I can search books, borrow available copies, and track due dates/overdue status.
- As a **librarian**, I can manage the catalog, register returns, and monitor circulation with operational dashboards.

This user story guided both backend and frontend decisions.

## 2) Architecture choices

### Backend (Rails API-only)

I chose a layered design with explicit responsibilities:

- **Controllers**: request/response orchestration and authorization entry point.
- **Policies (Pundit)**: role-based access rules.
- **Services / use cases**: business operations (`BorrowBook`, `ReturnBook`).
- **Query objects**: dashboard aggregations.
- **Models**: persistence rules, associations, and validations.

Why this approach:

- clearer separation of concerns,
- easier unit/request testing,
- easier code review and future maintenance.

### Frontend (React + TypeScript + Vite)

I kept a pragmatic structure aligned with the exercise scope:

- `api/client.ts`: HTTP wrapper + normalized API errors.
- `api/libraryApi.ts`: endpoint-specific functions.
- `context/SessionContext.tsx`: authentication/session state.
- `pages/*`: route-level UI and interactions.
- `components/*`: reusable UI pieces.

Server state is handled with TanStack Query for predictable loading/error states and cache invalidation after mutations.

## 3) Domain and modeling decisions

### Roles (`librarian` / `member`)

A role field on `User` was used instead of user-type polymorphism.

Justification:

- requirements define stable roles with authorization differences,
- no strong need for separate subtype data at this stage,
- avoids premature complexity (STI/polymorphism overhead).

### Borrowing invariants

Core rules implemented:

- only `member` can borrow,
- member cannot have multiple active borrowings for the same book,
- `due_at` is always `borrowed_at + 2 weeks` (server-defined),
- only librarian can mark books as returned.

Borrowing was treated as a domain operation, not just raw CRUD.

### Integrity under concurrency

Borrowing logic uses transactional/locking strategy and DB constraints where applicable.

Reason:

- protects correctness on last available copy scenarios,
- keeps invariants valid under concurrent requests.

## 4) API contract and error handling

The API uses consistent status codes and structured error payloads (`errors[]` shape), enabling frontend to show actionable errors instead of generic failures.

Benefits:

- predictable integration contract,
- better UX for validation/domain errors,
- simpler and stronger automated assertions in tests.

## 5) Testing strategy (RSpec)

Coverage follows requirement-driven testing:

- authentication flows (register/login/logout),
- role authorization boundaries,
- books CRUD + search,
- borrowing and returning rules,
- dashboard calculations (including due/overdue behavior),
- service-level specs for critical business rules.

This combines request-level confidence with domain-level confidence.

## 6) Frontend UX/UI rationale

UX improvements focused on clarity and consistency:

- more readable edit modal (opaque panel/backdrop),
- explicit button base styling (no browser default white-button contrast issues),
- UI text normalized to English,
- structured error banners (`ErrorAlert`) instead of plain red text,
- navigation simplified to remove redundant links.

Goal:

- improve readability and accessibility,
- reduce user confusion,
- keep interactions visually consistent.

## 7) Trade-offs and next improvements

Given exercise scope/time, priorities were correctness and completeness without over-engineering.

Natural next steps:

- extract data logic into custom hooks (`useBooks`, `useBorrowings`, etc.),
- tighten frontend response typing (especially dashboard payloads),
- add frontend tests for critical interactions,
- add lightweight observability around key operations.

## 8) Generative AI usage

For the GenAI part, the process was:

- write a clear prompt with explicit constraints,
- validate generated output against requirements,
- correct issues (authorization, params safety, error contract, edge cases),
- assess code quality and idiomatic Rails fit before accepting.

Approach summary:

- AI accelerates scaffolding and alternatives,
- human review is the quality and security gate.

## 9) Final alignment checklist

Delivered scope includes:

- authentication and authorization,
- books + borrowings domain flows,
- librarian/member dashboards,
- REST API with proper status handling,
- seeded demo data/credentials,
- RSpec coverage aligned with requirements,
- frontend integrated with the backend and usable UX,
- setup + architecture documentation for review/presentation.
