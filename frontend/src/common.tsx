import { createContext, useContext, useState, type FormEvent, type ReactNode } from 'react';
import { Link } from 'react-router-dom';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import {
  accessStatusLabel, accessStatusTone, api, ApiError, formatRating, initials, rating, ratingLabel, ratingTone,
  visibilityTone, type Dataset, type Tone, type User,
} from './api';

export const UserContext = createContext<User | null>(null);
export const useUser = () => useContext(UserContext);

export function useData<T>(path: string, enabled = true) {
  return useQuery({ queryKey: [path], queryFn: () => api<T>(path), enabled, retry: false });
}

export function Load({ loading, error, children }: { loading: boolean; error: Error | null; children: ReactNode }) {
  if (loading) return <p className="loading" role="status">A carregar…</p>;
  if (error) return <div className="notice error" role="alert">{error.message} <button className="btn ghost sm" onClick={() => window.location.reload()}>Tentar novamente</button></div>;
  return <>{children}</>;
}

export function Empty({ children }: { children: ReactNode }) {
  return <div className="empty-state">{children}</div>;
}

export function Avatar({ name, size = 28, tone = 'blue' }: { name: string | null | undefined; size?: number; tone?: 'blue' | 'green' | 'orange' }) {
  return (
    <span className={`avatar avatar-${tone}`} style={{ width: size, height: size, fontSize: Math.max(9, size * 0.36) }} aria-hidden="true">
      {initials(name)}
    </span>
  );
}

export function Pill({ children, tone = 'muted', className = '' }: { children: ReactNode; tone?: Tone; className?: string }) {
  return <span className={`pill pill-${tone} ${className}`}>{children}</span>;
}

export function RatingPill({ value, size = 'sm' }: { value: number | null | undefined; size?: 'sm' | 'md' }) {
  if (value == null) return <Pill tone="muted" className={`rating-pill ${size}`}>Sem avaliações</Pill>;
  return <Pill tone={ratingTone(value)} className={`rating-pill ${size}`}>{rating(value)}</Pill>;
}

export function ReviewGauge({ value, count, good = 0, neutral = 0, bad = 0 }: {
  value: number | null; count: number; good?: number; neutral?: number; bad?: number;
}) {
  const isEmpty = value == null;
  const position = isEmpty ? 50 : Math.max(0, Math.min(100, (value + 1) * 50));
  const tone = ratingTone(value);
  return (
    <div className={`review-gauge ${isEmpty ? 'is-empty' : ''}`} aria-label={`Avaliação média ${rating(value)}, ${count} reviews`}>
      <div className="review-gauge-labels">
        <span className="gauge-mau">MAU</span>
        <span className="gauge-bom">BOM</span>
      </div>
      <div className={`review-gauge-track ${isEmpty ? 'is-empty' : ''}`}>
        {!isEmpty && <span className={`review-gauge-marker marker-${tone}`} style={{ left: `${position}%` }} />}
      </div>
      <div className="review-gauge-value">
        <strong className={`tone-${tone}`}>{formatRating(value)}</strong><span>/ 1,00</span>
      </div>
      <small>{isEmpty ? 'Sem avaliações visíveis ainda' : `${count} reviews visíveis · ${good} boas · ${neutral} neutras · ${bad} más`}</small>
    </div>
  );
}

export function StatCard({ label, value, delta, tone = 'default', deltaTone = 'green' }: {
  label: string; value: ReactNode; delta?: ReactNode; tone?: 'default' | 'orange'; deltaTone?: 'green' | 'orange';
}) {
  return (
    <article className="stat-card">
      <span className="stat-label">{label}</span>
      <div className="stat-row">
        <strong className={tone === 'orange' ? 'text-orange' : ''}>{value}</strong>
        {delta != null && <span className={`stat-delta delta-${deltaTone}`}>{delta}</span>}
      </div>
    </article>
  );
}

export function Panel({ title, subtitle, action, children, className = '' }: {
  title?: ReactNode; subtitle?: ReactNode; action?: ReactNode; children: ReactNode; className?: string;
}) {
  return (
    <section className={`panel ${className}`}>
      {(title || action) && (
        <header className="panel-head">
          <div>
            {title && <h2>{title}</h2>}
            {subtitle && <p className="panel-sub">{subtitle}</p>}
          </div>
          {action}
        </header>
      )}
      {children}
    </section>
  );
}

export function Tabs({ items, active, onChange }: {
  items: { key: string; label: string; count?: number }[];
  active: string;
  onChange: (key: string) => void;
}) {
  return (
    <div className="tabs" role="tablist">
      {items.map(item => (
        <button
          key={item.key}
          role="tab"
          aria-selected={active === item.key}
          className={`tab ${active === item.key ? 'active' : ''}`}
          onClick={() => onChange(item.key)}
        >
          {item.label}{item.count != null ? ` ${item.count}` : ''}
        </button>
      ))}
    </div>
  );
}

export function Toggle({ checked, onChange, label, disabled }: {
  checked: boolean; onChange?: (value: boolean) => void; label?: string; disabled?: boolean;
}) {
  return (
    <button
      type="button"
      role="switch"
      aria-checked={checked}
      aria-label={label}
      disabled={disabled}
      className={`toggle ${checked ? 'on' : ''}`}
      onClick={() => onChange?.(!checked)}
    >
      <span />
    </button>
  );
}

export function Checkbox({ checked, onChange, label, disabled }: {
  checked: boolean; onChange?: (value: boolean) => void; label?: ReactNode; disabled?: boolean;
}) {
  return (
    <label className={`check ${disabled ? 'disabled' : ''}`}>
      <input type="checkbox" checked={checked} disabled={disabled} onChange={e => onChange?.(e.target.checked)} />
      {label && <span>{label}</span>}
    </label>
  );
}

export function Cards({ datasets }: { datasets: Dataset[] }) {
  if (!datasets.length) return <Empty>Não foram encontrados datasets. Experimente alterar a pesquisa.</Empty>;
  return (
    <div className="cards">
      {datasets.map(d => (
        <article className="card" key={d.dataset_id}>
          <div className="row wrap">
            <Pill tone={visibilityTone(d.visibility)}>{d.visibility === 'publico' ? 'Público' : 'Privado'}</Pill>
            {d.is_certified && <Pill tone="green">✓ Certificado</Pill>}
            {d.user_downloaded && <Pill tone="green">↓ Descarregado</Pill>}
            {d.user_reviewed && <Pill tone={ratingTone(d.user_review_rating)}>★ Avaliado</Pill>}
            {!d.user_downloaded && d.user_access_status && (
              <Pill tone={accessStatusTone(d.user_access_status)}>{accessStatusLabel(d.user_access_status)}</Pill>
            )}
          </div>
          <h3><Link to={`/datasets/${d.dataset_id}`}>{d.name}</Link></h3>
          <p className="muted">{d.description}</p>
          <div className="meta">
            <Link to={`/contributors/${d.owner_id}`}>{d.owner_name}</Link>
            <RatingPill value={d.avg_rating} />
            <span>↓ {d.downloads}</span>
            {Number(d.price) > 0 && <strong>{Number(d.price).toFixed(2).replace('.', ',')} €</strong>}
          </div>
        </article>
      ))}
    </div>
  );
}

export function useAction() {
  const client = useQueryClient();
  const [message, setMessage] = useState('');
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);
  async function run(fn: () => Promise<unknown>, success = 'Operação concluída.') {
    setBusy(true); setError(''); setMessage('');
    try { await fn(); setMessage(success); await client.invalidateQueries(); return true; }
    catch (e) { setError(e instanceof Error ? e.message : 'Erro inesperado.'); return false; }
    finally { setBusy(false); }
  }
  return {
    run, busy, message, error,
    feedback: (
      <>
        {error && <p className="notice error" role="alert">{error}</p>}
        {message && <p className="notice success" role="status">{message}</p>}
      </>
    ),
  };
}

export function FormAction({ onSubmit, children, label = 'Enviar', className = '' }: {
  onSubmit: (data: FormData) => Promise<unknown>; children: ReactNode; label?: string; className?: string;
}) {
  const action = useAction();
  async function submit(e: FormEvent<HTMLFormElement>) {
    e.preventDefault();
    const form = e.currentTarget;
    if (await action.run(() => onSubmit(new FormData(form)))) form.reset();
  }
  return (
    <form onSubmit={submit} className={`form ${className}`}>
      {children}
      {action.feedback}
      <button className="btn primary" disabled={action.busy}>{action.busy ? 'A processar…' : label}</button>
    </form>
  );
}

export function RequireUser({ children }: { children: ReactNode }) {
  const user = useUser();
  return user ? <>{children}</> : <Empty>Inicie sessão para continuar. <a href="/login/">Entrar</a></Empty>;
}

export function isAuthError(error: unknown) { return error instanceof ApiError && error.status === 401; }

export function ratingToneClass(value: number | null | undefined) {
  return `tone-${ratingTone(value)}`;
}

export function ratingText(value: number | null | undefined) {
  return value == null ? 'Sem avaliações' : `${ratingLabel(value)} · ${formatRating(value)}`;
}
