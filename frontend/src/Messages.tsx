import { post } from './api';
import { Empty, FormAction, Load, RequireUser, useData } from './common';

export function Messages() {
  const { data, isLoading, error } = useData<any[]>('/moderation/messages');
  return (
    <RequireUser>
      <section>
        <h1>Mensagens</h1>
        <Load loading={isLoading} error={error}>
          {data?.length
            ? data.map(message => (
                <article className="notice" key={message.message_id}>
                  <strong>{message.sender_name} → {message.receiver_name}</strong>
                  {message.dataset_name && <p>Contexto: {message.dataset_name}</p>}
                  <p>{message.body}</p>
                  <small>{new Date(message.created_at).toLocaleString()}</small>
                  {!message.read_at && (
                    <button onClick={() => post(`/moderation/messages/${message.message_id}/read`, {})}>
                      Marcar como lida
                    </button>
                  )}
                </article>
              ))
            : <Empty>Sem mensagens.</Empty>}
        </Load>
        <h2>Nova mensagem</h2>
        <FormAction
          onSubmit={fd => post('/moderation/messages', {
            receiver_id: Number(fd.get('receiver_id')),
            body: fd.get('body'),
          })}
        >
          <label>ID do destinatário<input name="receiver_id" type="number" required /></label>
          <label>Mensagem<textarea name="body" required /></label>
        </FormAction>
      </section>
    </RequireUser>
  );
}
