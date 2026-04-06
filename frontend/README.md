# Frontend — Library Management

React + TypeScript + Vite. Remote state is managed with **TanStack Query**; Bearer authentication is persisted in `localStorage` (`library_jwt`).

**UI:** The demo interface is fully in English (aligned with the exercise PDF).

## Development

```bash
npm install
cp .env.development .env.local   # or set VITE_API_URL manually
npm run dev
```

`VITE_API_URL` should point to the Rails API (default `http://localhost:3000`).

## Structure

- `src/api/client.ts` - HTTP client and normalized API error format.
- `src/api/libraryApi.ts` - `/api/v1/*` endpoint wrappers.
- `src/context/SessionContext.tsx` - session and auth actions (login/register/logout).
- `src/pages/*` - route-level screens (catalog, borrowings, dashboards).
