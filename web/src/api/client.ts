// Thin fetch wrapper for the /api/v1 JSON envelope (AGENTS.md Rules 6-7:
// success {"data": ...}, error {"error": {code, message}}).
//
// Uses same-origin relative paths: the production app is served by the
// Dart server itself. For `vite dev`, add a proxy for /api to the server.

const API_BASE = '/api/v1'

export class ApiError extends Error {
  readonly code: string
  readonly status: number

  constructor(message: string, code: string, status: number) {
    super(message)
    this.name = 'ApiError'
    this.code = code
    this.status = status
  }
}

export async function apiGet<T>(path: string): Promise<T> {
  const res = await fetch(`${API_BASE}${path}`)
  return parseEnvelope<T>(res)
}

export async function apiPost<T>(path: string, body: unknown): Promise<T> {
  const res = await fetch(`${API_BASE}${path}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  })
  return parseEnvelope<T>(res)
}

export async function apiPatch<T>(path: string, body: unknown): Promise<T> {
  const res = await fetch(`${API_BASE}${path}`, {
    method: 'PATCH',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  })
  return parseEnvelope<T>(res)
}

export async function apiPut<T>(path: string, body: unknown): Promise<T> {
  const res = await fetch(`${API_BASE}${path}`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  })
  return parseEnvelope<T>(res)
}

export async function apiDelete<T>(path: string): Promise<T> {
  const res = await fetch(`${API_BASE}${path}`, { method: 'DELETE' })
  return parseEnvelope<T>(res)
}

async function parseEnvelope<T>(res: Response): Promise<T> {
  const json = (await res.json().catch(() => null)) as {
    data?: T
    error?: { code?: string; message?: string }
  } | null
  if (!res.ok) {
    throw new ApiError(
      json?.error?.message ?? `Request failed with status ${res.status}`,
      json?.error?.code ?? 'UNKNOWN',
      res.status,
    )
  }
  return json?.data as T
}
