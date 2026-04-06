# Frontend — Library Management

React + TypeScript + Vite. Estado remoto com **TanStack Query**; autenticação Bearer guardada em `localStorage` (`library_jwt`).

**UI:** The demo interface is in English (aligned with the exercise PDF).

## Desenvolvimento

```bash
npm install
cp .env.development .env.local   # ou defina VITE_API_URL
npm run dev
```

`VITE_API_URL` deve apontar para a API Rails (padrão `http://localhost:3000`).

## Estrutura

- `src/api/client.ts` — cliente HTTP e formato de erro único.
- `src/api/libraryApi.ts` — endpoints `/api/v1/*`.
- `src/context/SessionContext.tsx` — sessão e login/registro/logout.
- `src/pages/*` — telas por fluxo (catálogo, empréstimos, painéis).
