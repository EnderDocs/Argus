export const base = '/api/v1';

export class ApiError extends Error {
  status: number;
  constructor(status: number, message: string) { super(message); this.status = status; }
}

export async function api<T>(path: string, options: RequestInit = {}): Promise<T> {
  const headers = new Headers(options.headers);
  if (options.method && !['GET', 'HEAD'].includes(options.method.toUpperCase())) {
    const tokenResponse = await fetch(`${base}/users/csrf`, { credentials: 'same-origin' });
    if (!tokenResponse.ok) throw new ApiError(tokenResponse.status, 'Não foi possível obter o token de segurança.');
    const { csrf_token } = await tokenResponse.json();
    headers.set('X-CSRFToken', csrf_token);
    if (options.body && !(options.body instanceof FormData)) headers.set('Content-Type', 'application/json');
  }
  const response = await fetch(`${base}${path}`, { ...options, headers, credentials: 'same-origin' });
  if (!response.ok) {
    const body = await response.json().catch(() => null);
    const detail = body?.detail;
    throw new ApiError(response.status, typeof detail === 'string' ? detail : detail ? JSON.stringify(detail) : `Erro ${response.status}`);
  }
  return response.json() as Promise<T>;
}
export const post = <T,>(path: string, body: unknown) => api<T>(path, { method: 'POST', body: body instanceof FormData ? body : JSON.stringify(body) });
export const patch = <T,>(path: string, body: unknown) => api<T>(path, { method: 'PATCH', body: JSON.stringify(body) });
export const remove = <T,>(path: string) => api<T>(path, { method: 'DELETE' });

export type User = { user_id: number; nome: string; email: string; roles: string[]; flags: string[]; affiliation: string | null };
export type Dataset = { dataset_id: number; owner_id: number; owner_name: string; owner_affiliation: string | null; name: string; description: string; dataset_version: string; visibility: string; price: number; sample_rate: number | null; device_model: string | null; connection: string; downloads: number; review_count: number; avg_rating: number | null; is_certified: boolean; tags?: string[]; sensors?: { model: string; position: string; details: string | null }[]; preview_json?: unknown; reviews?: { review_id: number; rating: number; comment: string | null; user__nome: string }[] };
export type Access = { access_id: number; dataset_id: number; dataset_name: string; user_name: string; status: string; justification: string; price: number; decision_note: string | null; proof_path: string | null };
export const rating = (value: number | null) => value == null ? 'Sem avaliações' : `${value > 0 ? 'BOM' : value < 0 ? 'MAU' : 'NEUTRA'} · ${Number(value).toFixed(2).replace('.', ',')}`;
export const login = () => { window.location.href = `/accounts/login/?next=${encodeURIComponent(window.location.pathname + window.location.search)}`; };
