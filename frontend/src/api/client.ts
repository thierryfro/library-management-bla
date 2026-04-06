const baseUrl = () => import.meta.env.VITE_API_URL || "http://localhost:3000"

const TOKEN_KEY = "library_jwt"

export function getStoredToken(): string | null {
  return localStorage.getItem(TOKEN_KEY)
}

export function setStoredToken(token: string | null) {
  if (token) localStorage.setItem(TOKEN_KEY, token)
  else localStorage.removeItem(TOKEN_KEY)
}

export class ApiError extends Error {
  status: number
  errors: { code: string; title: string; field?: string }[]

  constructor(status: number, errors: { code: string; title: string; field?: string }[]) {
    super(errors.map((e) => e.title).join("; ") || `HTTP ${status}`)
    this.name = "ApiError"
    this.status = status
    this.errors = errors
  }
}

type Json = Record<string, unknown>

async function parseResponse<T>(res: Response): Promise<T | undefined> {
  if (res.status === 204) return undefined as T
  const text = await res.text()
  if (!text) return undefined as T
  return JSON.parse(text) as T
}

export async function apiRequest<T>(
  method: string,
  path: string,
  body?: Json,
  token?: string | null,
): Promise<T | undefined> {
  const headers: Record<string, string> = {
    Accept: "application/json",
  }
  const auth = token ?? getStoredToken()
  if (auth) headers.Authorization = `Bearer ${auth}`
  if (body !== undefined) headers["Content-Type"] = "application/json"

  const res = await fetch(`${baseUrl()}${path}`, {
    method,
    headers,
    body: body === undefined ? undefined : JSON.stringify(body),
  })

  const json = await parseResponse<Json | undefined>(res)
  if (!res.ok) {
    const errors =
      Array.isArray((json as { errors?: unknown })?.errors) &&
      (json as { errors: { code: string; title: string; field?: string }[] }).errors.length > 0
        ? (json as { errors: { code: string; title: string; field?: string }[] }).errors
        : [{ code: "http_error", title: res.statusText || `Error ${res.status}` }]
    throw new ApiError(res.status, errors)
  }
  return json as T | undefined
}
