import { createContext, useContext, useState, type FormEvent, type ReactNode } from 'react';
import { Link } from 'react-router-dom';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import { api, ApiError, type Dataset, type User, rating } from './api';

export const UserContext = createContext<User | null>(null);
export const useUser = () => useContext(UserContext);
export function useData<T>(path: string, enabled = true) {
  return useQuery({ queryKey: [path], queryFn: () => api<T>(path), enabled, retry: false });
}
export function Load({ loading, error, children }: { loading: boolean; error: Error | null; children: ReactNode }) {
  if (loading) return <p role="status">A carregar…</p>;
  if (error) return <div className="notice error" role="alert">{error.message} <button onClick={() => window.location.reload()}>Tentar novamente</button></div>;
  return <>{children}</>;
}
export function Empty({ children }: { children: ReactNode }) { return <p className="notice">{children}</p>; }
export function Cards({ datasets }: { datasets: Dataset[] }) {
  if (!datasets.length) return <Empty>Não foram encontrados datasets. Experimente alterar a pesquisa.</Empty>;
  return <div className="cards">{datasets.map(d => <article className="card" key={d.dataset_id}><div className="row"><span className="badge">{d.visibility === 'publico' ? 'Público' : 'Privado'}</span>{d.is_certified && <span className="badge certified">✓ Certificado</span>}</div><h3><Link to={`/datasets/${d.dataset_id}`}>{d.name}</Link></h3><p className="muted">{d.description}</p><div className="meta"><Link to={`/contributors/${d.owner_id}`}>{d.owner_name}</Link><span>{rating(d.avg_rating)}</span><span>↓ {d.downloads}</span>{Number(d.price) > 0 && <strong>{Number(d.price).toFixed(2)} €</strong>}</div></article>)}</div>;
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
  return { run, busy, feedback: <>{error && <p className="notice error" role="alert">{error}</p>}{message && <p className="notice success" role="status">{message}</p>}</> };
}
export function FormAction({ onSubmit, children, label = 'Enviar' }: { onSubmit: (data: FormData) => Promise<unknown>; children: ReactNode; label?: string }) {
  const action = useAction();
  async function submit(e: FormEvent<HTMLFormElement>) { e.preventDefault(); const form = e.currentTarget; if (await action.run(() => onSubmit(new FormData(form)))) form.reset(); }
  return <form onSubmit={submit} className="form">{children}{action.feedback}<button disabled={action.busy}>{label}</button></form>;
}
export function RequireUser({ children }: { children: ReactNode }) {
  const user = useUser();
  return user ? <>{children}</> : <Empty>Inicie sessão para continuar. <a href="/accounts/login/">Entrar</a></Empty>;
}
export function isAuthError(error: unknown) { return error instanceof ApiError && error.status === 401; }
