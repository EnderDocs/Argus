import { useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { Check, KeyRound, Mail, Star } from 'lucide-react';
import { timeAgo } from './api';
import { Empty, Load, Panel, RequireUser, Tabs, Toggle, useData } from './common';

type NotificationItem = {
  type: 'message' | 'access' | 'review' | 'certification';
  id: number;
  created_at: string;
  title: string;
  dataset_id: number | null;
  user_id?: number;
};

const since = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString();

const typeMeta: Record<NotificationItem['type'], { icon: React.ReactNode; tone: string; label: string }> = {
  access: { icon: <KeyRound size={15} />, tone: 'orange', label: 'Pedidos' },
  message: { icon: <Mail size={15} />, tone: 'blue', label: 'Mensagens' },
  review: { icon: <Star size={15} />, tone: 'orange', label: 'Avaliações' },
  certification: { icon: <Check size={15} />, tone: 'green', label: 'Sistema' },
};

export function Notifications() {
  const { data, isLoading, error } = useData<NotificationItem[]>(
    `/notifications?since=${encodeURIComponent(since)}`,
  );
  const [tab, setTab] = useState('todas');
  const [readIds, setReadIds] = useState<Set<string>>(new Set());
  const [prefs, setPrefs] = useState({ access: true, messages: true, reviews: true, reports: true, weekly: false, news: false });

  const items = data ?? [];
  const keyOf = (item: NotificationItem) => `${item.type}-${item.id}`;
  const unread = items.filter(item => !readIds.has(keyOf(item)));
  const filtered = useMemo(() => {
    if (tab === 'todas') return items;
    if (tab === 'nao_lidas') return unread;
    if (tab === 'pedidos') return items.filter(i => i.type === 'access');
    if (tab === 'mensagens') return items.filter(i => i.type === 'message');
    return items.filter(i => i.type === 'certification' || i.type === 'review');
  }, [items, tab, unread]);

  const summary = useMemo(() => ({
    access: items.filter(i => i.type === 'access').length,
    messages: items.filter(i => i.type === 'message').length,
    reviews: items.filter(i => i.type === 'review').length,
    reports: 0,
  }), [items]);

  function markAllRead() {
    setReadIds(new Set(items.map(keyOf)));
  }

  return (
    <RequireUser>
      <div className="page-inner">
        <div className="page-title row-between">
          <div>
            <h1>Notificações</h1>
            <p>Tudo o que aconteceu nos teus datasets e pedidos</p>
          </div>
          <div className="row">
            <button className="btn ghost sm" onClick={markAllRead}>Marcar lidas</button>
            <Link className="btn ghost sm" to="/settings">Preferências</Link>
          </div>
        </div>
        <Tabs
          active={tab}
          onChange={setTab}
          items={[
            { key: 'todas', label: 'Todas', count: items.length },
            { key: 'nao_lidas', label: 'Não lidas', count: unread.length },
            { key: 'pedidos', label: 'Pedidos', count: summary.access },
            { key: 'mensagens', label: 'Mensagens', count: summary.messages },
            { key: 'sistema', label: 'Sistema', count: items.filter(i => i.type === 'certification').length },
          ]}
        />
        <Load loading={isLoading} error={error}>
          <div className="notifications-layout">
            <Panel className="notifications-list">
              {filtered.length ? filtered.map(item => {
                const meta = typeMeta[item.type];
                const isUnread = !readIds.has(keyOf(item));
                return (
                  <article className={`notification-row ${isUnread ? 'unread' : ''}`} key={keyOf(item)}>
                    <span className={`notification-icon tone-${meta.tone}`}>{meta.icon}</span>
                    <div className="notification-main">
                      <strong>{item.title}</strong>
                      <span className="muted small">{meta.label} · {timeAgo(item.created_at)}</span>
                    </div>
                    {isUnread && <span className="unread-dot" />}
                    {item.type === 'message'
                      ? <Link className="link-blue small" to={item.user_id ? `/messages?user=${item.user_id}` : '/messages'}>Abrir</Link>
                      : item.dataset_id && <Link className="link-blue small" to={`/datasets/${item.dataset_id}`}>Ver</Link>}
                  </article>
                );
              }) : <Empty>Não há notificações recentes. As novas mensagens e decisões aparecerão aqui.</Empty>}
            </Panel>

            <div className="notifications-side">
              <Panel title="Resumo" subtitle="Últimos 7 dias">
                <div className="summary-list">
                  <div><span className="muted small">Pedidos de acesso</span><strong className="orange">{summary.access}</strong></div>
                  <div><span className="muted small">Mensagens</span><strong className="blue">{summary.messages}</strong></div>
                  <div><span className="muted small">Avaliações</span><strong className="orange">{summary.reviews}</strong></div>
                  <div><span className="muted small">Reports</span><strong className="red">{summary.reports}</strong></div>
                </div>
                <p className="orange small"><strong>{unread.length} notificações não lidas</strong></p>
                <p className="muted small">Última atualização {items[0] ? timeAgo(items[0].created_at) : '—'}</p>
              </Panel>
              <Panel title="Preferências de alerta">
                {[
                  ['access', 'Novos pedidos de acesso'], ['messages', 'Novas mensagens'],
                  ['reviews', 'Avaliações nos meus datasets'], ['reports', 'Reports'],
                  ['weekly', 'Resumo semanal por email'], ['news', 'Novidades da plataforma'],
                ].map(([key, label]) => (
                  <div className="pref-row" key={key}>
                    <span>{label}</span>
                    <Toggle checked={prefs[key as keyof typeof prefs]} onChange={v => setPrefs(p => ({ ...p, [key]: v }))} label={label} />
                  </div>
                ))}
              </Panel>
            </div>
          </div>
        </Load>
      </div>
    </RequireUser>
  );
}
