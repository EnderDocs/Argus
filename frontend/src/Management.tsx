import { useEffect, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import {
  AlertTriangle, Box, Check, ChevronRight, Eye, FileText,
  Lock, Search, Settings, Shield, Tag, Trash2, Users,
} from 'lucide-react';
import {
  accessStatusTone, auditActionTone, certStatusTone, datasetIconTone, datasetStatusTone,
  flagTone, formatDate, formatDateTime, formatNumber, formatPrice, formatRating, patch, post,
  remove, reportStatusTone, roleLabel, timeAgo, visibilityTone, type Access, type Dataset, type DatasetDraft,
  type User,
} from './api';
import {
  Avatar, Checkbox, Empty, FormAction, Load, Panel, Pill, RatingPill, RequireUser, StatCard,
  Tabs, Toggle, useAction, useData, useUser,
} from './common';

type ContributorStats = {
  total_datasets: number;
  published_datasets: number;
  downloads: number;
  avg_rating: number | null;
  pending_access: number;
  datasets: { dataset_id: number; name: string; dataset_version: string; visibility: string; status: string; price: string; updated_at: string; downloads?: number; avg_rating?: number | null }[];
};

function MiniAreaChart({ values, height = 150 }: { values: number[]; height?: number }) {
  const width = 720;
  const pad = 16;
  const max = Math.max(1, ...values);
  const points = values.map((value, index) => ({
    x: pad + (index * (width - pad * 2)) / Math.max(1, values.length - 1),
    y: height - pad - (value / max) * (height - pad * 2),
  }));
  const line = points.map(p => `${p.x.toFixed(1)},${p.y.toFixed(1)}`).join(' ');
  const area = points.length ? `${pad},${height - pad} ${line} ${points[points.length - 1].x.toFixed(1)},${height - pad}` : '';
  return (
    <svg className="area-chart" viewBox={`0 0 ${width} ${height}`} role="img" aria-label="Gráfico de área">
      {[0, 1, 2, 3, 4].map(i => (
        <line key={i} x1={pad} x2={width - pad} y1={pad + (i * (height - pad * 2)) / 4} y2={pad + (i * (height - pad * 2)) / 4} stroke="var(--border)" strokeWidth="1" />
      ))}
      {area && <polygon points={area} fill="rgba(59,130,246,0.12)" />}
      {line && <polyline points={line} fill="none" stroke="#3b82f6" strokeWidth="2" strokeLinejoin="round" strokeLinecap="round" />}
      {points.map((p, i) => <circle key={i} cx={p.x} cy={p.y} r="2.2" fill="#3b82f6" />)}
    </svg>
  );
}

export function ContributorDashboard() {
  const user = useUser();
  const { data, isLoading, error } = useData<ContributorStats>('/analytics/contributor', !!user?.roles.includes('contribuidor'));
  const pending = useData<Access[]>('/access/contributor', !!user?.roles.includes('contribuidor'));
  const datasets = data?.datasets ?? [];
  const action = useAction();

  const pendingList = (pending.data ?? []).filter(r => r.status === 'pendente');
  const datasetDownloadBars = useMemo(
    () => [...datasets].sort((a, b) => (b.downloads ?? 0) - (a.downloads ?? 0)).slice(0, 6),
    [datasets],
  );
  const maxDatasetDownloads = Math.max(1, ...datasetDownloadBars.map(d => d.downloads ?? 0));

  async function decide(accessId: number, decision: 'aprovado' | 'rejeitado') {
    const note = window.prompt(decision === 'aprovado' ? 'Nota de aprovação (obrigatória):' : 'Nota de rejeição (obrigatória):');
    if (!note || !note.trim()) return;
    await action.run(
      () => post(`/access/${accessId}/decision`, { decision, decision_note: note.trim() }),
      decision === 'aprovado' ? 'Pedido aprovado.' : 'Pedido rejeitado.',
    );
  }

  return (
    <RequireUser>
      <div className="page-inner">
        <div className="page-title row-between">
          <div>
            <h1>Dashboard do contribuidor</h1>
            <p>Resumo da atividade dos teus datasets · últimos 30 dias</p>
          </div>
          <div className="row">
            <Link className="btn ghost" to="/">Ver catálogo</Link>
            <Link className="btn primary" to="/upload">+ Submeter</Link>
          </div>
        </div>
        {!user?.roles.includes('contribuidor') ? <Empty>Esta página é apenas para contribuidores.</Empty> : (
          <Load loading={isLoading} error={error}>
            {data && (
              <>
                <div className="stats-grid four">
                  <StatCard label="Datasets publicados" value={data.total_datasets} delta={`${data.published_datasets} publicados`} />
                  <StatCard label="Downloads totais" value={formatNumber(data.downloads)} delta="acumulados" />
                  <StatCard label="Pedidos pendentes" value={data.pending_access} delta="a decidir" tone="orange" deltaTone="orange" />
                  <StatCard label="Avaliação média" value={formatRating(data.avg_rating)} delta="reviews visíveis" />
                </div>

                <div className="dashboard-grid">
                  <Panel title="Downloads por dataset" subtitle="Dados reais acumulados por dataset publicado">
                    {datasetDownloadBars.length ? (
                      <div className="role-bars">
                        {datasetDownloadBars.map(ds => (
                          <div className="role-bar" key={ds.dataset_id}>
                            <div className="row-between">
                              <span className="muted small">{ds.name}</span>
                              <strong>{formatNumber(ds.downloads ?? 0)}</strong>
                            </div>
                            <div className="bar-track">
                              <span style={{ width: `${Math.max(4, ((ds.downloads ?? 0) / maxDatasetDownloads) * 100)}%`, background: '#3b82f6' }} />
                            </div>
                          </div>
                        ))}
                      </div>
                    ) : <Empty>Sem dados de downloads registados.</Empty>}
                  </Panel>
                  <Panel
                    title="Pedidos de acesso pendentes"
                    subtitle="Decide os pedidos a datasets privados gratuitos"
                    action={<Link className="link-blue small" to="/contributor/access-requests">Ver todos</Link>}
                  >
                    {pendingList.length ? pendingList.slice(0, 3).map(request => (
                      <div className="pending-request" key={request.access_id}>
                        <Avatar name={request.user_name} size={28} />
                        <div className="pending-request-main">
                          <strong>{request.user_name}</strong>
                          <span className="muted small">{request.dataset_name}</span>
                        </div>
                        <span className="muted small">{timeAgo(request.requested_at)}</span>
                        <Link className="btn ghost xs" to="/contributor/access-requests">Ver</Link>
                        <button className="btn success xs" onClick={() => void decide(request.access_id, 'aprovado')}>OK</button>
                      </div>
                    )) : <Empty>Sem pedidos pendentes.</Empty>}
                  </Panel>
                </div>
                {action.feedback}

              </>
            )}
          </Load>
        )}
      </div>
    </RequireUser>
  );
}

export function ContributorDraftsPage() {
  const user = useUser();
  const { data, isLoading, error } = useData<DatasetDraft[]>('/datasets/drafts', !!user?.roles.includes('contribuidor'));
  const action = useAction();

  async function deleteDraft(draftId: string) {
    if (!window.confirm('Eliminar este rascunho e o CSV em staging?')) return;
    await action.run(() => remove(`/datasets/drafts/${draftId}`), 'Rascunho eliminado.');
  }

  return (
    <RequireUser>
      <div className="page-inner">
        <div className="page-title row-between">
          <div><h1>Os meus rascunhos</h1><p>Continua submissões guardadas, incluindo CSVs já validados.</p></div>
          <Link className="btn primary" to="/upload">+ Novo dataset</Link>
        </div>
        {!user?.roles.includes('contribuidor') ? <Empty>Esta página é apenas para contribuidores.</Empty> : (
          <Load loading={isLoading} error={error}>
            {action.feedback}
            {data?.length ? (
              <Panel title="Rascunhos guardados" subtitle={`${data.length} rascunho(s)`}>
                <div className="table-scroll">
                  <table className="data-table">
                    <thead><tr><th>RASCUNHO</th><th>PASSO</th><th>FICHEIRO</th><th>GUARDADO</th><th className="right">AÇÕES</th></tr></thead>
                    <tbody>{data.map(draft => (
                      <tr key={draft.draft_id}>
                        <td>{draft.metadata.name?.trim() || 'Dataset sem nome'}{draft.dataset_id ? <span className="muted small"> · atualização</span> : null}</td>
                        <td>{draft.step}/4</td>
                        <td>{draft.upload?.filename ?? 'Ainda sem CSV validado'}</td>
                        <td className="muted">{timeAgo(draft.updated_at)}</td>
                        <td className="right"><div className="row end">
                          <Link className="btn primary xs" to={`/upload/draft/${draft.draft_id}`}>Continuar</Link>
                          <button className="btn ghost xs" onClick={() => void deleteDraft(draft.draft_id)}>Eliminar</button>
                        </div></td>
                      </tr>
                    ))}</tbody>
                  </table>
                </div>
              </Panel>
            ) : <Empty>Ainda não tens rascunhos guardados.</Empty>}
          </Load>
        )}
      </div>
    </RequireUser>
  );
}

export function ContributorDatasetsPage() {
  const user = useUser();
  const { data, isLoading, error } = useData<ContributorStats>('/analytics/contributor', !!user?.roles.includes('contribuidor'));
  const [filter, setFilter] = useState('');
  const [sort, setSort] = useState<'recent' | 'name'>('recent');
  const datasets = data?.datasets ?? [];
  const filtered = useMemo(() => {
    const list = datasets.filter(dataset => dataset.name.toLowerCase().includes(filter.toLowerCase()));
    return sort === 'name' ? [...list].sort((a, b) => a.name.localeCompare(b.name)) : list;
  }, [datasets, filter, sort]);

  return (
    <RequireUser>
      <div className="page-inner">
        <div className="page-title row-between">
          <div>
            <h1>Os meus datasets</h1>
            <p>Gere os datasets que submeteste</p>
          </div>
          <Link className="btn primary" to="/upload">+ Submeter</Link>
        </div>
        {!user?.roles.includes('contribuidor') ? <Empty>Esta página é apenas para contribuidores.</Empty> : (
          <Load loading={isLoading} error={error}>
            {data && (
              <Panel
                title="Os meus datasets"
                subtitle={`${datasets.length} datasets · ${data.published_datasets} publicados`}
                action={
                  <div className="row">
                    <div className="input-icon"><Search size={14} /><input value={filter} onChange={e => setFilter(e.target.value)} placeholder="Filtrar…" /></div>
                    <button className="btn ghost sm" onClick={() => setSort(sort === 'recent' ? 'name' : 'recent')}>Ordenar</button>
                  </div>
                }
              >
                {filtered.length ? (
                  <div className="table-scroll">
                    <table className="data-table">
                      <thead><tr><th>DATASET</th><th>VISIBILIDADE</th><th>ESTADO</th><th>DOWNLOADS</th><th>AVALIAÇÃO</th><th>ATUALIZADO</th><th className="right">AÇÕES</th></tr></thead>
                      <tbody>
                        {filtered.map(dataset => (
                          <tr key={dataset.dataset_id}>
                            <td>
                              <div className="row-inline">
                                <div className={`dataset-icon tone-${datasetIconTone({ is_certified: false, visibility: dataset.visibility, status: dataset.status })}`}><Box size={15} /></div>
                                <div>
                                  <Link to={`/datasets/${dataset.dataset_id}`} className="dataset-name">{dataset.name}</Link>
                                  <span className="muted small">{dataset.dataset_version}{Number(dataset.price) > 0 ? ` · ${formatPrice(Number(dataset.price))}` : ''}</span>
                                </div>
                              </div>
                            </td>
                            <td><Pill tone={visibilityTone(dataset.visibility)}>{dataset.visibility === 'publico' ? 'público' : 'privado'}</Pill></td>
                            <td><Pill tone={datasetStatusTone(dataset.status)}>{dataset.status}</Pill></td>
                            <td>{formatNumber(dataset.downloads ?? 0)}</td>
                            <td><RatingPill value={dataset.avg_rating ?? null} /></td>
                            <td className="muted">{timeAgo(dataset.updated_at)}</td>
                            <td className="right">
                              <div className="row end">
                                <Link className="icon-btn" to={`/datasets/${dataset.dataset_id}`} aria-label="Ver"><Eye size={15} /></Link>
                                <Link className="icon-btn" to={`/upload/${dataset.dataset_id}`} aria-label="Nova versão"><Settings size={15} /></Link>
                              </div>
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                ) : <Empty>Ainda não publicaste datasets. Submete o primeiro para começar.</Empty>}
              </Panel>
            )}
          </Load>
        )}
      </div>
    </RequireUser>
  );
}

export function ContributorAccessPage() {
  const user = useUser();
  const requests = useData<Access[]>('/access/contributor', !!user?.roles.includes('contribuidor'));
  const [tab, setTab] = useState('pendente');
  const [query, setQuery] = useState('');
  const [datasetFilter, setDatasetFilter] = useState('');
  const [sort, setSort] = useState<'recent' | 'old'>('recent');
  const [notes, setNotes] = useState<Record<number, string>>({});
  const action = useAction();

  const all = requests.data ?? [];
  const counts = {
    pendente: all.filter(r => r.status === 'pendente').length,
    aprovado: all.filter(r => r.status === 'aprovado').length,
    rejeitado: all.filter(r => r.status === 'rejeitado').length,
    todos: all.length,
  };
  const datasetNames = [...new Set(all.map(r => r.dataset_name))];
  const filtered = useMemo(() => {
    let list = all.filter(r => (tab === 'todos' ? true : r.status === tab));
    if (query) list = list.filter(r => `${r.user_name} ${r.dataset_name}`.toLowerCase().includes(query.toLowerCase()));
    if (datasetFilter) list = list.filter(r => r.dataset_name === datasetFilter);
    return sort === 'recent'
      ? [...list].sort((a, b) => Date.parse(b.requested_at ?? '') - Date.parse(a.requested_at ?? ''))
      : [...list].sort((a, b) => Date.parse(a.requested_at ?? '') - Date.parse(b.requested_at ?? ''));
  }, [all, tab, query, datasetFilter, sort]);

  async function decide(accessId: number, decision: 'aprovado' | 'rejeitado') {
    const note = (notes[accessId] ?? '').trim();
    if (!note) {
      await action.run(() => Promise.reject(new Error('A nota de decisão é obrigatória.')), '');
      return;
    }
    const ok = await action.run(
      () => post(`/access/${accessId}/decision`, { decision, decision_note: note }),
      decision === 'aprovado' ? 'Pedido aprovado.' : 'Pedido rejeitado.',
    );
    if (ok) setNotes(prev => ({ ...prev, [accessId]: '' }));
  }

  return (
    <RequireUser>
      <div className="page-inner">
        <div className="page-title">
          <h1>Pedidos de acesso</h1>
          <p>Aprova ou rejeita pedidos aos teus datasets privados gratuitos</p>
        </div>
        {!user?.roles.includes('contribuidor') ? <Empty>Esta página é apenas para contribuidores.</Empty> : (
          <>
            <Tabs
              active={tab}
              onChange={setTab}
              items={[
                { key: 'pendente', label: 'Pendentes', count: counts.pendente },
                { key: 'aprovado', label: 'Aprovados', count: counts.aprovado },
                { key: 'rejeitado', label: 'Rejeitados', count: counts.rejeitado },
                { key: 'todos', label: 'Todos', count: counts.todos },
              ]}
            />
            <div className="toolbar">
              <div className="input-icon"><Search size={14} /><input value={query} onChange={e => setQuery(e.target.value)} placeholder="Pesquisar investigador…" /></div>
              <select value={datasetFilter} onChange={e => setDatasetFilter(e.target.value)} aria-label="Dataset">
                <option value="">Todos os datasets</option>
                {datasetNames.map(name => <option key={name} value={name}>{name}</option>)}
              </select>
              <select value={sort} onChange={e => setSort(e.target.value as 'recent' | 'old')} aria-label="Ordenar">
                <option value="recent">Mais recentes</option>
                <option value="old">Mais antigos</option>
              </select>
              <span className="toolbar-note orange">{counts.pendente} pedidos por decidir</span>
            </div>
            {action.feedback}
            <Load loading={requests.isLoading} error={requests.error}>
              <Panel>
                {filtered.length ? (
                  <div className="table-scroll">
                    <table className="data-table">
                      <thead><tr><th>INVESTIGADOR</th><th>DATASET</th><th>JUSTIFICAÇÃO</th><th>PEDIDO</th><th>ESTADO</th><th className="right">AÇÕES</th></tr></thead>
                      <tbody>
                        {filtered.map(request => (
                          <tr key={request.access_id}>
                            <td>
                              <div className="row-inline">
                                <Avatar name={request.user_name} size={28} />
                                <div><strong>{request.user_name}</strong><span className="muted small">investigador</span></div>
                              </div>
                            </td>
                            <td>
                              <Link to={`/datasets/${request.dataset_id}`} className="link-blue">{request.dataset_name}</Link>
                              <span className="muted small block">privado · gratuito</span>
                            </td>
                            <td className="muted">{request.justification}</td>
                            <td className="muted">{timeAgo(request.requested_at)}</td>
                            <td><Pill tone={accessStatusTone(request.status)}>{request.status}</Pill></td>
                            <td className="right">
                              {request.status === 'pendente' ? (
                                <div className="row end" style={{ gap: 6, flexWrap: 'wrap' }}>
                                  <input
                                    className="inline-input"
                                    style={{ minWidth: 160 }}
                                    value={notes[request.access_id] ?? ''}
                                    onChange={e => setNotes(prev => ({ ...prev, [request.access_id]: e.target.value }))}
                                    placeholder="Nota de decisão (obrigatória)…"
                                    aria-label="Nota de decisão"
                                  />
                                  <button className="btn success xs" onClick={() => void decide(request.access_id, 'aprovado')}>Aprovar</button>
                                  <button className="btn danger xs" onClick={() => void decide(request.access_id, 'rejeitado')}>Rejeitar</button>
                                </div>
                              ) : (
                                <details className="inline-details">
                                  <summary className="btn ghost xs">Ver decisão</summary>
                                  <div className="popover">
                                    <p className="muted small">{request.decision_note || 'Sem nota de decisão.'}</p>
                                    {request.decided_at && <small className="muted">{formatDateTime(request.decided_at)}</small>}
                                  </div>
                                </details>
                              )}
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                ) : <Empty>Não há pedidos para os teus datasets privados gratuitos.</Empty>}
              </Panel>
            </Load>
            <div className="info-banner">
              <AlertTriangle size={16} className="orange" />
              <div>
                <strong>Datasets públicos não geram pedidos de acesso — o download é direto.</strong>
                <p className="muted small">Pedidos a datasets pagos são validados pelo moderador após comprovativo.</p>
              </div>
              <Link className="link-blue small" to="/about">Saber mais</Link>
            </div>
          </>
        )}
      </div>
    </RequireUser>
  );
}

type AdminAnalytics = {
  total_users: number; suspended_users: number; flagged_users: number;
  total_datasets: number; published_datasets: number; total_downloads: number;
  open_reports: number; pending_certifications: number; pending_payments: number;
  storage_bytes?: number;
  roles: { role: string; total: number }[];
  monthly_downloads: { year_month: string; total_downloads: number; unique_users: number; active_datasets: number }[];
};

function formatBytes(bytes: number): string {
  if (bytes < 1024) return `${bytes} B`;
  if (bytes < 1024 * 1024) return `${(bytes / 1024).toFixed(1).replace('.', ',')} KB`;
  if (bytes < 1024 * 1024 * 1024) return `${(bytes / (1024 * 1024)).toFixed(2).replace('.', ',')} MB`;
  return `${(bytes / (1024 * 1024 * 1024)).toFixed(2).replace('.', ',')} GB`;
}

export function AdminPage() {
  const user = useUser();
  const isAdmin = !!user?.roles.includes('admin');
  const isModerator = !!user?.roles.includes('moderador');
  const canView = isAdmin || isModerator;
  const dashboard = useData<AdminAnalytics>('/analytics/admin', canView);

  const roleColors: Record<string, string> = { investigador: '#3b82f6', contribuidor: '#fb923c', moderador: '#10b981', admin: '#f87171' };
  const maxRole = Math.max(1, ...(dashboard.data?.roles ?? []).map(r => r.total));
  const totalAssignments = (dashboard.data?.roles ?? []).reduce((sum, r) => sum + r.total, 0);

  const monthlyDownloads = dashboard.data?.monthly_downloads ?? [];
  const chartValues = useMemo(
    () => monthlyDownloads.map(m => m.total_downloads),
    [monthlyDownloads],
  );

  return (
    <RequireUser>
      <div className="page-inner">
        <div className="page-title row-between">
          <div>
            <h1>{isAdmin ? 'Painel de administração' : 'Visão geral da plataforma'}</h1>
            <p>{isAdmin ? 'Estado global da plataforma Argus' : 'Métricas da plataforma em modo de leitura'}</p>
          </div>
        </div>
        {!canView ? <Empty>Esta página é apenas para administradores e moderadores.</Empty> : (
          <Load loading={dashboard.isLoading} error={dashboard.error}>
            {dashboard.data && (
              <>
                <div className="stats-grid five">
                  <StatCard label="Utilizadores" value={formatNumber(dashboard.data.total_users)} delta={`${dashboard.data.flagged_users} sinalizados`} />
                  <StatCard label="Datasets" value={formatNumber(dashboard.data.published_datasets)} delta={`${dashboard.data.total_datasets} total`} />
                  <StatCard label="Downloads" value={formatNumber(dashboard.data.total_downloads)} delta="acumulados" />
                  <StatCard label="Reports abertos" value={dashboard.data.open_reports} delta="a rever" tone="orange" deltaTone="orange" />
                  <StatCard label="Certificações" value={dashboard.data.pending_certifications} delta="pendentes" tone="orange" deltaTone="orange" />
                </div>

                <div className="dashboard-grid">
                  <Panel title="Downloads mensais" subtitle="Evolução real registada (vw_monthly_downloads)">
                    {monthlyDownloads.length ? (
                      <>
                        {monthlyDownloads.length >= 2 ? (
                          <MiniAreaChart values={chartValues} />
                        ) : null}
                        <div className="row-between" style={{ marginTop: 8, gap: 8, flexWrap: 'wrap' }}>
                          {monthlyDownloads.map(m => (
                            <span key={m.year_month} className="muted small mono">
                              {m.year_month}: <strong>{formatNumber(m.total_downloads)}</strong>
                            </span>
                          ))}
                        </div>
                      </>
                    ) : <Empty>Sem dados de downloads registados.</Empty>}
                  </Panel>
                  <Panel title="Distribuição por role" subtitle={`${formatNumber(dashboard.data.total_users)} contas · ${formatNumber(totalAssignments)} atribuições (roles acumuláveis)`}>
                    <div className="role-bars">
                      {dashboard.data.roles.map(role => (
                        <div className="role-bar" key={role.role}>
                          <div className="row-between"><span className="muted small">{roleLabel(role.role)}</span><strong>{formatNumber(role.total)}</strong></div>
                          <div className="bar-track"><span style={{ width: `${Math.max(4, (role.total / maxRole) * 100)}%`, background: roleColors[role.role] ?? '#3b82f6' }} /></div>
                        </div>
                      ))}
                    </div>
                    <p className="muted small">Um utilizador pode acumular roles (ex.: investigador + contribuidor).</p>
                  </Panel>
                </div>

                <Panel title={isAdmin ? 'Ações administrativas' : 'Filas de moderação'}>
                  <div className="quick-actions">
                    {isAdmin && (
                      <>
                        <Link to="/admin/users"><Users size={15} /> Gerir utilizadores e permissões <ChevronRight size={15} /></Link>
                        <Link to="/admin/tags"><Tag size={15} /> Gerir tags <ChevronRight size={15} /></Link>
                        <Link to="/admin/audit"><FileText size={15} /> Consultar registo de auditoria <ChevronRight size={15} /></Link>
                      </>
                    )}
                    {isModerator && (
                      <>
                        <Link to="/moderation"><AlertTriangle size={15} /> Moderar reports ({dashboard.data.open_reports}) <ChevronRight size={15} /></Link>
                        <Link to="/moderation/certifications"><Check size={15} /> Validar certificações ({dashboard.data.pending_certifications}) <ChevronRight size={15} /></Link>
                        <Link to="/moderation/payments"><Lock size={15} /> Validar pagamentos ({dashboard.data.pending_payments}) <ChevronRight size={15} /></Link>
                      </>
                    )}
                  </div>
                  {isAdmin && dashboard.data.storage_bytes !== undefined && (
                    <div className="storage-row">
                      <div className="row-between">
                        <span className="muted small">Armazenamento utilizado (storage/)</span>
                        <span className="muted small">{formatBytes(dashboard.data.storage_bytes)}</span>
                      </div>
                    </div>
                  )}
                </Panel>
              </>
            )}
          </Load>
        )}
      </div>
    </RequireUser>
  );
}

const roles = ['investigador', 'contribuidor', 'moderador', 'admin'];
const flags = ['suspenso', 'banido', 'verificado', 'sinalizado'];

export function AdminUsersPage() {
  const user = useUser();
  const users = useData<User[]>('/users', !!user?.roles.includes('admin'));
  const [query, setQuery] = useState('');
  const [roleFilter, setRoleFilter] = useState('todos');
  const [flagFilter, setFlagFilter] = useState('todas');
  const [showInvite, setShowInvite] = useState(false);
  const action = useAction();

  const filtered = useMemo(() => {
    let list = users.data ?? [];
    if (query) list = list.filter(u => `${u.nome} ${u.email} ${u.affiliation || ''}`.toLowerCase().includes(query.toLowerCase()));
    if (roleFilter !== 'todos') list = list.filter(u => u.roles.includes(roleFilter));
    if (flagFilter !== 'todas') list = list.filter(u => u.flags.includes(flagFilter));
    return list;
  }, [users.data, query, roleFilter, flagFilter]);

  const counts = useMemo(() => {
    const list = users.data ?? [];
    return {
      total: list.length,
      contributors: list.filter(u => u.roles.includes('contribuidor')).length,
      moderators: list.filter(u => u.roles.includes('moderador')).length,
    };
  }, [users.data]);

  async function toggleFlag(target: User, flag: string) {
    if (target.user_id === user?.user_id && (flag === 'suspenso' || flag === 'banido')) return;
    const adding = !target.flags.includes(flag);
    if (adding && (flag === 'suspenso' || flag === 'banido')) {
      if (!window.confirm(`Tens a certeza que queres marcar “${target.nome}” como ${flag}?`)) return;
    }
    const next = adding ? [...target.flags, flag] : target.flags.filter(f => f !== flag);
    await action.run(() => patch(`/users/${target.user_id}`, { flags: next }), 'Flags atualizadas.');
  }

  async function toggleRole(target: User, role: string) {
    if (target.user_id === user?.user_id) return;
    const next = target.roles.includes(role) ? target.roles.filter(r => r !== role) : [...target.roles, role];
    if (!next.length) return;
    await action.run(() => patch(`/users/${target.user_id}`, { roles: next }), 'Roles atualizados.');
  }

  return (
    <RequireUser>
      <div className="page-inner">
        <div className="page-title row-between">
          <div>
            <h1>Utilizadores &amp; permissões</h1>
            <p>{formatNumber(counts.total)} contas · {counts.contributors} contribuidores · {counts.moderators} moderadores</p>
          </div>
          <button className="btn primary" onClick={() => setShowInvite(v => !v)}>+ Convidar</button>
        </div>
        {!user?.roles.includes('admin') ? <Empty>Esta página é apenas para administradores.</Empty> : (
          <>
            {showInvite && (
              <Panel title="Criar utilizador" className="mb">
                <FormAction onSubmit={form => post('/users', {
                  nome: form.get('nome'), email: form.get('email'), affiliation: form.get('affiliation'),
                  password: form.get('password'), roles: ['investigador'],
                })} label="Criar utilizador">
                  <div className="grid-two">
                    <label>Nome<input name="nome" required /></label>
                    <label>E-mail<input name="email" type="email" required /></label>
                    <label>Afiliação<input name="affiliation" /></label>
                    <label>Password inicial<input name="password" type="password" minLength={8} required /></label>
                  </div>
                </FormAction>
              </Panel>
            )}
            <div className="toolbar">
              <div className="input-icon"><Search size={14} /><input value={query} onChange={e => setQuery(e.target.value)} placeholder="Nome, email ou afiliação…" /></div>
              <div className="chips">
                {['todos', ...roles].map(role => (
                  <button key={role} className={`chip ${roleFilter === role ? 'active' : ''}`} onClick={() => setRoleFilter(role)}>{role === 'todos' ? 'Todos' : roleLabel(role)}</button>
                ))}
              </div>
              <select value={flagFilter} onChange={e => setFlagFilter(e.target.value)} aria-label="Flags">
                <option value="todas">Flags: todas</option>
                {flags.map(flag => <option key={flag} value={flag}>{flag}</option>)}
              </select>
            </div>
            {action.feedback}
            <Load loading={users.isLoading} error={users.error}>
              <Panel>
                {filtered.length ? (
                  <div className="table-scroll">
                    <table className="data-table">
                      <thead><tr><th>UTILIZADOR</th><th>ROLE</th><th>FLAGS</th><th>AFILIAÇÃO</th><th>REGISTO</th><th className="right">AÇÕES</th></tr></thead>
                      <tbody>
                        {filtered.map(item => (
                          <tr key={item.user_id}>
                            <td>
                              <div className="row-inline">
                                <Avatar name={item.nome} size={28} />
                                <div><strong>{item.nome}</strong><span className="muted small">{item.email}</span></div>
                              </div>
                            </td>
                            <td>
                              <div className="row wrap">
                                {roles.map(role => {
                                  const active = item.roles.includes(role);
                                  const isSelf = item.user_id === user.user_id;
                                  const disabled = isSelf || (active && item.roles.length === 1);
                                  return (
                                    <button
                                      key={role}
                                      className="pill-btn"
                                      style={{ opacity: active ? 1 : 0.45 }}
                                      onClick={() => void toggleRole(item, role)}
                                      disabled={disabled}
                                      title={isSelf ? 'Não podes alterar os teus próprios roles' : active ? `Remover ${role}` : `Atribuir ${role}`}
                                    >
                                      <Pill tone={active ? (role === 'investigador' ? 'blue' : role === 'contribuidor' ? 'orange' : role === 'moderador' ? 'green' : 'red') : 'muted'}>
                                        {active ? role : `+ ${role}`}
                                      </Pill>
                                    </button>
                                  );
                                })}
                              </div>
                            </td>
                            <td>
                              <div className="row wrap">
                                {item.flags.length ? item.flags.map(flag => (
                                  <button key={flag} className="pill-btn" onClick={() => void toggleFlag(item, flag)} title={`Remover flag ${flag}`}>
                                    <Pill tone={flagTone(flag)}>{flag} ×</Pill>
                                  </button>
                                )) : null}
                                {flags.filter(flag => !item.flags.includes(flag)).map(flag => (
                                  <button key={flag} className="pill-btn" onClick={() => void toggleFlag(item, flag)} title={`Adicionar flag ${flag}`}>
                                    <Pill tone="muted">+ {flag}</Pill>
                                  </button>
                                ))}
                              </div>
                            </td>
                            <td className="muted">{item.affiliation || '—'}</td>
                            <td className="muted">{formatDate(item.created_at)}</td>
                            <td className="right">
                              <div className="row end">
                                <button
                                  className="icon-btn"
                                  title={item.user_id === user.user_id ? 'Não podes suspender a tua própria conta' : 'Suspender / reativar'}
                                  disabled={item.user_id === user.user_id}
                                  onClick={() => void toggleFlag(item, 'suspenso')}
                                >
                                  <Shield size={15} />
                                </button>
                                <button
                                  className="icon-btn danger-icon"
                                  title={item.user_id === user.user_id ? 'Não podes remover a tua própria conta' : 'Remover utilizador (anonimizar)'}
                                  disabled={item.user_id === user.user_id}
                                  onClick={() => {
                                    if (window.confirm(`Anonimizar “${item.nome}”? A conta deixará de poder iniciar sessão; os datasets e dados associados serão preservados.`)) {
                                      void action.run(() => remove(`/users/${item.user_id}`), 'Utilizador removido e anonimizado.');
                                    }
                                  }}
                                ><Trash2 size={15} /></button>
                              </div>
                            </td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </div>
                ) : <Empty>Não foram encontrados utilizadores.</Empty>}
              </Panel>
            </Load>
            <div className="info-banner">
              <Shield size={16} className="blue" />
              <div>
                <strong>Roles são acumuláveis e só o admin os atribui ou revoga (ex.: dar Contribuidor a um Investigador).</strong>
                <p className="muted small">Ações sensíveis (banir, promover a admin) ficam registadas com autor e data.</p>
              </div>
            </div>
          </>
        )}
      </div>
    </RequireUser>
  );
}

type ReportItem = {
  report_id: number; dataset_id: number | null; dataset_owner_id: number | null;
  dataset_name: string | null; target_user_id: number | null; target_user_name: string | null;
  reporter_name: string; category: string; description: string; status: string;
  resolution_note?: string | null; resolved_at?: string | null; created_at: string;
};

export function ModerationPage() {
  const user = useUser();
  const action = useAction();
  const reports = useData<ReportItem[]>('/moderation/reports?include_closed=true', !!user?.roles.includes('moderador'));
  const [tab, setTab] = useState('aberto');
  const [query, setQuery] = useState('');
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [note, setNote] = useState('');
  const [flagUser, setFlagUser] = useState(false);
  const [unpublish, setUnpublish] = useState(false);

  const all = reports.data ?? [];
  const counts = {
    aberto: all.filter(r => r.status === 'aberto').length,
    em_analise: all.filter(r => r.status === 'em_analise').length,
    resolvido: all.filter(r => r.status === 'resolvido').length,
    rejeitado: all.filter(r => r.status === 'rejeitado').length,
  };
  const filtered = useMemo(() => {
    let list = all.filter(r => (tab === 'todos' ? true : r.status === tab));
    if (query) list = list.filter(r => `${r.report_id} ${r.dataset_name || ''} ${r.target_user_name || ''} ${r.reporter_name}`.toLowerCase().includes(query.toLowerCase()));
    return list;
  }, [all, tab, query]);
  const selected = filtered.find(r => r.report_id === selectedId) ?? filtered[0] ?? null;

  async function decide(decision: 'resolvido' | 'rejeitado') {
    if (!selected) return;
    if (!note.trim()) { await action.run(() => Promise.reject(new Error('A nota de resolução é obrigatória.')), ''); return; }
    if (decision === 'resolvido' && unpublish && selected.dataset_id) {
      if (!window.confirm(`Confirmas esconder/despublicar o dataset “${selected.dataset_name}”?`)) return;
    }
    const ok = await action.run(
      () => post(`/moderation/reports/${selected.report_id}/decision`, { decision, resolution_note: note, unpublish }),
      decision === 'resolvido' ? 'Report resolvido.' : 'Report rejeitado.',
    );
    if (ok) {
      setNote('');
      setUnpublish(false);
    }
  }

  async function markInReview() {
    if (!selected) return;
    await action.run(() => post(`/moderation/reports/${selected.report_id}/review`, {}), 'Report marcado em análise.');
  }

  async function signalUser() {
    if (!selected?.target_user_id) return;
    await action.run(() => post(`/moderation/users/${selected.target_user_id}/flag`, {}), 'Utilizador sinalizado para decisão do administrador.');
  }

  const categoryTone = (category: string) => (category === 'ficheiro_corrompido' || category === 'comportamento' ? 'red' : 'orange');

  return (
    <RequireUser>
      <div className="page-inner">
        <div className="page-title">
          <h1>Moderação de reports</h1>
          <p>Denúncias de datasets e sinalizações de utilizadores</p>
        </div>
        {!user?.roles.includes('moderador') ? <Empty>Esta página é apenas para moderadores.</Empty> : (
          <>
            <Tabs
              active={tab}
              onChange={setTab}
              items={[
                { key: 'aberto', label: 'Abertos', count: counts.aberto },
                { key: 'em_analise', label: 'Em análise', count: counts.em_analise },
                { key: 'resolvido', label: 'Resolvidos', count: counts.resolvido },
                { key: 'rejeitado', label: 'Rejeitados', count: counts.rejeitado },
              ]}
            />
            {action.feedback}
            <Load loading={reports.isLoading} error={reports.error}>
              <div className="split-layout">
                <Panel className="list-panel">
                  <div className="input-icon"><Search size={14} /><input value={query} onChange={e => setQuery(e.target.value)} placeholder="Pesquisar report, dataset ou utilizador…" /></div>
                  <div className="select-list">
                    {filtered.length ? filtered.map(report => (
                      <button key={report.report_id} className={`select-item ${selected?.report_id === report.report_id ? 'active' : ''}`} onClick={() => setSelectedId(report.report_id)}>
                        <div className="row-between">
                          <span className="mono muted small">R-{report.report_id}</span>
                          <span className="muted small">{timeAgo(report.created_at)}</span>
                        </div>
                        <div className="row wrap">
                          <Pill tone={categoryTone(report.category)}>{report.category}</Pill>
                          <Pill tone={reportStatusTone(report.status)}>{report.status}</Pill>
                        </div>
                        <div className="row-inline">
                          {report.dataset_id ? <Box size={14} className="blue" /> : <Users size={14} className="blue" />}
                          <strong>{report.dataset_name || report.target_user_name || '—'}</strong>
                        </div>
                        <span className="muted small">reportado por {report.reporter_name}</span>
                      </button>
                    )) : <Empty>Sem reports neste estado.</Empty>}
                  </div>
                </Panel>

                <Panel className="detail-panel">
                  {selected ? (
                    <>
                      <div className="row-between">
                        <div className="row">
                          <h2>Report #R-{selected.report_id}</h2>
                          <Pill tone={categoryTone(selected.category)}>{selected.category}</Pill>
                          <Pill tone={reportStatusTone(selected.status)}>{selected.status}</Pill>
                        </div>
                        <span className="muted small">{timeAgo(selected.created_at)}</span>
                      </div>
                      <span className="section-label">DESCRIÇÃO</span>
                      <div className="readonly-box">{selected.description}</div>
                      <span className="section-label">ALVO</span>
                      <div className="target-box">
                        <div className="dataset-icon"><Box size={18} /></div>
                        <div className="target-main">
                          <strong>{selected.dataset_name || selected.target_user_name || '—'}</strong>
                          <span className="muted small">{selected.dataset_id ? 'Dataset reportado' : 'Utilizador sinalizado'}</span>
                        </div>
                        {selected.dataset_id && <Link className="link-blue small" to={`/datasets/${selected.dataset_id}`}>Ver ficha</Link>}
                      </div>
                      <span className="section-label">DECISÃO</span>
                      {selected.status === 'aberto' || selected.status === 'em_analise' ? (
                        <>
                          <textarea value={note} onChange={e => setNote(e.target.value)} placeholder="Nota de resolução (visível ao autor do report)…" />
                          <div className="check-stack">
                            {selected.target_user_id && (
                              <Checkbox checked={flagUser} onChange={setFlagUser} label="Sinalizar utilizador para suspensão (flag 'sinalizado')" />
                            )}
                            {selected.dataset_id && (
                              <Checkbox checked={unpublish} onChange={setUnpublish} label="Esconder dataset até correção" />
                            )}
                          </div>
                          <div className="action-row">
                            <button className="btn ghost" onClick={() => void markInReview()}>Em análise</button>
                            <button className="btn danger" onClick={() => void decide('rejeitado')}>Rejeitar</button>
                            {selected.dataset_owner_id && (
                              <Link className="btn ghost" to={`/messages?user=${selected.dataset_owner_id}${selected.dataset_id ? `&dataset=${selected.dataset_id}` : ''}`}>Pedir correções</Link>
                            )}
                            {selected.target_user_id && flagUser && (
                              <button className="btn ghost" onClick={() => void signalUser()}>Sinalizar utilizador</button>
                            )}
                            <button className="btn success" onClick={() => void decide('resolvido')}>Resolver</button>
                          </div>
                        </>
                      ) : (
                        <div className="readonly-box">
                          <strong>{selected.resolution_note || 'Sem nota registada.'}</strong>
                          {selected.resolved_at && <p className="muted small">Decidido em {formatDateTime(selected.resolved_at)}</p>}
                        </div>
                      )}
                      <p className="muted small">Suspender utilizadores é competência do admin (A3). O moderador apenas sinaliza.</p>
                    </>
                  ) : <Empty>Seleciona um report para ver os detalhes.</Empty>}
                </Panel>
              </div>
            </Load>
          </>
        )}
      </div>
    </RequireUser>
  );
}

type CertificationItem = {
  cert_id: number; dataset_id: number; dataset_name: string; owner_name: string;
  status: string; robot_desc: string; env_desc: string; evidence_path: string | null;
  requested_at: string; decided_at?: string | null; decision_note?: string | null;
};

export function CertificationsPage() {
  const user = useUser();
  const certs = useData<CertificationItem[]>('/moderation/certifications?include_decided=true', !!user?.roles.includes('moderador'));
  const [tab, setTab] = useState('pendente');
  const [query, setQuery] = useState('');
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [note, setNote] = useState('');
  const [criteria, setCriteria] = useState({ robot: true, env: true, evidence: true, calibration: false });
  const action = useAction();

  const all = certs.data ?? [];
  const filtered = useMemo(() => {
    let list = all.filter(c => c.status === tab);
    if (query) list = list.filter(c => `${c.dataset_name} ${c.owner_name}`.toLowerCase().includes(query.toLowerCase()));
    return list;
  }, [all, tab, query]);
  const selected = filtered.find(c => c.cert_id === selectedId) ?? filtered[0] ?? null;

  async function decide(decision: 'aprovado' | 'rejeitado') {
    if (!selected) return;
    if (!note.trim()) { await action.run(() => Promise.reject(new Error('A nota de decisão é obrigatória.')), ''); return; }
    await action.run(() => post(`/moderation/certifications/${selected.cert_id}/decision`, { decision, decision_note: note }), decision === 'aprovado' ? 'Certificação aprovada.' : 'Certificação rejeitada.');
    setNote('');
  }

  return (
    <RequireUser>
      <div className="page-inner">
        <div className="page-title">
          <h1>Certificações</h1>
          <p>Valida a evidência de recolha antes de certificar um dataset</p>
        </div>
        {!user?.roles.includes('moderador') ? <Empty>Esta página é apenas para moderadores.</Empty> : (
          <>
            <Tabs
              active={tab}
              onChange={setTab}
              items={[
                { key: 'pendente', label: 'Pendentes', count: all.filter(c => c.status === 'pendente').length },
                { key: 'aprovado', label: 'Aprovadas', count: all.filter(c => c.status === 'aprovado').length },
                { key: 'rejeitado', label: 'Rejeitadas', count: all.filter(c => c.status === 'rejeitado').length },
              ]}
            />
            {action.feedback}
            <Load loading={certs.isLoading} error={certs.error}>
              <div className="split-layout">
                <Panel className="list-panel">
                  <div className="input-icon"><Search size={14} /><input value={query} onChange={e => setQuery(e.target.value)} placeholder="Pesquisar dataset ou contribuidor…" /></div>
                  <div className="select-list">
                    {filtered.length ? filtered.map(cert => (
                      <button key={cert.cert_id} className={`select-item ${selected?.cert_id === cert.cert_id ? 'active' : ''}`} onClick={() => setSelectedId(cert.cert_id)}>
                        <div className="row-between">
                          <span className="mono muted small">C-{cert.cert_id}</span>
                          <span className="muted small">{timeAgo(cert.requested_at)}</span>
                        </div>
                        <strong>{cert.dataset_name}</strong>
                        <span className="muted small">{cert.owner_name}</span>
                        <Pill tone={certStatusTone(cert.status)}>{cert.status}</Pill>
                      </button>
                    )) : <Empty>Sem certificações neste estado.</Empty>}
                  </div>
                </Panel>

                <Panel className="detail-panel">
                  {selected ? (
                    <>
                      <div className="row-between">
                        <div className="row">
                          <h2>Certificação #C-{selected.cert_id}</h2>
                          <Pill tone={certStatusTone(selected.status)}>{selected.status}</Pill>
                        </div>
                        <span className="muted small">Pedido {timeAgo(selected.requested_at)}</span>
                      </div>
                      <Link to={`/datasets/${selected.dataset_id}`} className="link-blue small">{selected.dataset_name} · {selected.owner_name}</Link>
                      <span className="section-label">DESCRIÇÃO DO ROBOT</span>
                      <div className="readonly-box">{selected.robot_desc}</div>
                      <span className="section-label">DESCRIÇÃO DO AMBIENTE</span>
                      <div className="readonly-box">{selected.env_desc}</div>
                      <span className="section-label">EVIDÊNCIA</span>
                      <div className="evidence-grid">
                        <div className="evidence-box">
                          <FileText size={22} className="blue" />
                          <span>{selected.evidence_path ? selected.evidence_path.split('/').pop() : 'Sem evidência'}</span>
                          {selected.evidence_path && <a className="link-blue small" href={`/api/v1/moderation/certifications/${selected.cert_id}/evidence`} target="_blank" rel="noreferrer">Abrir evidência</a>}
                        </div>
                      </div>
                      <span className="section-label">CRITÉRIOS DE VALIDAÇÃO</span>
                      <p className="muted small">Os três primeiros são obrigatórios; a calibração é altamente recomendada.</p>
                      <div className="check-stack">
                        <Checkbox checked={criteria.robot} onChange={v => setCriteria(c => ({ ...c, robot: v }))} label="Robot identificado e compatível" />
                        <Checkbox checked={criteria.env} onChange={v => setCriteria(c => ({ ...c, env: v }))} label="Ambiente descrito com detalhe" />
                        <Checkbox checked={criteria.evidence} onChange={v => setCriteria(c => ({ ...c, evidence: v }))} label="Evidência fotográfica presente" />
                        <Checkbox checked={criteria.calibration} onChange={v => setCriteria(c => ({ ...c, calibration: v }))} label="Calibração dos sensores documentada (altamente recomendado)" />
                      </div>
                      <span className="section-label">NOTA DE DECISÃO</span>
                      {selected.status === 'pendente' ? (
                        <>
                          <input value={note} onChange={e => setNote(e.target.value)} placeholder="Justificação para o contribuidor…" />
                          <div className="action-row">
                            <button className="btn danger" onClick={() => void decide('rejeitado')}>Rejeitar</button>
                            <Link className="btn ghost" to={`/messages?dataset=${selected.dataset_id}`}>Pedir correções</Link>
                            <button className="btn success" onClick={() => void decide('aprovado')}>Certificar</button>
                          </div>
                        </>
                      ) : (
                        <div className="readonly-box">
                          <strong>{selected.decision_note || 'Sem nota registada.'}</strong>
                          {selected.decided_at && <p className="muted small">Decidido em {formatDateTime(selected.decided_at)}</p>}
                        </div>
                      )}

                    </>
                  ) : <Empty>Seleciona uma certificação para rever.</Empty>}
                </Panel>
              </div>
            </Load>
          </>
        )}
      </div>
    </RequireUser>
  );
}

export function PaymentsPage() {
  const user = useUser();
  const requests = useData<Access[]>('/access/pending?include_decided=true', !!user?.roles.includes('moderador'));
  const [tab, setTab] = useState('em_validacao');
  const [selectedId, setSelectedId] = useState<number | null>(null);
  const [note, setNote] = useState('');
  const action = useAction();

  const all = (requests.data ?? []).filter(r => Number(r.price) > 0);
  const filtered = all.filter(r => (tab === 'em_validacao' ? r.status === 'em_validacao' : r.status === tab));
  const selected = filtered.find(r => r.access_id === selectedId) ?? filtered[0] ?? null;

  async function decide(decision: 'aprovado' | 'rejeitado') {
    if (!selected) return;
    if (!note.trim()) { await action.run(() => Promise.reject(new Error('A nota de decisão é obrigatória.')), ''); return; }
    await action.run(() => post(`/access/${selected.access_id}/decision`, { decision, decision_note: note }), decision === 'aprovado' ? 'Acesso validado.' : 'Pagamento rejeitado.');
    setNote('');
  }

  return (
    <RequireUser>
      <div className="page-inner">
        <div className="page-title">
          <h1>Validação de pagamentos</h1>
          <p>Confirma os comprovativos dos pedidos a datasets pagos</p>
        </div>
        {!user?.roles.includes('moderador') ? <Empty>Esta página é apenas para moderadores.</Empty> : (
          <>
            <Tabs
              active={tab}
              onChange={setTab}
              items={[
                { key: 'em_validacao', label: 'Em validação', count: all.filter(r => r.status === 'em_validacao').length },
                { key: 'aprovado', label: 'Aprovados', count: all.filter(r => r.status === 'aprovado').length },
                { key: 'rejeitado', label: 'Rejeitados', count: all.filter(r => r.status === 'rejeitado').length },
              ]}
            />
            {action.feedback}
            <Load loading={requests.isLoading} error={requests.error}>
              <div className="split-layout payments">
                <Panel className="list-panel">
                  {filtered.length ? (
                    <div className="table-scroll">
                      <table className="data-table">
                        <thead><tr><th>INVESTIGADOR</th><th>DATASET</th><th>VALOR</th><th>COMPROVATIVO</th><th>PEDIDO</th><th>ESTADO</th><th className="right">AÇÕES</th></tr></thead>
                        <tbody>
                          {filtered.map(request => (
                            <tr key={request.access_id} className={selected?.access_id === request.access_id ? 'selected-row' : ''} onClick={() => setSelectedId(request.access_id)}>
                              <td>
                                <div className="row-inline">
                                  <Avatar name={request.user_name} size={28} />
                                  <div><strong>{request.user_name}</strong><span className="muted small">investigador</span></div>
                                </div>
                              </td>
                              <td><Link to={`/datasets/${request.dataset_id}`} className="link-blue">{request.dataset_name}</Link><span className="muted small block">acesso pago · 1 utilizador</span></td>
                              <td><strong>{formatPrice(request.price)}</strong></td>
                              <td className="muted"><FileText size={13} /> {request.proof_path ? request.proof_path.split('/').pop() : '—'}</td>
                              <td className="muted">{timeAgo(request.requested_at)}</td>
                              <td><Pill tone={accessStatusTone(request.status)}>{request.status}</Pill></td>
                              <td className="right">
                                {request.status === 'em_validacao' ? (
                                  <div className="row end">
                                    <button className="btn success xs" onClick={e => { e.stopPropagation(); setSelectedId(request.access_id); }}>Validar</button>
                                    <button className="btn danger xs" onClick={e => { e.stopPropagation(); setSelectedId(request.access_id); }}>Rejeitar</button>
                                  </div>
                                ) : <span className="muted small">Decidido</span>}
                              </td>
                            </tr>
                          ))}
                        </tbody>
                      </table>
                    </div>
                  ) : <Empty>Não há pagamentos pendentes de validação.</Empty>}
                </Panel>

                <Panel className="detail-panel">
                  {selected ? (
                    <>
                      <div className="row-between">
                        <h2>Comprovativo</h2>
                        <Pill tone={accessStatusTone(selected.status)}>{selected.status}</Pill>
                      </div>
                      <p className="muted small">Pedido #P-{selected.access_id} · {selected.user_name}</p>
                      <div className="proof-box">
                        <FileText size={26} className="blue" />
                        <span>{selected.proof_path ? selected.proof_path.split('/').pop() : 'Sem comprovativo'}</span>
                        {selected.proof_path && (
                          <div className="row center">
                            <a className="btn ghost sm" href={selected.proof_path} target="_blank" rel="noreferrer">Abrir original</a>
                            <a className="btn ghost sm" href={selected.proof_path} download>Descarregar</a>
                          </div>
                        )}
                      </div>
                      <span className="section-label">DADOS DO PEDIDO</span>
                      <div className="meta-list">
                        <div><span>Dataset</span><strong>{selected.dataset_name}</strong></div>
                        <div><span>Valor</span><strong>{formatPrice(selected.price)}</strong></div>
                        <div><span>Submetido</span><strong>{timeAgo(selected.requested_at)}</strong></div>
                      </div>
                      <span className="section-label">NOTA DE DECISÃO (obrigatória)</span>
                      {selected.status === 'em_validacao' ? (
                        <>
                          <input value={note} onChange={e => setNote(e.target.value)} placeholder="Comentário de quem validou o acesso…" />
                          <div className="action-row">
                            <button className="btn danger" onClick={() => void decide('rejeitado')}>Rejeitar</button>
                            <button className="btn success" onClick={() => void decide('aprovado')}>Validar acesso</button>
                          </div>
                        </>
                      ) : (
                        <div className="readonly-box">
                          <strong>{selected.decision_note || 'Sem nota registada.'}</strong>
                          {selected.decided_at && <p className="muted small">Decidido em {formatDateTime(selected.decided_at)}</p>}
                        </div>
                      )}

                    </>
                  ) : <Empty>Seleciona um pedido para validar.</Empty>}
                </Panel>
              </div>
            </Load>
          </>
        )}
      </div>
    </RequireUser>
  );
}

export function TagsPage() {
  const user = useUser();
  const tags = useData<{ tag_id: number; name: string; dataset_count?: number }[]>('/catalog/tags', !!user?.roles.includes('admin'));
  const datasets = useData<{ total: number; items: Dataset[] }>('/catalog/datasets?limit=100', !!user?.roles.includes('admin'));
  const [query, setQuery] = useState('');
  const [newTag, setNewTag] = useState('');
  const [editing, setEditing] = useState<number | null>(null);
  const [editName, setEditName] = useState('');
  const action = useAction();

  const list = (tags.data ?? [])
    .filter(tag => tag.name.toLowerCase().includes(query.toLowerCase()))
    .sort((a, b) => (b.dataset_count ?? 0) - (a.dataset_count ?? 0) || a.name.localeCompare(b.name));
  const unused = (tags.data ?? []).filter(tag => (tag.dataset_count ?? 0) === 0);
  const totalAssociations = (tags.data ?? []).reduce((sum, tag) => sum + (tag.dataset_count ?? 0), 0);
  const totalDatasets = datasets.data?.total ?? datasets.data?.items.length ?? 0;
  const avgPerDataset = totalDatasets ? totalAssociations / totalDatasets : 0;

  async function createTag() {
    if (!newTag.trim()) return;
    const ok = await action.run(() => post('/catalog/tags', { name: newTag.trim() }), 'Tag criada.');
    if (ok) setNewTag('');
  }

  async function saveTag(tagId: number) {
    if (!editName.trim()) return;
    const ok = await action.run(() => patch(`/catalog/tags/${tagId}`, { name: editName.trim() }), 'Tag atualizada.');
    if (ok) setEditing(null);
  }

  async function deleteTag(tag: { tag_id: number; name: string }) {
    if (!window.confirm(`Eliminar a tag “${tag.name}”?`)) return;
    await action.run(() => remove(`/catalog/tags/${tag.tag_id}`), 'Tag eliminada.');
  }

  return (
    <RequireUser>
      <div className="page-inner">
        <div className="page-title row-between">
          <div>
            <h1>Gestão de tags</h1>
            <p>Tabela tags + dataset_tags · taxonomia aberta, curada pelo admin</p>
          </div>
          <button className="btn primary" onClick={() => document.getElementById('new-tag-input')?.focus()}>+ Nova tag</button>
        </div>
        {!user?.roles.includes('admin') ? <Empty>Esta página é apenas para administradores.</Empty> : (
          <>
            <div className="stats-grid four">
              <StatCard label="Tags ativas" value={tags.data?.length ?? 0} delta="na taxonomia" />
              <StatCard label="Sem uso" value={unused.length} delta="candidatas a remoção" tone="orange" deltaTone="orange" />
              <StatCard label="Associações" value={formatNumber(totalAssociations)} delta="dataset_tags" />
              <StatCard label="Média por dataset" value={avgPerDataset.toFixed(1).replace('.', ',')} delta="recomendado 3–8" />
            </div>
            {action.feedback}
            <div className="tags-layout">
              <Panel title="Tags" subtitle="Ordenadas por número de datasets">
                <div className="toolbar">
                  <div className="input-icon"><Search size={14} /><input value={query} onChange={e => setQuery(e.target.value)} placeholder="Pesquisar tag…" /></div>
                </div>
                <Load loading={tags.isLoading} error={tags.error}>
                  {list.length ? (
                    <div className="table-scroll">
                      <table className="data-table">
                        <thead><tr><th>TAG</th><th>DATASETS</th><th>ESTADO</th><th className="right">AÇÕES</th></tr></thead>
                        <tbody>
                          {list.map(tag => {
                            const count = tag.dataset_count ?? 0;
                            return (
                              <tr key={tag.tag_id}>
                                <td>
                                  <div className="row-inline">
                                    <Tag size={14} className={count ? 'blue' : 'muted'} />
                                    {editing === tag.tag_id ? (
                                      <input className="inline-input" value={editName} onChange={e => setEditName(e.target.value)} onKeyDown={e => { if (e.key === 'Enter') void saveTag(tag.tag_id); }} autoFocus />
                                    ) : <strong>{tag.name}</strong>}
                                  </div>
                                </td>
                                <td>{count}</td>
                                <td><Pill tone={count ? 'green' : 'orange'}>{count ? 'ativa' : 'sem uso'}</Pill></td>
                                <td className="right">
                                  <div className="row end">
                                    {editing === tag.tag_id ? (
                                      <>
                                        <button className="btn success xs" onClick={() => void saveTag(tag.tag_id)}>Guardar</button>
                                        <button className="btn ghost xs" onClick={() => setEditing(null)}>Cancelar</button>
                                      </>
                                    ) : (
                                      <>
                                        <button className="icon-btn" title="Editar" onClick={() => { setEditing(tag.tag_id); setEditName(tag.name); }}><Settings size={15} /></button>
                                        <button className="icon-btn danger-icon" title="Eliminar" onClick={() => void deleteTag(tag)}><AlertTriangle size={15} /></button>
                                      </>
                                    )}
                                  </div>
                                </td>
                              </tr>
                            );
                          })}
                        </tbody>
                      </table>
                    </div>
                  ) : <Empty>Ainda não existem tags para gerir.</Empty>}
                </Load>
              </Panel>

              <div className="tags-side">
                <Panel title="Nova tag" subtitle="Criação manual pelo admin">
                  <label>Nome da tag<input id="new-tag-input" value={newTag} onChange={e => setNewTag(e.target.value)} placeholder="ex.: pointcloud" maxLength={60} /></label>
                  <button className="btn primary block" onClick={() => void createTag()}>Criar tag</button>
                </Panel>
                <Panel title="Sugestões automáticas" subtitle="Tags usadas em < 3 datasets">
                  {unused.length ? unused.slice(0, 5).map(tag => (
                    <div className="suggestion-row" key={tag.tag_id}>
                      <Tag size={14} className="orange" />
                      <strong>{tag.name}</strong>
                      <span className="muted small">{tag.dataset_count ?? 0} datasets</span>
                      <button className="btn ghost xs" onClick={() => void action.run(() => patch(`/catalog/tags/${tag.tag_id}`, { name: tag.name }), 'Tag promovida.')}>Promover</button>
                    </div>
                  )) : <Empty>Sem sugestões.</Empty>}
                  <p className="muted small">Promover fixa a tag na taxonomia oficial.</p>
                </Panel>
              </div>
            </div>
          </>
        )}
      </div>
    </RequireUser>
  );
}

export function AccountPage() {
  const user = useUser();
  const sessions = useData<{ session_key: string; expire_date: string; current: boolean }[]>('/users/sessions', !!user);
  const action = useAction();
  const [tab, setTab] = useState('perfil');
  const [confirmDelete, setConfirmDelete] = useState(false);
  const [profile, setProfile] = useState({ nome: user?.nome ?? '', affiliation: user?.affiliation ?? '' });
  useEffect(() => {
    if (user) setProfile({ nome: user.nome, affiliation: user.affiliation ?? '' });
  }, [user?.user_id, user?.nome, user?.affiliation]);
  const [privacy, setPrivacy] = useState({ publicProfile: true, showEmail: false, showDownloads: true });
  const [alerts, setAlerts] = useState({ access: true, messages: true, reviews: true, reports: true, weekly: false, news: false });
  const [password, setPassword] = useState({ current: '', next: '', confirm: '' });

  async function saveProfile() {
    await action.run(() => patch('/users/me', { nome: profile.nome, affiliation: profile.affiliation }), 'Perfil atualizado.');
  }

  async function deleteAccount() {
    const deleted = await action.run(() => remove('/users/me'), 'Conta eliminada.');
    if (deleted) window.location.assign('/login/');
  }

  async function terminateOthers() {
    const others = (sessions.data ?? []).filter(s => !s.current);
    if (!others.length) return;
    await action.run(async () => {
      for (const session of others) await remove(`/users/sessions/${session.session_key}`);
    }, 'Sessões terminadas.');
  }

  const strength = useMemo(() => {
    const value = password.next;
    let score = 0;
    if (value.length >= 8) score += 1;
    if (value.length >= 12) score += 1;
    if (/[A-Z]/.test(value) && /[a-z]/.test(value)) score += 1;
    if (/\d/.test(value) && /[^A-Za-z0-9]/.test(value)) score += 1;
    return score;
  }, [password.next]);

  return (
    <RequireUser>
      <div className="page-inner">
        <div className="page-title">
          <h1>Definições de conta</h1>
          <p>Segurança, privacidade e preferências da conta</p>
        </div>
        <Tabs
          active={tab}
          onChange={setTab}
          items={[
            { key: 'perfil', label: 'Perfil' },
            { key: 'seguranca', label: 'Segurança' },
            { key: 'privacidade', label: 'Privacidade' },
            { key: 'notificacoes', label: 'Notificações' },
            { key: 'sessoes', label: 'Sessões' },
          ]}
        />
        {action.feedback}

        {tab === 'perfil' && user && (
          <div className="settings-grid">
            <Panel title="Dados pessoais">
              <div className="profile-summary">
                <Avatar name={user.nome} size={56} />
                <div>
                  <strong>{user.nome}</strong>
                  <span className="muted small">{user.email}</span>
                  <div className="dataset-tags">{user.roles.map(role => <Pill key={role} tone={role === 'investigador' ? 'blue' : role === 'contribuidor' ? 'orange' : role === 'moderador' ? 'green' : 'red'}>{roleLabel(role)}</Pill>)}</div>
                </div>
              </div>
              <label>Nome<input value={profile.nome} onChange={e => setProfile(p => ({ ...p, nome: e.target.value }))} /></label>
              <label>E-mail<input value={user.email} disabled /></label>
              <label>Afiliação<input value={profile.affiliation} onChange={e => setProfile(p => ({ ...p, affiliation: e.target.value }))} /></label>
              <div className="row">
                <button className="btn primary" onClick={() => void saveProfile()}>Guardar</button>
                <button className="btn ghost" onClick={() => setProfile({ nome: user.nome, affiliation: user.affiliation ?? '' })}>Cancelar</button>
              </div>
            </Panel>
            <Panel title="Preferências">
              <label>Idioma<select defaultValue={localStorage.getItem('argus_language') === 'en' ? 'en' : 'pt'} onChange={e => { localStorage.setItem('argus_language', e.target.value); window.location.reload(); }}><option value="pt">Português (pt)</option><option value="en">English (en)</option></select></label>
              <div className="pref-row"><div><strong>Notificações por e-mail</strong><span className="muted small">Novas mensagens e decisões de acesso</span></div><Toggle checked={alerts.messages} onChange={v => setAlerts(a => ({ ...a, messages: v }))} label="Notificações por e-mail" /></div>
              <div className="pref-row"><div><strong>Tema</strong><span className="muted small">Escuro ou claro</span></div><select defaultValue={localStorage.getItem('argus_theme') === 'light' ? 'light' : 'dark'} onChange={e => { localStorage.setItem('argus_theme', e.target.value); document.documentElement.dataset.theme = e.target.value; }}><option value="dark">Escuro</option><option value="light">Claro</option></select></div>
            </Panel>
          </div>
        )}

        {tab === 'seguranca' && (
          <div className="settings-grid">
            <div className="settings-main">
              <Panel title="Alterar password" subtitle="Recomendado a cada 6 meses">
                <div className="grid-two">
                  <label>Password atual<input type="password" value={password.current} onChange={e => setPassword(p => ({ ...p, current: e.target.value }))} /></label>
                  <label>Nova password<input type="password" value={password.next} onChange={e => setPassword(p => ({ ...p, next: e.target.value }))} /></label>
                </div>
                <div className="strength-bars">
                  {[0, 1, 2, 3].map(i => <span key={i} className={i < strength ? 'on' : ''} />)}
                </div>
                <p className="muted small">{strength >= 3 ? 'Forte' : strength >= 2 ? 'Média' : 'Fraca'} · {password.next.length} caracteres</p>
                <label>Confirmar nova password<input type="password" value={password.confirm} onChange={e => setPassword(p => ({ ...p, confirm: e.target.value }))} /></label>
                <div className="row">
                  <a className="btn primary" href="/accounts/password/change/">Guardar password</a>
                  <span className="muted small">Última alteração há 4 meses</span>
                </div>
              </Panel>
              <Panel title="Autenticação em dois passos" subtitle="Protege a conta mesmo com a password comprometida">
                <div className="totp-row">
                  <Shield size={16} className="green" />
                  <div><strong>Aplicação autenticadora (TOTP)</strong><span className="muted small">Configurada · códigos de recuperação gerados</span></div>
                  <Pill tone="green">ativo</Pill>
                </div>
                <div className="row">
                  <button className="btn ghost sm">Ver códigos</button>
                  <button className="btn danger sm">Desativar 2FA</button>
                </div>
              </Panel>
              <Panel title="Zona de perigo">
                <p className="muted small">Apagar a conta remove permanentemente reviews e mensagens. Os datasets publicados não são apagados (RN-19). Para os remover, contacta test@datasets.com diretamente.</p>
                {confirmDelete ? (
                  <div className="notice error">
                    <p>Eliminar a conta remove as tuas reviews e mensagens, desativa o acesso e esconde os datasets que publicaste. A operação não pode ser desfeita.</p>
                    <div className="row">
                      <button className="btn danger" onClick={() => void deleteAccount()}>Confirmar eliminação</button>
                      <button className="btn ghost" onClick={() => setConfirmDelete(false)}>Cancelar</button>
                    </div>
                  </div>
                ) : <button className="btn danger" onClick={() => setConfirmDelete(true)}>Apagar conta</button>}
              </Panel>
            </div>
            <div className="settings-side">
              <Panel title="Sessões ativas" subtitle={`${sessions.data?.length ?? 0} dispositivos`}>
                <Load loading={sessions.isLoading} error={sessions.error}>
                  {sessions.data?.length ? sessions.data.map(session => (
                    <div className="session-row" key={session.session_key}>
                      <Lock size={15} className={session.current ? 'green' : 'muted'} />
                      <div><strong>{session.current ? 'Este dispositivo' : 'Outra sessão'}</strong><span className="muted small">expira {formatDateTime(session.expire_date)}</span></div>
                      {!session.current && <button className="link-red small" onClick={() => void action.run(() => remove(`/users/sessions/${session.session_key}`), 'Sessão terminada.')}>Terminar</button>}
                    </div>
                  )) : <Empty>Sem sessões ativas.</Empty>}
                </Load>
                <button className="btn ghost block sm" onClick={() => void terminateOthers()}>Terminar todas as outras sessões</button>
              </Panel>
              <Panel title="Privacidade do perfil">
                <div className="pref-row"><span>Perfil visível publicamente</span><Toggle checked={privacy.publicProfile} onChange={v => setPrivacy(p => ({ ...p, publicProfile: v }))} label="Perfil visível publicamente" /></div>
                <div className="pref-row"><span>Mostrar email na ficha</span><Toggle checked={privacy.showEmail} onChange={v => setPrivacy(p => ({ ...p, showEmail: v }))} label="Mostrar email na ficha" /></div>
                <div className="pref-row"><span>Mostrar downloads no perfil</span><Toggle checked={privacy.showDownloads} onChange={v => setPrivacy(p => ({ ...p, showDownloads: v }))} label="Mostrar downloads no perfil" /></div>
              </Panel>
              <Panel title="Dados e exportação">
                <p className="muted small">Exporta o teu histórico em CSV ou JSON.</p>
                <div className="row">
                  <button className="btn ghost sm">Exportar dados</button>
                  <button className="btn ghost sm">Pedir cópia RGPD</button>
                </div>
              </Panel>
            </div>
          </div>
        )}

        {tab === 'privacidade' && (
          <Panel title="Privacidade do perfil">
            <div className="pref-row"><span>Perfil visível publicamente</span><Toggle checked={privacy.publicProfile} onChange={v => setPrivacy(p => ({ ...p, publicProfile: v }))} label="Perfil visível publicamente" /></div>
            <div className="pref-row"><span>Mostrar email na ficha</span><Toggle checked={privacy.showEmail} onChange={v => setPrivacy(p => ({ ...p, showEmail: v }))} label="Mostrar email na ficha" /></div>
            <div className="pref-row"><span>Mostrar downloads no perfil</span><Toggle checked={privacy.showDownloads} onChange={v => setPrivacy(p => ({ ...p, showDownloads: v }))} label="Mostrar downloads no perfil" /></div>
          </Panel>
        )}

        {tab === 'notificacoes' && (
          <Panel title="Preferências de alerta">
            {[
              ['access', 'Novos pedidos de acesso'], ['messages', 'Novas mensagens'],
              ['reviews', 'Avaliações nos meus datasets'], ['reports', 'Reports'],
              ['weekly', 'Resumo semanal por email'], ['news', 'Novidades da plataforma'],
            ].map(([key, label]) => (
              <div className="pref-row" key={key}>
                <span>{label}</span>
                <Toggle checked={alerts[key as keyof typeof alerts]} onChange={v => setAlerts(a => ({ ...a, [key]: v }))} label={label} />
              </div>
            ))}
          </Panel>
        )}

        {tab === 'sessoes' && (
          <Panel title="Sessões ativas" subtitle={`${sessions.data?.length ?? 0} dispositivos`}>
            <Load loading={sessions.isLoading} error={sessions.error}>
              {sessions.data?.length ? sessions.data.map(session => (
                <div className="session-row" key={session.session_key}>
                  <Lock size={15} className={session.current ? 'green' : 'muted'} />
                  <div><strong>{session.current ? 'Este dispositivo' : 'Outra sessão'}</strong><span className="muted small">expira {formatDateTime(session.expire_date)}</span></div>
                  {!session.current && <button className="link-red small" onClick={() => void action.run(() => remove(`/users/sessions/${session.session_key}`), 'Sessão terminada.')}>Terminar</button>}
                </div>
              )) : <Empty>Sem sessões ativas.</Empty>}
            </Load>
            <button className="btn ghost block sm" onClick={() => void terminateOthers()}>Terminar todas as outras sessões</button>
          </Panel>
        )}
      </div>
    </RequireUser>
  );
}


export function AuditLogPage() {
  const user = useUser();
  const isAdmin = !!user?.roles.includes('admin');
  const today = new Date().toISOString().slice(0, 10);
  const [dateInput, setDateInput] = useState(today);
  const apiDate = dateInput.replace(/-/g, '_');
  const log = useData<{ date: string; lines: string[] }>(
    `/users/audit/log?date=${encodeURIComponent(apiDate)}`,
    isAdmin && /^\d{4}_\d{2}_\d{2}$/.test(apiDate),
  );

  return (
    <RequireUser>
      <div className="page-inner">
        <div className="page-title row-between">
          <div>
            <h1>Registo de auditoria</h1>
            <p>Ficheiro diário append-only (logs/YYYY_MM_DD.log)</p>
          </div>
          <label style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
            <span className="muted small">Data</span>
            <input type="date" value={dateInput} onChange={e => setDateInput(e.target.value)} />
          </label>
        </div>
        {!isAdmin ? <Empty>Esta página é apenas para administradores.</Empty> : (
          <Load loading={log.isLoading} error={log.error}>
            <Panel title={`logs/${apiDate}.log`} subtitle={`${log.data?.lines.length ?? 0} registos`}>
              {log.data?.lines.length ? (
                <div className="table-scroll">
                  <table className="data-table">
                    <thead><tr><th>TIMESTAMP</th><th>ATOR</th><th>AÇÃO</th><th>DETALHES</th></tr></thead>
                    <tbody>
                      {log.data.lines.map((line, index) => {
                        const parts = line.split(' | ');
                        return (
                          <tr key={index}>
                            <td className="mono small muted">{parts[0] ?? '—'}</td>
                            <td><strong>{parts[1] ?? '—'}</strong></td>
                            <td><Pill tone={auditActionTone(parts[2])}>{parts[2] ?? '—'}</Pill></td>
                            <td className="mono small muted">{parts.slice(3).join(' | ') || '—'}</td>
                          </tr>
                        );
                      })}
                    </tbody>
                  </table>
                </div>
              ) : <Empty>Sem registos de auditoria para {dateInput}.</Empty>}
            </Panel>
          </Load>
        )}
      </div>
    </RequireUser>
  );
}
