import { useState, type FormEvent } from 'react';
import { useQuery } from '@tanstack/react-query';
import { api } from './api';

type AuthForm = 'signup' | 'login';

function Brand() {
  return (
    <a className="auth-brand" href="/">
      <span className="brand-mark"><span /></span>
      <span className="brand-name">Argus</span>
    </a>
  );
}

function readFormError(html: string): string | null {
  const document = new DOMParser().parseFromString(html, 'text/html');
  const message = document.querySelector('.errors, .errorlist, [role="alert"]')?.textContent?.trim();
  return message || null;
}

export function AuthPage() {
  const params = new URLSearchParams(window.location.search);
  const next = params.get('next') ?? '';
  const initialError = params.get('error') === 'inactive'
    ? 'A tua conta encontra-se suspensa ou desativada. Contacta um administrador.'
    : null;

  const [busy, setBusy] = useState<AuthForm | null>(null);
  const [errors, setErrors] = useState<Record<AuthForm, string | null>>({
    signup: null,
    login: initialError,
  });
  const [socialNotice, setSocialNotice] = useState<string | null>(null);
  const [showReset, setShowReset] = useState(false);
  const [resetEmail, setResetEmail] = useState('');
  const [resetFeedback, setResetFeedback] = useState<string | null>(null);
  const [resetBusy, setResetBusy] = useState(false);

  const csrf = useQuery({
    queryKey: ['auth-csrf'],
    queryFn: () => api<{ csrf_token: string }>('/users/csrf'),
  });
  const providers = useQuery({
    queryKey: ['auth-providers'],
    queryFn: () => api<{ github: boolean; google: boolean }>('/users/auth-providers'),
  });

  function handleSocialClick(event: React.MouseEvent<HTMLAnchorElement>, provider: 'github' | 'google', label: string) {
    if (providers.data && !providers.data[provider]) {
      event.preventDefault();
      setSocialNotice(`A autenticação com ${label} não está configurada neste ambiente (.env). Usa e-mail e password.`);
    }
  }

  async function submitReset(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!resetEmail.trim()) return;
    setResetBusy(true);
    setResetFeedback(null);
    try {
      await api('/users/password-reset', {
        method: 'POST',
        body: JSON.stringify({ email: resetEmail.trim() }),
      });
      setResetFeedback('Se existir uma conta com este e-mail, enviámos instruções de recuperação (em dev, verifica a consola do servidor).');
    } catch (error) {
      setResetFeedback(error instanceof Error ? error.message : 'Não foi possível enviar o pedido de recuperação.');
    } finally {
      setResetBusy(false);
    }
  }

  async function submit(event: FormEvent<HTMLFormElement>, type: AuthForm) {
    event.preventDefault();
    if (!csrf.data) return;

    const form = event.currentTarget;
    const formData = new FormData(form);
    formData.set('csrfmiddlewaretoken', csrf.data.csrf_token);
    setBusy(type);
    setErrors(current => ({ ...current, [type]: null }));
    setSocialNotice(null);

    try {
      const response = await fetch(form.action, {
        method: 'POST',
        body: formData,
        credentials: 'same-origin',
        headers: { 'X-CSRFToken': csrf.data.csrf_token },
      });
      const html = await response.text();
      const formError = readFormError(html);

      if (formError) {
        setErrors(current => ({ ...current, [type]: formError }));
        return;
      }

      if (!response.ok) {
        setErrors(current => ({ ...current, [type]: `Não foi possível submeter o formulário (erro ${response.status}).` }));
        return;
      }

      if (response.redirected) {
        const destination = new URL(response.url, window.location.origin);
        if (destination.origin !== window.location.origin) {
          setErrors(current => ({ ...current, [type]: 'O servidor devolveu um destino de autenticação inválido.' }));
          return;
        }
        window.location.assign(`${destination.pathname}${destination.search}${destination.hash}`);
        return;
      }

      setErrors(current => ({ ...current, [type]: 'Não foi possível concluir a autenticação. Verifica os dados e tenta novamente.' }));
    } catch (error) {
      setErrors(current => ({
        ...current,
        [type]: error instanceof Error ? error.message : 'Não foi possível contactar o servidor.',
      }));
    } finally {
      setBusy(null);
    }
  }

  const csrfError = csrf.error instanceof Error ? csrf.error.message : null;

  return (
    <main className="auth-page">
      <div className="auth-layout">
        <section className="auth-panel auth-signup">
          <div className="auth-content">
            <Brand />
            <h1>Criar conta</h1>
            <p className="auth-intro">Leva menos de um minuto.</p>
            <div className="auth-social">
              <a href="/accounts/github/login/" onClick={e => handleSocialClick(e, 'github', 'GitHub')}>Continuar com GitHub</a>
              <a href="/accounts/google/login/" onClick={e => handleSocialClick(e, 'google', 'Google')}>Continuar com Google</a>
            </div>
            {socialNotice && <p className="auth-error" role="status">{socialNotice}</p>}
            <div className="auth-divider">ou com e-mail</div>
            <form className="auth-form" action="/accounts/signup/" method="post" onSubmit={event => void submit(event, 'signup')}>
              <input type="hidden" name="next" value={next} />
              <label>NOME COMPLETO<input name="nome" maxLength={150} autoComplete="name" required /></label>
              <label>E-MAIL<input type="email" name="email" autoComplete="email" required /></label>
              <label>AFILIAÇÃO / EQUIPA<input name="affiliation" autoComplete="organization" /></label>
              <label>PASSWORD<input type="password" name="password1" autoComplete="new-password" minLength={8} required /></label>
              <label>CONFIRMAR PASSWORD<input type="password" name="password2" autoComplete="new-password" minLength={8} required /></label>
              <label className="auth-checkbox"><input type="checkbox" name="terms" required />Aceito os Termos e a Política de Privacidade</label>
              <label className="auth-checkbox"><input type="checkbox" name="newsletter" />Quero receber novidades (opcional)</label>
              {csrfError && <p className="auth-error" role="alert">{csrfError}</p>}
              {errors.signup && <p className="auth-error" role="alert">{errors.signup}</p>}
              <button type="submit" disabled={!csrf.data || !!csrf.error || busy !== null}>
                {busy === 'signup' ? 'A criar conta…' : 'Criar conta'}
              </button>
            </form>
            <p className="auth-foot">Já tens conta? <a href="#login">Entrar</a></p>
          </div>
        </section>

        <section className="auth-panel auth-login" id="login">
          <div className="auth-content">
            <Brand />
            <h1>Entrar</h1>
            <p className="auth-intro">Bem-vindo de volta. Introduz os teus dados.</p>
            <div className="auth-social">
              <a href="/accounts/github/login/" onClick={e => handleSocialClick(e, 'github', 'GitHub')}>Continuar com GitHub</a>
              <a href="/accounts/google/login/" onClick={e => handleSocialClick(e, 'google', 'Google')}>Continuar com Google</a>
            </div>
            <div className="auth-divider">ou com e-mail</div>
            <form className="auth-form auth-login-form" action="/accounts/login/" method="post" onSubmit={event => void submit(event, 'login')}>
              <input type="hidden" name="next" value={next} />
              <label>E-MAIL<input type="email" name="login" autoComplete="email" required /></label>
              <label>PASSWORD<input type="password" name="password" autoComplete="current-password" required /></label>
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: 12 }}>
                <label className="auth-checkbox" style={{ margin: 0 }}>
                  <input type="checkbox" name="remember" defaultChecked />Manter sessão iniciada
                </label>
                <button
                  type="button"
                  style={{ background: 'none', border: 'none', padding: 0, color: 'var(--accent)', fontSize: 12, cursor: 'pointer', width: 'auto' }}
                  onClick={() => { setShowReset(v => !v); setResetFeedback(null); }}
                >
                  Esqueceste-te da password?
                </button>
              </div>
              {csrfError && <p className="auth-error" role="alert">{csrfError}</p>}
              {errors.login && <p className="auth-error" role="alert">{errors.login}</p>}
              <button type="submit" disabled={!csrf.data || !!csrf.error || busy !== null}>
                {busy === 'login' ? 'A entrar…' : 'Entrar'}
              </button>
            </form>
            {showReset && (
              <form className="auth-form" style={{ marginTop: 14, paddingTop: 14, borderTop: '1px solid var(--border)' }} onSubmit={event => void submitReset(event)}>
                <label>
                  RECUPERAR PASSWORD (E-MAIL)
                  <input type="email" value={resetEmail} onChange={e => setResetEmail(e.target.value)} required placeholder="o.teu@email.pt" />
                </label>
                {resetFeedback && <p className="auth-error" role="status">{resetFeedback}</p>}
                <button type="submit" disabled={resetBusy}>
                  {resetBusy ? 'A enviar…' : 'Enviar link de recuperação'}
                </button>
              </form>
            )}
            <aside className="auth-role">
              <small>O TEU PAPEL INICIAL</small>
              <p><strong>Investigador</strong><br />Podes pesquisar, descarregar e avaliar datasets.<br />Pede ao administrador para te tornar Contribuidor.</p>
            </aside>
            <p className="auth-foot">Ao entrar aceitas os Termos e a Política de Privacidade.</p>
          </div>
        </section>
      </div>
    </main>
  );
}
