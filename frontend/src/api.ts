export const base = '/api/v1';
export const notificationSince = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString();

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
export const put = <T,>(path: string, body: unknown) => api<T>(path, { method: 'PUT', body: JSON.stringify(body) });

export type User = {
  user_id: number;
  nome: string;
  email: string;
  roles: string[];
  flags: string[];
  affiliation: string | null;
  created_at?: string;
  last_login?: string | null;
};

export type PreviewJson = {
  columns?: string[];
  rows?: string[][];
  total_rows?: number;
  truncated?: boolean;
};

export type Review = {
  review_id: number;
  rating: number;
  comment: string | null;
  hidden?: boolean;
  created_at?: string;
  user__nome: string;
};

export type Dataset = {
  dataset_id: number;
  owner_id: number;
  owner_name: string;
  owner_affiliation: string | null;
  name: string;
  description: string;
  dataset_version: string;
  visibility: string;
  price: number;
  sample_rate: number | null;
  device_model: string | null;
  connection: string;
  downloads: number;
  review_count: number;
  reviews_bom?: number;
  reviews_neutra?: number;
  reviews_mau?: number;
  avg_rating: number | null;
  qualitative_label?: string;
  is_certified: boolean;
  preview_restricted?: boolean;
  tags?: string[];
  sensors?: { model: string; position: string; details: string | null }[];
  sensor_count?: number;
  preview_json?: PreviewJson | null;
  reviews?: Review[];
  created_at?: string;
  updated_at?: string;
  user_downloaded?: boolean;
  user_reviewed?: boolean;
  user_review_rating?: number | null;
  user_access_status?: string | null;
  user_certification_status?: string | null;
};

export type DatasetDraft = {
  draft_id: string;
  step: number;
  metadata: Record<string, string>;
  sensors: { model: string; position: string; details: string }[];
  upload_token: string | null;
  dataset_id?: number | null;
  dataset?: {
    dataset_id: number;
    name: string;
    dataset_version: string;
    description: string;
    visibility: string;
    price: string;
    sample_rate: string;
    device_model: string;
    connection: string;
    tags: string[];
    sensors: { model: string; position: string; details: string | null }[];
  } | null;
  real_data: boolean;
  accept_requests: boolean;
  updated_at: string;
  upload: {
    token: string;
    filename: string;
    valid: true;
    errors: [];
    warnings: string[];
    total_rows: number;
    preview_json: PreviewJson;
    quality: number;
    metrics: Record<string, unknown>;
  } | null;
};

export type Access = {
  access_id: number;
  dataset_id: number;
  dataset_name: string;
  user_id?: number;
  user_name: string;
  status: string;
  justification: string;
  price: number;
  decision_note: string | null;
  proof_path: string | null;
  requested_at?: string;
  decided_at?: string | null;
  decided_by?: number | null;
};

export const formatRating = (value: number | null | undefined) =>
  value == null ? '—' : Number(value).toFixed(2).replace('.', ',');

export const ratingLabel = (value: number | null | undefined) => {
  if (value == null) return 'Sem avaliações';
  if (value <= -0.34) return 'MAU';
  if (value >= 0.34) return 'BOM';
  return 'NEUTRA';
};

export const rating = (value: number | null | undefined) =>
  value == null ? 'Sem avaliações' : `${ratingLabel(value)} · ${formatRating(value)}`;

export type Tone = 'blue' | 'green' | 'orange' | 'red' | 'muted' | 'purple';

export const ratingTone = (value: number | null | undefined): Tone => {
  if (value == null) return 'muted';
  if (value <= -0.34) return 'red';
  if (value >= 0.34) return 'green';
  return 'orange';
};

export const visibilityTone = (visibility: string | null | undefined): Tone =>
  visibility === 'publico' ? 'blue' : 'purple';

export const datasetStatusTone = (status: string | null | undefined): Tone => {
  if (status === 'publicado') return 'green';
  if (status === 'escondido') return 'red';
  return 'blue';
};

export const accessStatusTone = (status: string | null | undefined): Tone => {
  if (status === 'aprovado') return 'green';
  if (status === 'rejeitado') return 'red';
  if (status === 'em_validacao') return 'blue';
  if (status === 'pendente') return 'orange';
  return 'muted';
};

export const accessStatusLabel = (status: string | null | undefined): string => {
  const labels: Record<string, string> = {
    pendente: 'Acesso pendente',
    em_validacao: 'Em validação',
    aprovado: 'Acesso aprovado',
    rejeitado: 'Acesso rejeitado',
  };
  return (status && labels[status]) || status || '';
};

export const certStatusTone = (status: string | null | undefined): Tone => {
  if (status === 'aprovado') return 'green';
  if (status === 'rejeitado') return 'red';
  if (status === 'pendente') return 'orange';
  return 'muted';
};

export const certStatusLabel = (status: string | null | undefined): string => {
  const labels: Record<string, string> = {
    aprovado: '✓ Certificada',
    pendente: 'Certificação pendente',
    rejeitado: 'Certificação rejeitada',
  };
  return (status && labels[status]) || status || '';
};

export const reportStatusTone = (status: string | null | undefined): Tone => {
  if (status === 'resolvido') return 'green';
  if (status === 'rejeitado') return 'red';
  if (status === 'em_analise') return 'blue';
  return 'orange';
};

export const flagTone = (flag: string | null | undefined): Tone => {
  if (flag === 'verificado') return 'green';
  if (flag === 'banido') return 'red';
  if (flag === 'suspenso') return 'purple';
  return 'orange';
};

export const auditActionTone = (action: string | null | undefined): Tone => {
  const key = (action ?? '').toLowerCase();
  if (/rejeit|banid|elimin|erro|falh/.test(key)) return 'red';
  if (/sinaliz|suspens|ocult|report|despublic/.test(key)) return 'orange';
  if (/aprov|criad|certific|resolvid|publicad|ativ/.test(key)) return 'green';
  return 'blue';
};

export const datasetIconTone = (dataset: Pick<Dataset, 'is_certified' | 'visibility'> & { status?: string }): Tone => {
  if (dataset.status === 'escondido') return 'red';
  if (dataset.is_certified) return 'green';
  if (dataset.visibility === 'privado') return 'purple';
  return 'blue';
};

export const formatNumber = (value: number | null | undefined) => {
  if (value == null) return '—';
  return String(Math.round(value)).replace(/\B(?=(\d{3})+(?!\d))/g, ' ');
};

export const formatPrice = (value: number | null | undefined) =>
  value == null ? '—' : `${Number(value).toFixed(2).replace('.', ',')} €`;

export const formatDate = (value: string | null | undefined) => {
  if (!value) return '—';
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return '—';
  return date.toLocaleDateString('pt-PT', { day: '2-digit', month: '2-digit', year: 'numeric' });
};

export const formatDateTime = (value: string | null | undefined) => {
  if (!value) return '—';
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return '—';
  return date.toLocaleString('pt-PT', { day: '2-digit', month: '2-digit', year: 'numeric', hour: '2-digit', minute: '2-digit' });
};

export const timeAgo = (value: string | null | undefined) => {
  if (!value) return '—';
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return '—';
  const diff = Date.now() - date.getTime();
  const minutes = Math.floor(diff / 60000);
  if (minutes < 1) return 'agora';
  if (minutes < 60) return `há ${minutes} min`;
  const hours = Math.floor(minutes / 60);
  if (hours < 24) return `há ${hours} h`;
  const days = Math.floor(hours / 24);
  if (days === 1) return 'ontem';
  if (days < 7) return `há ${days} d`;
  if (days < 30) return `há ${Math.floor(days / 7)} sem.`;
  return formatDate(value);
};

export const initials = (name: string | null | undefined) => {
  if (!name) return '?';
  const parts = name.trim().split(/\s+/).filter(Boolean);
  if (!parts.length) return '?';
  if (parts.length === 1) return parts[0].slice(0, 2).toUpperCase();
  return `${parts[0][0]}${parts[parts.length - 1][0]}`.toUpperCase();
};

export const login = () => {
  window.location.href = `/login/?next=${encodeURIComponent(window.location.pathname + window.location.search)}`;
};

export const signup = () => {
  window.location.href = `/login/?next=${encodeURIComponent(window.location.pathname + window.location.search)}`;
};

export const roleLabel = (role: string) => {
  const labels: Record<string, string> = {
    investigador: 'Investigador',
    contribuidor: 'Contribuidor',
    moderador: 'Moderador',
    admin: 'Admin',
  };
  return labels[role] ?? role;
};

export const flagLabel = (flag: string) => {
  const labels: Record<string, string> = {
    verificado: 'verificado',
    sinalizado: 'sinalizado',
    suspenso: 'suspenso',
    banido: 'banido',
  };
  return labels[flag] ?? flag;
};
