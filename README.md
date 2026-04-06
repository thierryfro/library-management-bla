# Library Management System

**História de usuário (guia de produto):** como *membro*, quero pesquisar o acervo e registrar empréstimos quando houver exemplar disponível, acompanhando vencimentos e atrasos; como *bibliotecário*, quero manter o catálogo, registrar devoluções e monitorar circulação, o que vence no dia e atrasos por membro.

Monorepo do exercício técnico BLA: API **Rails 7 (modo API)** + SPA **React (Vite)** com PostgreSQL, autenticação **JWT** (Bearer) via **Devise**, autorização **Pundit**, empréstimos com **lock de linha + índice único parcial** para integridade sob concorrência, e suíte **RSpec** cobrindo autenticação, livros, empréstimos e painéis.

## Regras de negócio (resumo)

- **Papéis:** `librarian` e `member`. Registro público sempre cria `member`.
- **Livros:** apenas bibliotecário cria/edita/exclui. Exclusão bloqueada se existir empréstimo associado (`restrict_with_error`).
- **Busca:** parâmetro `q` em `GET /api/v1/books` (título, autor ou gênero, `ILIKE`).
- **Empréstimo:** só `member`; `due_at` é sempre `borrowed_at + 2 semanas` (não é enviado pelo cliente); não pode haver mais de um empréstimo **ativo** `(user, book)`; disponibilidade = `total_copies` − empréstimos ativos.
- **Devolução:** `PATCH /api/v1/borrowings/:id` com `{ "borrowing": { "returned": true } }` — apenas bibliotecário.
- **DELETE** em empréstimos: **403** (política explícita; sem exclusão de negócio).
- **Painel bibliotecário:** total de livros, empréstimos ativos, quantos **vencem hoje** (calendário `Time.zone`) e membros com empréstimo ativo **atrasado** (`due_at` antes do início do dia atual).
- **Painel membro:** empréstimos ativos, `due_at`, flag `overdue`.

## Pré-requisitos

- Ruby 3.2+
- PostgreSQL acessível em desenvolvimento (socket ou configure `database.yml`)
- Node 20+ (recomendado) para o frontend

## Backend

```bash
bundle install
bin/rails db:create db:migrate db:seed
JWT_SECRET=uma_string_longa_segura bin/rails s -p 3000
```

Variáveis úteis:

- `JWT_SECRET` — opcional em desenvolvimento (fallback: `secret_key_base` das credentials).
- `FRONTEND_ORIGIN` — origem CORS (padrão `http://localhost:5173`).

### Credenciais de demo (após `db:seed`)

- Bibliotecário: `librarian@demo.local` / `demo123456`
- Membro: `alice.member@demo.local` ou `bob.member@demo.local` / `demo123456`

### Testes

```bash
bundle exec rspec
```

### Rastreabilidade PDF → specs (principal)

| Tema do PDF | Onde está coberto |
|-------------|-------------------|
| Auth registro/login/logout | `spec/requests/api/v1/auth_spec.rb` |
| Papéis librarian/member | factories + `book_policy` / `borrowing_policy` |
| Só librarian muta livros | `spec/requests/api/v1/books_spec.rb`, `spec/policies/book_policy_spec.rb` |
| Busca livros | `spec/models/book_spec.rb`, `spec/requests/api/v1/books_spec.rb` |
| CRUD livros (HTTP) | `books_spec` (index/show/create/update/delete) |
| Emprestar / regras / 2 semanas | `spec/services/library/borrow_book_spec.rb`, `borrow_book_concurrency_spec.rb`, `borrowings_spec` |
| Devolver | `return_book_spec`, `borrowings_spec` |
| Escopo empréstimos (index/show) | `spec/requests/api/v1/borrowings_spec.rb` |
| Painéis + due today / overdue | `spec/requests/api/v1/dashboards_spec.rb` (`travel_to`) |

## Frontend

```bash
cd frontend
npm install
echo 'VITE_API_URL=http://localhost:3000' > .env.local
npm run dev
```

Abra `http://localhost:5173`. O proxy não é obrigatório: o cliente usa `VITE_API_URL`.

## API (prefixo `/api/v1`)

| Método | Caminho | Uso |
|--------|---------|-----|
| POST | `/auth/register` | JSON `user: { email, password, password_confirmation }` |
| POST | `/auth/login` | idem |
| DELETE | `/auth/logout` | Stateless JWT — cliente descarta o token |
| CRUD | `/books` | Ver políticas acima |
| CRUD | `/borrowings` | `create` membro; `update` devolução bibliotecário; `destroy` proibido |
| GET | `/librarian/dashboard` | JWT bibliotecário |
| GET | `/member/dashboard` | JWT membro |

Respostas de erro seguem o formato `{ "errors": [ { "code", "title", "field?" } ] }`.

## Arquitetura (camadas)

- **Controllers** (`app/controllers/api/v1`) — autenticação JWT, `authorize`, orquestração.
- **Policies** — Pundit por recurso e painel.
- **Casos de uso** — `Library::BorrowBook`, `Library::ReturnBook` (transação + `lock` no livro).
- **Consultas agregadas** — `Library::LibrarianDashboard`, `Library::MemberDashboard`.

## Documentação GenAI (tarefas)

Ver [GENAI_TASK_API.md](GENAI_TASK_API.md) — prompt, amostra de código, validação e revisão crítica do output de IA para uma API de *tasks*.
