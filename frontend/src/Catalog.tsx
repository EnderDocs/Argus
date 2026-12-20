import { useMemo, useState } from 'react';
import { Link, useParams, useSearchParams } from 'react-router-dom';
import { useQueries } from '@tanstack/react-query';
import {
  Box, Check, Download, Grid2x2, List, Lock, Search, Star,
} from 'lucide-react';
import {
  accessStatusLabel, accessStatusTone, api, certStatusLabel, certStatusTone,
  datasetIconTone, formatDate, formatNumber, formatPrice, formatRating, login, post,
  ratingLabel, ratingTone, timeAgo, visibilityTone, type Access, type Dataset, type PreviewJson,
} from './api';
import {
  Avatar, Cards, Empty, FormAction, Load, Panel, Pill, RatingPill, ReviewGauge, StatCard,
  Tabs, useAction, useData, useUser,
} from './common';

const SUGGESTIONS = ['lidar', 'imu', 'ros2', 'manipulação'];
const SENSOR_OPTIONS = [
  { key: 'lidar', label: 'LIDAR' },
  { key: 'imu', label: 'IMU' },
  { key: 'rgb', label: 'RGB-D' },
  { key: 'sonar', label: 'Sonar' },
  { key: 'gps', label: 'GPS' },
];

export function Catalog() {
  const user = useUser();
  const [params, setParams] = useSearchParams();
  const [view, setView] = useState<'list' | 'grid'>('list');
  const [sensor, setSensor] = useState('');
  const [minRate, setMinRate] = useState(0);
  const [maxRate, setMaxRate] = useState(1000);

  const q = params.get('q') ?? '';
  const visibility = params.get('visibility') ?? '';
  const certified = params.get('certified') ?? '';
  const priceType = params.get('price_type') ?? '';
  const connection = params.get('connection') ?? '';
  const ordering = params.get('ordering') ?? 'recent';
  const offset = Number(params.get('offset') ?? 0);
  const limit = 6;

  const query = useMemo(() => {
    const search = new URLSearchParams();
    if (q) search.set('q', q);
    if (visibility) search.set('visibility', visibility);
    if (certified) search.set('certified', certified);
    if (priceType) search.set('price_type', priceType);
    if (connection) search.set('connection', connection);
    if (sensor) search.set('sensor', sensor);
    if (minRate > 0) search.set('min_sample_rate', String(minRate));
    if (maxRate < 1000) search.set('max_sample_rate', String(maxRate));
    search.set('ordering', ordering);
    search.set('limit', String(limit));
    search.set('offset', String(offset));
    return search.toString();
  }, [q, visibility, certified, priceType, connection, sensor, minRate, maxRate, ordering, offset]);

  const { data, isLoading, error } = useData<{ total: number; items: Dataset[] }>(`/catalog/datasets?${query}`);

  function updateParam(key: string, value: string) {
    const next = new URLSearchParams(params);
    if (value) next.set(key, value); else next.delete(key);
    if (key !== 'offset') next.delete('offset');
    setParams(next);
  }

  function clearFilters() {
    setSensor('');
    setMinRate(0);
    setMaxRate(1000);
    setParams(new URLSearchParams());
  }

  return (
    <div className="catalog-page">
      <div className="catalog-layout">
        <aside className="filter-panel">
          <div className="filter-head">
            <strong>Filtros</strong>
            <button className="link-btn" onClick={clearFilters}>Limpar</button>
          </div>
          <div className="filter-group">
            <span className="filter-label">VISIBILIDADE</span>
            <label className="check"><input type="checkbox" checked={visibility === 'publico'} onChange={e => updateParam('visibility', e.target.checked ? 'publico' : '')} /><span>Público</span></label>
            <label className="check"><input type="checkbox" checked={visibility === 'privado'} onChange={e => updateParam('visibility', e.target.checked ? 'privado' : '')} /><span>Privado (com acesso)</span></label>
          </div>
          <div className="filter-group">
            <span className="filter-label">CERTIFICAÇÃO</span>
            <label className="check"><input type="checkbox" checked={certified === 'true'} onChange={e => updateParam('certified', e.target.checked ? 'true' : '')} /><span>Apenas certificados</span></label>
          </div>
          <div className="filter-group">
            <span className="filter-label">PREÇO</span>
            <label className="check"><input type="checkbox" checked={priceType === 'free'} onChange={e => updateParam('price_type', e.target.checked ? 'free' : '')} /><span>Grátis</span></label>
            <label className="check"><input type="checkbox" checked={priceType === 'paid'} onChange={e => updateParam('price_type', e.target.checked ? 'paid' : '')} /><span>Pago</span></label>
          </div>
          <div className="filter-group">
            <span className="filter-label">SENSOR</span>
            {SENSOR_OPTIONS.map(option => (
              <label className="check" key={option.key}>
                <input type="checkbox" checked={sensor === option.key} onChange={e => setSensor(e.target.checked ? option.key : '')} />
                <span>{option.label}</span>
              </label>
            ))}
          </div>
          <div className="filter-group">
            <span className="filter-label">CONEXÃO</span>
            <label className="check"><input type="checkbox" checked={connection === 'wired'} onChange={e => updateParam('connection', e.target.checked ? 'wired' : '')} /><span>Wired</span></label>
            <label className="check"><input type="checkbox" checked={connection === 'wireless'} onChange={e => updateParam('connection', e.target.checked ? 'wireless' : '')} /><span>Wireless</span></label>
          </div>
          <div className="filter-group">
            <span className="filter-label">SAMPLE RATE (HZ)</span>
            <div className="range-pair">
              <input type="range" min={0} max={1000} step={10} value={minRate} onChange={e => setMinRate(Math.min(Number(e.target.value), maxRate))} aria-label="Sample rate mínimo" />
              <input type="range" min={0} max={1000} step={10} value={maxRate} onChange={e => setMaxRate(Math.max(Number(e.target.value), minRate))} aria-label="Sample rate máximo" />
            </div>
            <div className="range-labels"><span>{minRate}</span><span>{maxRate}</span></div>
          </div>
        </aside>

        <div className="catalog-results">
          <div className="results-bar">
            <div className="results-info">
              <strong>{data?.total ?? 0} datasets</strong>
              {q && <span className="muted">· filtro: {q}</span>}
              {!user && <span className="muted">· download requer sessão iniciada</span>}
            </div>
            <div className="results-tools">
              <select value={ordering} onChange={e => updateParam('ordering', e.target.value)} aria-label="Ordenar">
                <option value="recent">Mais recentes</option>
                <option value="downloads">Mais descarregados</option>
                <option value="rating">Melhor avaliados</option>
                <option value="name">Nome</option>
              </select>
              <button className={`icon-btn ${view === 'list' ? 'active' : ''}`} onClick={() => setView('list')} aria-label="Vista em lista"><List size={16} /></button>
              <button className={`icon-btn ${view === 'grid' ? 'active' : ''}`} onClick={() => setView('grid')} aria-label="Vista em grelha"><Grid2x2 size={16} /></button>
            </div>
          </div>

          <Load loading={isLoading} error={error}>
            {data && data.items.length === 0 ? (
              <div className="panel pad empty-search">
                <Search size={32} />
                <h2>Sem resultados para “{q || 'a tua pesquisa'}”</h2>
                <p className="muted">Tenta remover filtros ou usar termos mais gerais.</p>
                <div className="row center">
                  {SUGGESTIONS.slice(0, 3).map(item => <button key={item} className="pill pill-blue pill-btn" onClick={() => updateParam('q', item)}>{item}</button>)}
                </div>
                <button className="btn ghost sm" onClick={clearFilters}>Limpar filtros</button>
              </div>
            ) : view === 'grid' ? (
              <Cards datasets={data?.items ?? []} />
            ) : (
              <div className="dataset-list">
                {data?.items.map(dataset => (
                  <article className="dataset-row" key={dataset.dataset_id}>
                    <div className={`dataset-icon tone-${datasetIconTone(dataset)}`}><Box size={18} /></div>
                    <div className="dataset-main">
                      <Link to={`/datasets/${dataset.dataset_id}`} className="dataset-name">{dataset.name}</Link>
                      <span className="dataset-owner">{dataset.owner_name} · {dataset.owner_affiliation || 'Argus'}</span>
                      <div className="dataset-tags">
                        <Pill tone={visibilityTone(dataset.visibility)}>{dataset.visibility === 'publico' ? 'Público' : 'Privado'}</Pill>
                        {dataset.is_certified && <Pill tone="green">✓ Certificado</Pill>}
                        <RatingPill value={dataset.avg_rating} />
                        {dataset.user_downloaded && <Pill tone="green">↓ Descarregado</Pill>}
                        {dataset.user_reviewed && <Pill tone={ratingTone(dataset.user_review_rating)}>★ Avaliado</Pill>}
                        {!dataset.user_downloaded && dataset.user_access_status && (
                          <Pill tone={accessStatusTone(dataset.user_access_status)}>{accessStatusLabel(dataset.user_access_status)}</Pill>
                        )}
                        {dataset.tags?.map(tag => <Pill key={tag} tone="blue">{tag}</Pill>)}
                      </div>
                    </div>
                    <div className="dataset-side">
                      <span className="dataset-meta">
                        {dataset.sample_rate != null ? `${Number(dataset.sample_rate)} Hz` : '—'} · {dataset.device_model || '—'}
                      </span>
                      {Number(dataset.price) > 0 && <strong className="price">{formatPrice(dataset.price)}</strong>}
                      <Link
                        to={`/datasets/${dataset.dataset_id}`}
                        className={`icon-btn ${dataset.user_downloaded ? 'green' : ''}`}
                        aria-label={`Ver ${dataset.name}`}
                        title={dataset.user_downloaded ? 'Já descarregado' : 'Ver dataset'}
                      >
                        {dataset.user_downloaded ? <Check size={16} /> : <Download size={16} />}
                      </Link>
                    </div>
                  </article>
                ))}
              </div>
            )}
          </Load>

          {data && data.total > limit && (
            <div className="pagination-row">
              <span className="muted">A mostrar {offset + 1}–{Math.min(offset + limit, data.total)} de {data.total}</span>
              <div className="pagination">
                <button className="page-btn" disabled={offset === 0} onClick={() => updateParam('offset', String(Math.max(0, offset - limit)))}>‹</button>
                {Array.from({ length: Math.min(5, Math.ceil(data.total / limit)) }, (_, i) => i + 1).map(page => (
                  <button key={page} className={`page-btn ${offset === (page - 1) * limit ? 'active' : ''}`} onClick={() => updateParam('offset', String((page - 1) * limit))}>{page}</button>
                ))}
                <button className="page-btn" disabled={offset + limit >= data.total} onClick={() => updateParam('offset', String(offset + limit))}>›</button>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

function PreviewChart({ preview }: { preview: PreviewJson }) {
  const columns = preview.columns ?? [];
  const rows = preview.rows ?? [];
  const series = useMemo(() => {
    if (rows.length < 2 || columns.length < 2) return [];
    const values: number[] = [];
    for (const row of rows) {
      const value = Number(row[1]);
      if (Number.isFinite(value)) values.push(value);
    }
    return values;
  }, [rows, columns]);

  if (!columns.length || !rows.length) {
    return <Empty>Pré-visualização não disponível.</Empty>;
  }

  const width = 760;
  const height = 220;
  const pad = 24;
  const max = Math.max(1, ...series);
  const min = Math.min(0, ...series);
  const span = max - min || 1;
  const points = series.map((value, index) => ({
    x: pad + (index * (width - pad * 2)) / Math.max(1, series.length - 1),
    y: height - pad - ((value - min) / span) * (height - pad * 2),
  }));
  const line = points.map(p => `${p.x.toFixed(1)},${p.y.toFixed(1)}`).join(' ');
  const area = points.length ? `${pad},${height - pad} ${line} ${points[points.length - 1].x.toFixed(1)},${height - pad}` : '';

  return (
    <div className="preview-chart">
      <div className="preview-chart-head">
        <span className="mono muted">{columns[0]} / {columns[1]}</span>
        <span className="mono muted">{preview.total_rows ?? rows.length} linhas</span>
      </div>
      <svg viewBox={`0 0 ${width} ${height}`} role="img" aria-label="Pré-visualização da série temporal">
        {[0, 1, 2, 3, 4].map(i => (
          <line key={i} x1={pad} x2={width - pad} y1={pad + (i * (height - pad * 2)) / 4} y2={pad + (i * (height - pad * 2)) / 4} stroke="var(--border)" strokeWidth="1" />
        ))}
        {area && <polygon points={area} fill="rgba(59,130,246,0.12)" />}
        {line && <polyline points={line} fill="none" stroke="#3b82f6" strokeWidth="2" strokeLinejoin="round" strokeLinecap="round" />}
      </svg>
      <div className="preview-table-wrap">
        <table className="data-table compact">
          <thead><tr>{columns.slice(0, 6).map(col => <th key={col}>{col}</th>)}</tr></thead>
          <tbody>
            {rows.slice(0, 5).map((row, index) => (
              <tr key={index}>{row.slice(0, 6).map((cell, i) => <td key={i}>{cell}</td>)}</tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}

export function Detail() {
  const { id } = useParams();
  const user = useUser();
  const { data: dataset, isLoading, error } = useData<Dataset>(`/catalog/datasets/${id}`);
  const action = useAction();
  const [tab, setTab] = useState('overview');

  async function download() {
    if (!user) return login();
    await action.run(async () => {
      const result = await api<{ download_url: string }>(`/access/datasets/${id}/download`);
      window.location.assign(result.download_url);
    }, 'Download iniciado.');
  }

  const isOwner = !!user && dataset?.owner_id === user.user_id;
  const isPrivate = dataset?.visibility === 'privado';

  return (
    <div className="detail-page">
      <Load loading={isLoading} error={error}>
        {dataset && (
          <>
            <div className="breadcrumb">
              <Link to="/">Datasets</Link><span>›</span><span>{dataset.name}</span>
            </div>
            <div className="detail-header">
              <div className="detail-title">
                <div className={`dataset-icon large tone-${datasetIconTone(dataset)}`}><Box size={22} /></div>
                <div>
                  <h1>{dataset.name}</h1>
                  <p className="muted">
                    <Link to={`/contributors/${dataset.owner_id}`}>{dataset.owner_name}</Link>
                    {dataset.owner_affiliation ? ` · ${dataset.owner_affiliation}` : ''}
                    {dataset.updated_at ? ` · atualizado ${timeAgo(dataset.updated_at)}` : ''}
                  </p>
                  <div className="dataset-tags">
                    <Pill tone={visibilityTone(dataset.visibility)}>{dataset.visibility === 'publico' ? 'Público' : 'Privado'}</Pill>
                    {dataset.is_certified && <Pill tone="green">✓ Certificado</Pill>}
                    {dataset.user_downloaded && <Pill tone="green">↓ Descarregado</Pill>}
                    {dataset.user_reviewed && <Pill tone={ratingTone(dataset.user_review_rating)}>★ Avaliado</Pill>}
                    {dataset.user_access_status && (
                      <Pill tone={accessStatusTone(dataset.user_access_status)}>{accessStatusLabel(dataset.user_access_status)}</Pill>
                    )}
                    {dataset.tags?.map(tag => <Pill key={tag} tone="blue">{tag}</Pill>)}
                  </div>
                </div>
              </div>
            </div>
            {action.feedback}

            <div className="detail-grid">
              <div className="detail-main">
                <Panel title="Pré-visualização" subtitle="Amostra das primeiras linhas · canal / scan">
                  {dataset.preview_restricted ? (
                    <div className="restricted-box">
                      <Lock size={22} />
                      <strong>Este dataset é privado</strong>
                      <p className="muted">Precisas de um pedido de acesso aprovado pelo contribuidor.</p>
                    </div>
                  ) : dataset.preview_json ? (
                    <PreviewChart preview={dataset.preview_json} />
                  ) : (
                    <Empty>Pré-visualização não disponível.</Empty>
                  )}
                </Panel>

                <Tabs
                  active={tab}
                  onChange={setTab}
                  items={[
                    { key: 'overview', label: 'Visão geral' },
                    { key: 'sensors', label: 'Sensores' },
                    { key: 'metadata', label: 'Metadados' },
                    { key: 'reviews', label: 'Reviews', count: dataset.review_count },
                    { key: 'versions', label: 'Versões' },
                  ]}
                />

                {tab === 'overview' && (
                  <div className="tab-content">
                    <h3>Descrição</h3>
                    <p className="muted">{dataset.description}</p>
                    <h3>Sensores</h3>
                    {dataset.sensors?.length ? (
                      <div className="table-scroll">
                        <table className="data-table">
                          <thead><tr><th>MODELO</th><th>POSIÇÃO</th><th>DETALHES</th></tr></thead>
                          <tbody>
                            {dataset.sensors.map((sensor, index) => (
                              <tr key={index}><td>{sensor.model}</td><td>{sensor.position}</td><td>{sensor.details || '—'}</td></tr>
                            ))}
                          </tbody>
                        </table>
                      </div>
                    ) : <Empty>Sem sensores descritos.</Empty>}
                  </div>
                )}

                {tab === 'sensors' && (
                  <div className="tab-content">
                    {dataset.sensors?.length ? (
                      <div className="table-scroll">
                        <table className="data-table">
                          <thead><tr><th>MODELO</th><th>POSIÇÃO</th><th>DETALHES</th></tr></thead>
                          <tbody>
                            {dataset.sensors.map((sensor, index) => (
                              <tr key={index}><td>{sensor.model}</td><td>{sensor.position}</td><td>{sensor.details || '—'}</td></tr>
                            ))}
                          </tbody>
                        </table>
                      </div>
                    ) : <Empty>Sem sensores descritos.</Empty>}
                  </div>
                )}

                {tab === 'metadata' && (
                  <div className="tab-content">
                    <div className="specs">
                      <div>Dispositivo<strong>{dataset.device_model || '—'}</strong></div>
                      <div>Conexão<strong>{dataset.connection === 'wired' ? 'Wired · logging direto' : 'Wireless · sujeito a atrasos/perdas'}</strong></div>
                      <div>Frequência<strong>{dataset.sample_rate == null ? '—' : `${Number(dataset.sample_rate)} Hz`}</strong></div>
                      <div>Versão<strong>{dataset.dataset_version}</strong></div>
                      <div>Visibilidade<strong>{dataset.visibility === 'publico' ? 'Público' : 'Privado'}</strong></div>
                      <div>Preço<strong>{Number(dataset.price) > 0 ? formatPrice(dataset.price) : 'Gratuito'}</strong></div>
                      <div>Criado<strong>{formatDate(dataset.created_at)}</strong></div>
                      <div>Atualizado<strong>{formatDate(dataset.updated_at)}</strong></div>
                    </div>
                  </div>
                )}

                {tab === 'reviews' && (
                  <div className="tab-content">
                    <ReviewGauge value={dataset.avg_rating} count={dataset.review_count} good={dataset.reviews_bom} neutral={dataset.reviews_neutra} bad={dataset.reviews_mau} />
                    {user && !isOwner && user.roles.includes('investigador') && (
                      <div className="row wrap" style={{ marginTop: 10 }}>
                        {dataset.user_reviewed && (
                          <Pill tone={ratingTone(dataset.user_review_rating)}>
                            ★ Avaliado · {ratingLabel(dataset.user_review_rating)}
                          </Pill>
                        )}
                        <details className="inline-details">
                          <summary className={dataset.user_reviewed ? 'btn success sm' : 'btn primary sm'}>
                            {dataset.user_reviewed ? 'Editar avaliação' : 'Avaliar dataset'}
                          </summary>
                          <FormAction onSubmit={form => post(`/moderation/datasets/${id}/reviews`, { rating: Number(form.get('rating')), comment: form.get('comment') })} label="Submeter avaliação">
                            <p className="muted small">A avaliação fica disponível após descarregar o dataset.</p>
                            <label>Avaliação<select name="rating" defaultValue={dataset.user_review_rating != null ? String(dataset.user_review_rating) : '1'}><option value="1">BOM</option><option value="0">NEUTRA</option><option value="-1">MAU</option></select></label>
                            <label>Comentário<textarea name="comment" maxLength={500} /></label>
                          </FormAction>
                        </details>
                      </div>
                    )}
                    {!user && <button className="btn primary sm" onClick={login}>Avaliar</button>}
                    {dataset.reviews?.length ? dataset.reviews.map(review => (
                      <article className="review-item" key={review.review_id} style={review.hidden ? { opacity: 0.55 } : undefined}>
                        <div className="row-between">
                          <div className="row">
                            <strong>{review.user__nome}</strong>
                            <RatingPill value={review.rating} />
                            {review.hidden && <Pill tone="orange">ocultada</Pill>}
                          </div>
                          {user?.roles.includes('moderador') && (
                            <button
                              className="btn ghost xs"
                              onClick={() => void action.run(
                                () => post(`/moderation/reviews/${review.review_id}/visibility`, { hidden: !review.hidden }),
                                review.hidden ? 'Review reposta.' : 'Review ocultada.',
                              )}
                            >
                              {review.hidden ? 'Repor review' : 'Ocultar review'}
                            </button>
                          )}
                        </div>
                        <p>{review.comment || 'Sem comentário.'}</p>
                        {review.created_at && <small className="muted">{timeAgo(review.created_at)}</small>}
                      </article>
                    )) : <Empty>Ainda não existem avaliações visíveis.</Empty>}
                  </div>
                )}

                {tab === 'versions' && (
                  <div className="tab-content">
                    <div className="version-item">
                      <div>
                        <strong>{dataset.dataset_version}</strong>
                        <p className="muted">Versão atual · {dataset.is_certified ? 'certificada' : 'não certificada'} · {dataset.review_count} reviews</p>
                      </div>
                      {isOwner && user?.roles.includes('contribuidor') && <Link className="btn ghost sm" to={`/upload/${id}`}>Publicar nova versão</Link>}
                    </div>
                    <p className="muted small">Uma nova versão é imutável e apaga reviews e certificação anteriores.</p>
                  </div>
                )}
              </div>

              <aside className="detail-side">
                <Panel title="Obter dataset" subtitle={`${dataset.dataset_version} · CSV`} className="dataset-download-panel">
                  <div className="dataset-report">
                    {user ? (
                      <details className="inline-details">
                        <summary className="btn ghost block">Reportar problema</summary>
                        <FormAction onSubmit={form => post('/moderation/reports', { dataset_id: Number(id), category: form.get('category'), description: form.get('description') })} label="Enviar report">
                          <label>Categoria<select name="category"><option value="ficheiro_corrompido">Ficheiro corrompido</option><option value="metadados_incorretos">Metadados incorretos</option><option value="dados_falsos">Dados falsos</option><option value="privacidade">Privacidade</option></select></label>
                          <label>Descrição<textarea name="description" required /></label>
                        </FormAction>
                      </details>
                    ) : (
                      <button className="btn ghost block" onClick={login}>Reportar problema</button>
                    )}
                  </div>
                  <button className={dataset.user_downloaded ? 'btn success block' : 'btn primary block'} onClick={download}>
                    {dataset.user_downloaded ? <><Check size={15} /> Descarregado · Descarregar novamente</> : <><Download size={15} /> Descarregar CSV</>}
                  </button>
                  {!user && <p className="muted small">Requer sessão iniciada · sem sessão vai para login</p>}
                  {isPrivate && !isOwner && (
                    user ? (
                      <>
                        {dataset.user_access_status && (
                          <div style={{ marginTop: 8 }}>
                            <Pill tone={accessStatusTone(dataset.user_access_status)}>
                              {accessStatusLabel(dataset.user_access_status)}
                            </Pill>
                          </div>
                        )}
                        {dataset.user_access_status !== 'aprovado' && dataset.user_access_status !== 'pendente' && dataset.user_access_status !== 'em_validacao' && (
                          <details className="inline-details">
                            <summary className={dataset.user_access_status === 'rejeitado' ? 'btn danger block' : 'btn ghost block'}>
                              {dataset.user_access_status === 'rejeitado' ? 'Submeter novo pedido' : 'Pedir acesso'}
                            </summary>
                            <FormAction onSubmit={form => post(`/access/datasets/${id}`, form)} label="Enviar pedido">
                              <label>Justificação<textarea name="justification" required /></label>
                              {Number(dataset.price) > 0 && <label>Comprovativo de pagamento (PDF, PNG ou JPG; máx. 2 MB)<input name="proof" type="file" accept=".pdf,.png,.jpg,.jpeg" required /></label>}
                            </FormAction>
                          </details>
                        )}
                      </>
                    ) : <button className="btn ghost block" onClick={login}>Pedir acesso</button>
                  )}
                </Panel>

                <Panel title="Métricas">
                  <div className="metrics-row">
                    <div><span className="muted small">Downloads</span><strong className="blue">{formatNumber(dataset.downloads)}</strong></div>
                    <div><span className="muted small">Reviews</span><strong className="orange">{dataset.review_count}</strong></div>
                    <div><span className="muted small">Certificação</span><strong className={dataset.is_certified ? 'green' : 'muted'}>{dataset.is_certified ? 'Aprovada' : 'Não certificado'}</strong></div>
                  </div>
                  <ReviewGauge value={dataset.avg_rating} count={dataset.review_count} good={dataset.reviews_bom} neutral={dataset.reviews_neutra} bad={dataset.reviews_mau} />
                </Panel>

                <Panel title="Contribuidor">
                  <div className="contributor-row">
                    <Avatar name={dataset.owner_name} size={38} />
                    <div>
                      <strong>{dataset.owner_name}</strong>
                      <p className="muted small">{dataset.owner_affiliation || 'Argus'}</p>
                    </div>
                  </div>
                  {!user ? (
                    <button className="btn ghost block" onClick={login}>Enviar mensagem ao contribuidor</button>
                  ) : !isOwner ? (
                    <details className="inline-details">
                      <summary className="btn ghost block">Enviar mensagem ao contribuidor</summary>
                      <FormAction onSubmit={form => post('/moderation/messages', { receiver_id: dataset.owner_id, dataset_id: Number(id), body: form.get('body') })} label="Enviar mensagem">
                        <label>Mensagem<textarea name="body" required /></label>
                      </FormAction>
                    </details>
                  ) : null}
                </Panel>

                <Panel title="Metadados">
                  <div className="meta-list">
                    <div><span>Versão</span><strong>{dataset.dataset_version}</strong></div>
                    <div><span>Sample rate</span><strong>{dataset.sample_rate == null ? '—' : `${Number(dataset.sample_rate)} Hz`}</strong></div>
                    <div><span>Dispositivo</span><strong>{dataset.device_model || '—'}</strong></div>
                    <div><span>Conexão</span><strong>{dataset.connection === 'wired' ? 'Wired' : 'Wireless'}</strong></div>
                    <div><span>Publicado</span><strong>{formatDate(dataset.created_at)}</strong></div>
                  </div>
                </Panel>

                {isOwner && user?.roles.includes('contribuidor') && (
                  <Panel title="Ações do contribuidor">
                    {dataset.user_certification_status && (
                      <div style={{ marginBottom: 8 }}>
                        <Pill tone={certStatusTone(dataset.user_certification_status)}>
                          {certStatusLabel(dataset.user_certification_status)}
                        </Pill>
                      </div>
                    )}
                    <Link className="btn ghost block" to={`/upload/${id}`}>Publicar nova versão</Link>
                    {dataset.user_certification_status !== 'pendente' && dataset.user_certification_status !== 'aprovado' && (
                      <details className="inline-details">
                        <summary className={dataset.user_certification_status === 'rejeitado' ? 'btn warning block' : 'btn ghost block'}>
                          {dataset.user_certification_status === 'rejeitado' ? 'Pedir nova certificação' : 'Pedir certificação'}
                        </summary>
                        <FormAction onSubmit={form => {
                          if (!(form.get('evidence') as File)?.size) form.delete('evidence');
                          return post(`/moderation/datasets/${id}/certifications`, form);
                        }} label="Pedir certificação">
                          <p className="muted small">A certificação valida a origem real, não a qualidade. Robô real e ausência de simulação são obrigatórios; calibração documentada é recomendada.</p>
                          <label className="check"><input type="checkbox" name="real_robot" value="true" required /><span>Confirmo que os dados foram recolhidos por um robô real.</span></label>
                          <label className="check"><input type="checkbox" name="not_simulated" value="true" required /><span>Confirmo que os dados não são simulados nem gerados digitalmente.</span></label>
                          <label>Robô<textarea name="robot_desc" required /></label>
                          <label>Ambiente<textarea name="env_desc" required /></label>
                          <label>Evidência obrigatória (PDF, PNG ou JPG; máx. 10 MB)<input type="file" name="evidence" accept=".pdf,.png,.jpg,.jpeg" required /></label>
                          <label className="check"><input type="checkbox" name="calibration_documented" value="true" /><span>Anexo documentação de calibração (recomendado).</span></label>
                        </FormAction>
                      </details>
                    )}
                  </Panel>
                )}
              </aside>
            </div>
          </>
        )}
      </Load>
    </div>
  );
}

export function Rankings() {
  const [tab, setTab] = useState('downloads');
  const { data: byDownloads, isLoading, error } = useData<Dataset[]>('/catalog/rankings?by=downloads&limit=10');
  const { data: byRating } = useData<Dataset[]>('/catalog/rankings?by=rating&limit=10');
  const { data: all } = useData<{ total: number; items: Dataset[] }>('/catalog/datasets?limit=100');

  const items = tab === 'rating' ? (byRating ?? []) : (byDownloads ?? []);
  const certified = (all?.items ?? []).filter(d => d.is_certified);
  const contributors = useMemo(() => {
    const map = new Map<number, { id: number; name: string; downloads: number; datasets: number; ratingSum: number; ratingCount: number }>();
    for (const d of all?.items ?? []) {
      const entry = map.get(d.owner_id) ?? { id: d.owner_id, name: d.owner_name, downloads: 0, datasets: 0, ratingSum: 0, ratingCount: 0 };
      entry.downloads += d.downloads;
      entry.datasets += 1;
      if (d.avg_rating != null) { entry.ratingSum += d.avg_rating; entry.ratingCount += 1; }
      map.set(d.owner_id, entry);
    }
    return [...map.values()].sort((a, b) => b.downloads - a.downloads);
  }, [all]);

  const globalStats = useMemo(() => {
    const list = all?.items ?? [];
    const rated = list.filter(d => d.avg_rating != null);
    const avg = rated.length ? rated.reduce((sum, d) => sum + (d.avg_rating ?? 0), 0) / rated.length : null;
    const reviews = list.reduce((sum, d) => sum + d.review_count, 0);
    const certifiedCount = list.filter(d => d.is_certified).length;
    return { avg, reviews, total: list.length, certifiedCount };
  }, [all]);

  const podium = items.slice(0, 3);
  const orderedPodium = [podium[1], podium[0], podium[2]].filter(Boolean);

  return (
    <div className="page-inner">
      <div className="page-title row-between">
        <div>
          <h1>Rankings &amp; métricas</h1>
          <p>Datasets e contribuidores com melhor desempenho na plataforma</p>
        </div>
        <select className="select-sm" aria-label="Período"><option>Últimos 30 dias</option><option>Últimos 7 dias</option><option>Últimos 90 dias</option></select>
      </div>

      <Tabs
        active={tab}
        onChange={setTab}
        items={[
          { key: 'downloads', label: 'Mais descarregados' },
          { key: 'rating', label: 'Melhor avaliados' },
          { key: 'contributors', label: 'Contribuidores' },
          { key: 'certified', label: 'Certificados' },
        ]}
      />

      {tab === 'contributors' ? (
        <Panel title="Contribuidores" subtitle="Por downloads totais dos datasets públicos">
          <div className="table-scroll">
            <table className="data-table">
              <thead><tr><th>POS</th><th>CONTRIBUIDOR</th><th>DATASETS</th><th>DOWNLOADS</th><th>AVALIAÇÃO MÉDIA</th></tr></thead>
              <tbody>
                {contributors.map((c, index) => (
                  <tr key={c.id}>
                    <td className="mono">{index + 1}</td>
                    <td><Link to={`/contributors/${c.id}`}>{c.name}</Link></td>
                    <td>{c.datasets}</td>
                    <td>{formatNumber(c.downloads)}</td>
                    <td><RatingPill value={c.ratingCount ? c.ratingSum / c.ratingCount : null} /></td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </Panel>
      ) : tab === 'certified' ? (
        <Panel title="Datasets certificados" subtitle="Dados reais, recolhidos por robôs reais">
          <div className="table-scroll">
            <table className="data-table">
              <thead><tr><th>POS</th><th>DATASET</th><th>CONTRIBUIDOR</th><th>DOWNLOADS</th><th>AVALIAÇÃO</th><th>PREÇO</th><th>ESTADO</th></tr></thead>
              <tbody>
                {certified.map((d, index) => (
                  <tr key={d.dataset_id}>
                    <td className="mono">{index + 1}</td>
                    <td><Link to={`/datasets/${d.dataset_id}`}>{d.name}</Link></td>
                    <td>{d.owner_name}</td>
                    <td>{formatNumber(d.downloads)}</td>
                    <td><RatingPill value={d.avg_rating} /></td>
                    <td>{Number(d.price) > 0 ? formatPrice(d.price) : '—'}</td>
                    <td><Pill tone="green">certificado</Pill></td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </Panel>
      ) : (
        <>
          <Load loading={isLoading} error={error}>
            <div className="podium">
              {orderedPodium.map(dataset => {
                const rank = items.findIndex(d => d.dataset_id === dataset.dataset_id) + 1;
                return (
                  <article className={`podium-card ${rank === 1 ? 'top' : ''}`} key={dataset.dataset_id}>
                    <div className="row-between">
                      <span className="podium-rank">#{rank}</span>
                      <RatingPill value={dataset.avg_rating} />
                    </div>
                    <Link to={`/datasets/${dataset.dataset_id}`} className="podium-name">{dataset.name}</Link>
                    <span className="muted small">{dataset.owner_name}</span>
                    <div className="podium-downloads"><strong>{formatNumber(dataset.downloads)}</strong><span>downloads</span></div>
                  </article>
                );
              })}
            </div>

            <div className="rankings-grid">
              <Panel title="Top 10 datasets" subtitle="Por número de downloads · últimos 30 dias">
                <div className="table-scroll">
                  <table className="data-table">
                    <thead><tr><th>POS</th><th>DATASET</th><th>CONTRIBUIDOR</th><th>DOWNLOADS</th><th>AVALIAÇÃO</th><th>PREÇO</th><th>ESTADO</th></tr></thead>
                    <tbody>
                      {items.map((d, index) => (
                        <tr key={d.dataset_id}>
                          <td className={`mono ${index < 3 ? 'orange' : ''}`}>{index + 1}</td>
                          <td><Link to={`/datasets/${d.dataset_id}`} className="row-inline"><Box size={14} /> {d.name}</Link></td>
                          <td>{d.owner_name}</td>
                          <td>{formatNumber(d.downloads)}</td>
                          <td><RatingPill value={d.avg_rating} /></td>
                          <td>{Number(d.price) > 0 ? formatPrice(d.price) : '—'}</td>
                          <td>{d.is_certified ? <Pill tone="green">certificado</Pill> : <Pill tone={visibilityTone(d.visibility)}>{d.visibility === 'publico' ? 'público' : 'privado'}</Pill>}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </Panel>

              <div className="rankings-side">
                <Panel title="Como calculamos">
                  <ul className="bullet-list">
                    <li>Downloads únicos por utilizador e dataset.</li>
                    <li>Avaliação média das reviews visíveis (-1 a +1).</li>
                    <li>Desempate por certificação ativa.</li>
                    <li>Período configurável (7/30/90 dias).</li>
                  </ul>
                </Panel>
                <Panel title="Avaliação global" subtitle="Média das reviews visíveis">
                  <div className="global-rating">
                    <strong>{formatRating(globalStats.avg)}</strong><span>/ 1,00</span>
                  </div>
                  <div className="gauge-bar"><span style={{ left: `${globalStats.avg == null ? 50 : Math.max(0, Math.min(100, (globalStats.avg + 1) * 50))}%` }} /></div>
                  <p className="muted small">{globalStats.total} datasets · {globalStats.reviews} reviews</p>
                  <p className="muted small">{globalStats.total ? Math.round((globalStats.certifiedCount / globalStats.total) * 100) : 0}% dos datasets certificados</p>
                  <Link className="btn ghost block" to="/">Ver relatório completo</Link>
                </Panel>
              </div>
            </div>
          </Load>
        </>
      )}
    </div>
  );
}

export function Contributor() {
  const { id } = useParams();
  const user = useUser();
  const { data, isLoading, error } = useData<{ user_id: number; nome: string; affiliation: string | null; created_at: string; datasets: Dataset[] }>(`/catalog/contributors/${id}`);
  const [tab, setTab] = useState('datasets');

  const datasets = data?.datasets ?? [];
  const detailQueries = useQueries({
    queries: datasets.slice(0, 6).map(dataset => ({
      queryKey: [`/catalog/datasets/${dataset.dataset_id}`],
      queryFn: () => api<Dataset>(`/catalog/datasets/${dataset.dataset_id}`),
      enabled: !!data,
      retry: false,
    })),
  });
  const details = detailQueries.map(q => q.data).filter(Boolean) as Dataset[];
  const recentReviews = details.flatMap(d => (d.reviews ?? []).map(review => ({ ...review, datasetName: d.name, datasetId: d.dataset_id }))).slice(0, 4);
  const certified = datasets.filter(d => d.is_certified);

  const stats = useMemo(() => {
    const downloads = datasets.reduce((sum, d) => sum + d.downloads, 0);
    const rated = datasets.filter(d => d.avg_rating != null);
    const avg = rated.length ? rated.reduce((sum, d) => sum + (d.avg_rating ?? 0), 0) / rated.length : null;
    const reviews = datasets.reduce((sum, d) => sum + d.review_count, 0);
    return { downloads, avg, reviews, certified: certified.length };
  }, [datasets, certified.length]);

  return (
    <div className="profile-page">
      <Load loading={isLoading} error={error}>
        {data && (
          <>
            <section className="profile-hero">
              <div className="profile-hero-main">
                <Avatar name={data.nome} size={76} />
                <div>
                  <h1>{data.nome}</h1>
                  <p className="muted">{data.affiliation || 'Contribuidor Argus'}</p>
                  <div className="dataset-tags">
                    <Pill tone="orange">contribuidor</Pill>
                    {certified.length > 0 && <Pill tone="green">verificado</Pill>}
                  </div>
                  <p className="muted small">{datasets.length} datasets publicados.</p>
                </div>
              </div>
              <div className="profile-hero-actions">
                {!user ? (
                  <button className="btn ghost" onClick={login}>Enviar mensagem</button>
                ) : user.user_id !== data.user_id ? (
                  <Link className="btn ghost" to={`/messages?user=${data.user_id}`}>Enviar mensagem</Link>
                ) : null}
                <span className="muted small">Membro desde {formatDate(data.created_at)}</span>
              </div>
            </section>

            <div className="profile-stats">
              <div><strong>{datasets.length}</strong><span>Datasets</span></div>
              <div><strong>{formatNumber(stats.downloads)}</strong><span>Downloads</span></div>
              <div><strong>{formatRating(stats.avg)}</strong><span>Avaliação média</span></div>
              <div><strong>{stats.certified}</strong><span>Certificados</span></div>
              <div><strong>{stats.reviews}</strong><span>Reviews escritas</span></div>
            </div>

            <Tabs
              active={tab}
              onChange={setTab}
              items={[
                { key: 'datasets', label: 'Datasets', count: datasets.length },
                { key: 'reviews', label: 'Reviews', count: stats.reviews },
                { key: 'certifications', label: 'Certificações', count: stats.certified },
                { key: 'about', label: 'Sobre' },
              ]}
            />

            {tab === 'datasets' && (
              <div className="profile-grid">
                <div className="profile-datasets">
                  {datasets.length ? datasets.map(dataset => (
                    <article className="profile-dataset-card" key={dataset.dataset_id}>
                      <div className="row">
                        <div className={`dataset-icon tone-${datasetIconTone(dataset)}`}><Box size={18} /></div>
                        <div>
                          <Link to={`/datasets/${dataset.dataset_id}`} className="dataset-name">{dataset.name}</Link>
                          <span className="muted small">{dataset.dataset_version} · {dataset.sensor_count ?? dataset.sensors?.length ?? 0} sensores</span>
                        </div>
                      </div>
                      <div className="dataset-tags">
                        {dataset.is_certified && <Pill tone="green">✓ Certificado</Pill>}
                        {dataset.user_downloaded && <Pill tone="green">↓ Descarregado</Pill>}
                        {dataset.user_reviewed && <Pill tone={ratingTone(dataset.user_review_rating)}>★ Avaliado</Pill>}
                      </div>
                      <p className="muted small">{dataset.description}</p>
                      <div className="row-between">
                        <div className="row">
                          <span className="muted small"><Download size={13} /> {formatNumber(dataset.downloads)}</span>
                          <RatingPill value={dataset.avg_rating} />
                        </div>
                        <Link to={`/datasets/${dataset.dataset_id}`} className="link-blue">Ver ficha</Link>
                      </div>
                      <div className="dataset-tags">{dataset.tags?.map(tag => <Pill key={tag} tone="blue">{tag}</Pill>)}</div>
                    </article>
                  )) : <Empty>Este contribuidor ainda não publicou datasets públicos.</Empty>}
                </div>
                <aside className="profile-side">
                  <Panel title="Reviews recentes" subtitle={`${stats.reviews} avaliações escritas`}>
                    {recentReviews.length ? recentReviews.map(review => (
                      <article className="review-mini" key={review.review_id}>
                        <div className="row-between">
                          <Link to={`/datasets/${review.datasetId}`} className="link-blue small">{review.datasetName}</Link>
                          <RatingPill value={review.rating} />
                        </div>
                        <p className="muted small">{review.comment || 'Sem comentário.'}</p>
                        {review.created_at && <small className="muted">{timeAgo(review.created_at)}</small>}
                      </article>
                    )) : <Empty>Sem reviews recentes.</Empty>}
                  </Panel>
                  <Panel title="Certificações">
                    {certified.length ? certified.map(dataset => (
                      <div className="cert-mini" key={dataset.dataset_id}>
                        <Check size={15} className="green" />
                        <div>
                          <strong>{dataset.name}</strong>
                          <span className="muted small">Aprovada · {dataset.dataset_version}</span>
                        </div>
                      </div>
                    )) : <Empty>Sem datasets certificados.</Empty>}
                  </Panel>
                </aside>
              </div>
            )}

            {tab === 'reviews' && (
              <Panel title="Reviews escritas">
                {recentReviews.length ? recentReviews.map(review => (
                  <article className="review-item" key={review.review_id}>
                    <div className="row-between"><Link to={`/datasets/${review.datasetId}`} className="link-blue">{review.datasetName}</Link><RatingPill value={review.rating} /></div>
                    <p>{review.comment || 'Sem comentário.'}</p>
                  </article>
                )) : <Empty>Sem reviews visíveis.</Empty>}
              </Panel>
            )}

            {tab === 'certifications' && (
              <Panel title="Certificações">
                {certified.length ? certified.map(dataset => (
                  <div className="cert-mini" key={dataset.dataset_id}>
                    <Check size={15} className="green" />
                    <div><strong>{dataset.name}</strong><span className="muted small">Aprovada · {dataset.dataset_version}</span></div>
                  </div>
                )) : <Empty>Sem datasets certificados.</Empty>}
              </Panel>
            )}

            {tab === 'about' && (
              <Panel title="Sobre">
                <p className="muted">{data.nome} · {data.affiliation || 'Argus'} · membro desde {formatDate(data.created_at)}.</p>
                <p className="muted">{datasets.length} datasets publicados, {stats.certified} certificados.</p>
              </Panel>
            )}
          </>
        )}
      </Load>
    </div>
  );
}

export function Library() {
  const user = useUser();
  const { data, isLoading, error } = useData<Dataset[]>('/catalog/library', !!user);
  const requests = useData<Access[]>('/access/mine', !!user && !!user.roles.includes('investigador'));
  const [filter, setFilter] = useState('');
  const [sort, setSort] = useState<'recent' | 'name'>('recent');
  const action = useAction();

  const datasets = data ?? [];
  const detailQueries = useQueries({
    queries: datasets.map(dataset => ({
      queryKey: [`/catalog/datasets/${dataset.dataset_id}`],
      queryFn: () => api<Dataset>(`/catalog/datasets/${dataset.dataset_id}`),
      enabled: !!user,
      retry: false,
    })),
  });
  const details = detailQueries.map(q => q.data).filter(Boolean) as Dataset[];
  const detailMap = new Map(details.map(d => [d.dataset_id, d]));

  const approved = (requests.data ?? []).filter(r => r.status === 'aprovado');
  const approvedMap = new Map(approved.map(r => [r.dataset_id, r]));

  const filtered = useMemo(() => {
    const list = datasets.filter(d => `${d.name} ${d.owner_name}`.toLowerCase().includes(filter.toLowerCase()));
    return sort === 'name' ? [...list].sort((a, b) => a.name.localeCompare(b.name)) : list;
  }, [datasets, filter, sort]);

  const stats = useMemo(() => {
    const downloads = datasets.reduce((sum, d) => sum + d.downloads, 0);
    const certified = datasets.filter(d => d.is_certified).length;
    const spent = approved.reduce((sum, r) => sum + (Number(r.price) > 0 ? Number(r.price) : 0), 0);
    const purchases = approved.filter(r => Number(r.price) > 0).length;
    return { downloads, certified, spent, purchases };
  }, [datasets, approved]);

  const pendingReviews = datasets.filter(d => {
    if (d.user_reviewed !== undefined) return !d.user_reviewed;
    const detail = detailMap.get(d.dataset_id);
    if (!detail) return false;
    return !(detail.reviews ?? []).some(r => r.user__nome === user?.nome);
  });

  async function download(datasetId: number) {
    await action.run(async () => {
      const result = await api<{ download_url: string }>(`/access/datasets/${datasetId}/download`);
      window.location.assign(result.download_url);
    }, 'Download iniciado.');
  }

  function accessType(dataset: Dataset) {
    const request = approvedMap.get(dataset.dataset_id);
    if (request) return Number(request.price) > 0 ? `comprado · ${formatPrice(request.price)}` : 'pedido aprovado';
    return 'público';
  }

  return (
    <div className="page-inner">
      <div className="page-title row-between">
        <div>
          <h1>A minha biblioteca</h1>
          <p>Datasets que descarregaste ou para os quais tens acesso</p>
        </div>
        <Link className="btn ghost" to="/">Explorar catálogo</Link>
      </div>

      {!user ? <Empty>Inicie sessão para consultar a biblioteca. <a href="/login/">Entrar</a></Empty> : (
        <>
          <div className="stats-grid four">
            <StatCard label="Downloads" value={formatNumber(stats.downloads)} delta="+5 este mês" />
            <StatCard label="Datasets distintos" value={datasets.length} delta={`${stats.certified} certificados`} />
            <StatCard label="Acessos ativos" value={approved.length} delta="vitalícios" />
            <StatCard label="Total gasto" value={formatPrice(stats.spent)} delta={`${stats.purchases} compras`} />
          </div>

          <Load loading={isLoading} error={error}>
            <Panel
              title="Datasets na biblioteca"
              subtitle={`${datasets.length} datasets · ordenados por último download`}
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
                    <thead><tr><th>DATASET</th><th>VERSÃO</th><th>TIPO DE ACESSO</th><th>DESCARREGADO</th><th>AVALIAÇÃO</th><th className="right">AÇÕES</th></tr></thead>
                    <tbody>
                      {filtered.map(dataset => {
                        const detail = detailMap.get(dataset.dataset_id);
                        const myReview = (detail?.reviews ?? []).find(r => r.user__nome === user.nome);
                        const reviewed = dataset.user_reviewed ?? !!myReview;
                        const myRating = dataset.user_review_rating ?? myReview?.rating ?? null;
                        const accessLabel = accessType(dataset);
                        const accessTone = accessLabel === 'público' ? 'blue' : 'green';
                        return (
                          <tr key={dataset.dataset_id}>
                            <td>
                              <div className="row-inline">
                                <div className={`dataset-icon tone-${datasetIconTone(dataset)}`}><Box size={15} /></div>
                                <div>
                                  <Link to={`/datasets/${dataset.dataset_id}`} className="dataset-name">{dataset.name}</Link>
                                  <span className="muted small">{dataset.owner_name}</span>
                                </div>
                              </div>
                            </td>
                            <td className="mono">{dataset.dataset_version}</td>
                            <td>
                              <Pill tone={accessTone}>{accessLabel}</Pill>
                            </td>
                            <td className="muted">{dataset.user_downloaded ? timeAgo(dataset.updated_at) : 'Por descarregar'}</td>
                            <td><RatingPill value={dataset.avg_rating} /></td>
                            <td className="right">
                              <div className="row end">
                                <button
                                  className={dataset.user_downloaded ? 'btn success sm' : 'btn info sm'}
                                  onClick={() => void download(dataset.dataset_id)}
                                >
                                  {dataset.user_downloaded ? '✓ Descarregado' : 'Descarregar'}
                                </button>
                                {reviewed ? (
                                  <Pill tone={ratingTone(myRating)}>
                                    ✓ Avaliado{myRating != null ? ` · ${ratingLabel(myRating)}` : ''}
                                  </Pill>
                                ) : (
                                  <details className="inline-details">
                                    <summary className="btn warning sm">Avaliar</summary>
                                    <FormAction onSubmit={form => post(`/moderation/datasets/${dataset.dataset_id}/reviews`, { rating: Number(form.get('rating')), comment: form.get('comment') })} label="Submeter">
                                      <label>Avaliação<select name="rating"><option value="1">BOM</option><option value="0">NEUTRA</option><option value="-1">MAU</option></select></label>
                                      <label>Comentário<textarea name="comment" maxLength={500} /></label>
                                    </FormAction>
                                  </details>
                                )}
                              </div>
                            </td>
                          </tr>
                        );
                      })}
                    </tbody>
                  </table>
                </div>
              ) : <Empty>Ainda não tens datasets na biblioteca. Explora o catálogo para começar.</Empty>}
            </Panel>
          </Load>
          {action.feedback}

          <div className="library-bottom">
            <Panel title="Avaliações pendentes" subtitle="Datasets que descarregaste e ainda não avaliaste">
              {pendingReviews.length ? pendingReviews.map(dataset => (
                <div className="pending-review" key={dataset.dataset_id}>
                  <Star size={15} className="orange" />
                  <div>
                    <strong>{dataset.name}</strong>
                    <span className="muted small">{dataset.owner_name} · descarregado {timeAgo(dataset.updated_at)}</span>
                  </div>
                  <details className="inline-details">
                    <summary className="btn primary sm">Avaliar</summary>
                    <FormAction onSubmit={form => post(`/moderation/datasets/${dataset.dataset_id}/reviews`, { rating: Number(form.get('rating')), comment: form.get('comment') })} label="Submeter">
                      <label>Avaliação<select name="rating"><option value="1">BOM</option><option value="0">NEUTRA</option><option value="-1">MAU</option></select></label>
                      <label>Comentário<textarea name="comment" maxLength={500} /></label>
                    </FormAction>
                  </details>
                </div>
              )) : <Empty>Não há avaliações pendentes.</Empty>}
            </Panel>
            <Panel title="Acessos permanentes">
              {approved.length ? approved.map(request => (
                <div className="permanent-access" key={request.access_id}>
                  <Check size={15} className="green" />
                  <div>
                    <strong>{request.dataset_name}</strong>
                    <span className="green small">Acesso aprovado · sem data de expiração</span>
                  </div>
                </div>
              )) : <Empty>Sem acessos permanentes.</Empty>}
              <p className="muted small">Os acessos pagos são vitalícios — não expiram. Não é necessário renovar nem voltar a pagar.</p>
            </Panel>
          </div>
        </>
      )}
    </div>
  );
}
