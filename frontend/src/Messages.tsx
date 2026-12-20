import { useMemo, useState, type FormEvent } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { Box, MoreVertical, Paperclip, Search, Send } from 'lucide-react';
import { datasetIconTone, post, timeAgo, visibilityTone, type Dataset } from './api';
import {
  Avatar, Empty, Load, Panel, Pill, RatingPill, RequireUser, useAction, useData, useUser,
} from './common';

type Message = {
  message_id: number;
  dataset_id: number | null;
  dataset_name: string | null;
  sender_id: number;
  sender_name: string;
  receiver_id: number;
  receiver_name: string;
  parent_id: number | null;
  body: string;
  created_at: string;
  read_at: string | null;
};

type Contact = { user_id: number; nome: string; affiliation: string | null };
type DatasetList = { total: number; items: Dataset[] };

export function Messages() {
  const user = useUser();
  const [params, setParams] = useSearchParams();
  const [contactQuery, setContactQuery] = useState('');
  const [contactPickerOpen, setContactPickerOpen] = useState(true);
  const [conversationQuery, setConversationQuery] = useState('');
  const [contextDataset, setContextDataset] = useState<string | null>(params.get('dataset'));
  const conversationId = Number(params.get('user') || 0);
  const { data: messages, isLoading, error } = useData<Message[]>('/moderation/messages', !!user);
  const contacts = useData<Contact[]>('/users/directory', !!user);
  const filteredContacts = (contacts.data ?? []).filter(contact =>
    `${contact.nome} ${contact.affiliation ?? ''}`.toLowerCase().includes(contactQuery.toLowerCase()),
  );
  const datasets = useData<DatasetList>('/catalog/datasets?limit=100', !!user);
  const action = useAction();

  const grouped = useMemo(() => {
    const groups = new Map<number, { name: string; items: Message[] }>();
    for (const message of messages ?? []) {
      const otherId = message.sender_id === user?.user_id ? message.receiver_id : message.sender_id;
      const otherName = message.sender_id === user?.user_id ? message.receiver_name : message.sender_name;
      const group = groups.get(otherId) ?? { name: otherName, items: [] };
      group.items.push(message);
      groups.set(otherId, group);
    }
    return [...groups.entries()].map(([id, group]) => ({ id, ...group }))
      .sort((a, b) => Date.parse(b.items[0].created_at) - Date.parse(a.items[0].created_at));
  }, [messages, user?.user_id]);

  const filteredGroups = grouped.filter(group => {
    if (!conversationQuery) return true;
    const last = group.items[0];
    return `${group.name} ${last.dataset_name ?? ''} ${last.body}`.toLowerCase().includes(conversationQuery.toLowerCase());
  });

  const selected = grouped.find(group => group.id === conversationId);
  const thread = selected?.items.slice().sort((a, b) => Date.parse(a.created_at) - Date.parse(b.created_at)) ?? [];
  const lastMessage = thread[thread.length - 1];
  const activeDatasetId = contextDataset === null
    ? (lastMessage?.dataset_id ? String(lastMessage.dataset_id) : '')
    : contextDataset;
  const activeDataset = datasets.data?.items.find(d => String(d.dataset_id) === activeDatasetId);

  function chooseContact(id: number) {
    setParams({ user: String(id) });
  }

  async function send(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const formElement = event.currentTarget;
    const form = new FormData(formElement);
    const receiverId = conversationId || Number(form.get('receiver_id'));
    if (!receiverId) return;
    await action.run(async () => {
      const datasetId = activeDatasetId ? Number(activeDatasetId) : null;
      await post('/moderation/messages', {
        receiver_id: receiverId,
        dataset_id: datasetId,
        parent_id: thread[thread.length - 1]?.message_id ?? null,
        body: form.get('body'),
      });
      formElement.reset();
    }, 'Mensagem enviada.');
  }

  return (
    <RequireUser>
      <div className="page-inner">
        <div className="page-title">
          <h1>Mensagens</h1>
          <p>Conversas diretas entre utilizadores · o dataset é apenas contexto</p>
        </div>
        <Load loading={isLoading} error={error}>
          <div className="messages-layout">
            <Panel className="conversation-panel">
              <div className="input-icon"><Search size={14} /><input value={conversationQuery} onChange={e => setConversationQuery(e.target.value)} placeholder="Pesquisar conversas…" /></div>
              <div className="conversation-list">
                {filteredGroups.length ? filteredGroups.map(group => {
                  const unread = group.items.filter(message => message.receiver_id === user?.user_id && !message.read_at).length;
                  const last = group.items[0];
                  return (
                    <button className={`conversation-item ${group.id === conversationId ? 'active' : ''}`} key={group.id} onClick={() => chooseContact(group.id)}>
                      <Avatar name={group.name} size={30} />
                      <div className="conversation-main">
                        <div className="row-between"><strong>{group.name}</strong><span className="muted small">{timeAgo(last.created_at)}</span></div>
                        {last.dataset_name && <span className="link-blue small">{last.dataset_name}</span>}
                        <span className="muted small ellipsis">{last.body}</span>
                      </div>
                      {unread > 0 && <span className="unread-badge">{unread}</span>}
                    </button>
                  );
                }) : <Empty>Ainda não tens conversas. Pesquisa um utilizador para iniciar uma.</Empty>}
              </div>
              <div className="new-conversation">
                <span className="section-label">NOVA CONVERSA</span>
                <div className="input-icon"><Search size={14} /><input value={contactQuery} onFocus={() => setContactPickerOpen(true)} onChange={e => setContactQuery(e.target.value)} placeholder="Pesquisar utilizador…" /></div>
                {contactPickerOpen && filteredContacts.slice(0, 5).map(contact => (
                  <button className="conversation-item" key={contact.user_id} onClick={() => chooseContact(contact.user_id)}>
                    <Avatar name={contact.nome} size={26} />
                    <div className="conversation-main"><strong>{contact.nome}</strong><span className="muted small">{contact.affiliation || 'Utilizador Argus'}</span></div>
                  </button>
                ))}
              </div>
            </Panel>

            <Panel className="thread-panel">
              {conversationId ? (
                <>
                  <div className="thread-head">
                    <Avatar name={selected?.name ?? 'Novo'} size={34} />
                    <div className="thread-head-main">
                      <strong>{selected?.name ?? 'Nova conversa'}</strong>
                      <span className="muted small">Conversa entre utilizadores</span>
                    </div>
                    <button className="icon-btn" aria-label="Mais opções"><MoreVertical size={16} /></button>
                  </div>
                  <div className="thread-messages">
                    {thread.length ? thread.map(message => (
                      <article className={`chat-message ${message.sender_id === user?.user_id ? 'sent' : 'received'}`} key={message.message_id}>
                        {message.sender_id !== user?.user_id && <Avatar name={message.sender_name} size={24} />}
                        <div className="chat-bubble">
                          {message.dataset_name && <Link to={`/datasets/${message.dataset_id}`} className="link-blue small">Contexto: {message.dataset_name}</Link>}
                          <p>{message.body}</p>
                          <small className="muted">{timeAgo(message.created_at)}</small>
                          {message.receiver_id === user?.user_id && !message.read_at && (
                            <button className="link-blue small" onClick={() => void action.run(() => post(`/moderation/messages/${message.message_id}/read`, {}), 'Mensagem marcada como lida.')}>Marcar como lida</button>
                          )}
                        </div>
                      </article>
                    )) : <Empty>Escreve a primeira mensagem para iniciar a conversa.</Empty>}
                  </div>
                  <form className="message-compose" onSubmit={send}>
                    <div className="compose-row">
                      <textarea name="body" required maxLength={5000} placeholder="Escrever resposta…" />
                      <button className="icon-btn" type="button" aria-label="Anexar"><Paperclip size={16} /></button>
                      <button className="btn primary" disabled={action.busy}><Send size={14} /> Enviar</button>
                    </div>
                    {action.feedback}
                  </form>
                </>
              ) : <Empty>Seleciona uma conversa ou pesquisa um utilizador para começar.</Empty>}
            </Panel>

            <Panel className="context-panel" title="Dataset em contexto">
              {activeDataset ? (
                <>
                  <div className={`context-hero tone-${datasetIconTone(activeDataset)}`}><Box size={22} /></div>
                  <Link to={`/datasets/${activeDataset.dataset_id}`} className="dataset-name">{activeDataset.name}</Link>
                  <span className="muted small">{activeDataset.owner_name} · {activeDataset.dataset_version}</span>
                  <div className="row wrap">
                    <Pill tone={visibilityTone(activeDataset.visibility)}>{activeDataset.visibility === 'publico' ? 'Público' : 'Privado'}</Pill>
                    <Pill tone={activeDataset.is_certified ? 'green' : 'muted'}>{activeDataset.is_certified ? '✓ Certificado' : 'Não certificado'}</Pill>
                  </div>
                  <div className="row"><span className="muted small">{activeDataset.downloads} downloads</span><RatingPill value={activeDataset.avg_rating} /></div>
                  <span className="section-label">TAGS</span>
                  <div className="dataset-tags">{activeDataset.tags?.map(tag => <Pill key={tag} tone="blue">{tag}</Pill>)}</div>
                  <Link className="btn ghost block sm" to={`/datasets/${activeDataset.dataset_id}`}>Ver ficha do dataset</Link>
                  <select value={activeDatasetId} onChange={e => setContextDataset(e.target.value)} aria-label="Mudar dataset em contexto">
                    <option value="">Nenhum</option>
                    {datasets.data?.items.map(dataset => <option value={dataset.dataset_id} key={dataset.dataset_id}>{dataset.name}</option>)}
                  </select>
                  <p className="muted small">A conversa é user-user. O dataset é só contexto e pode ser trocado a qualquer momento, sem criar nova conversa.</p>
                </>
              ) : (
                <>
                  <Empty>Sem dataset em contexto.</Empty>
                  <select value={activeDatasetId} onChange={e => setContextDataset(e.target.value)} aria-label="Mudar dataset em contexto">
                    <option value="">Nenhum</option>
                    {datasets.data?.items.map(dataset => <option value={dataset.dataset_id} key={dataset.dataset_id}>{dataset.name}</option>)}
                  </select>
                  <p className="muted small">A conversa é user-user. O dataset é opcional e pode ser definido a qualquer momento.</p>
                </>
              )}
            </Panel>
          </div>
        </Load>
      </div>
    </RequireUser>
  );
}
