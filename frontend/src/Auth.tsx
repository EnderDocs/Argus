import { useState, type FormEvent } from 'react';
import { useQuery } from '@tanstack/react-query';
import { Eye, EyeOff, Lock, Mail, User as UserIcon, Building2 } from 'lucide-react';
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
  const initialMode: AuthForm = params.get('mode') === 'signup' ? 'signup' : 'login';
  const initialError = params.get('error') === 'inactive'
    ? 'A tua conta encontra-se suspensa ou desativada. Contacta um administrador.'
    : null;

  const [mode, setMode] = useState<AuthForm>(initialMode);
  const [showPass, setShowPass] = useState(false);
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

  function switchMode(target: AuthForm) {
    setMode(target);
    setSocialNotice(null);
    setShowReset(false);
    setShowPass(false);
    const url = new URL(window.location.href);
    if (target === 'signup') url.searchParams.set('mode', 'signup');
    else url.searchParams.delete('mode');
    window.history.replaceState({}, '', url.toString());
  }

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
      <div className="auth-card">
        <div className="auth-card-brand">
          <Brand />
        </div>

        {mode === 'login' ? (
          <div key="login" className="auth-pane">
            <div className="auth-head">
              <h1>Entrar</h1>
              <p className="auth-intro">Bem-vindo de volta. Inicia sessão na tua conta.</p>
            </div>

            <form className="auth-form" action="/accounts/login/" method="post" onSubmit={event => void submit(event, 'login')}>
              <input type="hidden" name="next" value={next} />

              <div className="auth-field">
                <Mail size={16} className="auth-field-icon" />
                <input type="email" name="login" placeholder="E-mail" autoComplete="email" required />
              </div>

              <div className="auth-field">
                <Lock size={16} className="auth-field-icon" />
                <input
                  type={showPass ? 'text' : 'password'}
                  name="password"
                  placeholder="Password"
                  autoComplete="current-password"
                  required
                />
                <button
                  type="button"
                  className="auth-eye-btn"
                  onClick={() => setShowPass(v => !v)}
                  aria-label={showPass ? 'Ocultar password' : 'Mostrar password'}
                >
                  {showPass ? <EyeOff size={16} /> : <Eye size={16} />}
                </button>
              </div>

              <div className="auth-row-between">
                <label className="auth-checkbox">
                  <input type="checkbox" name="remember" defaultChecked />
                  <span>Manter sessão iniciada</span>
                </label>
                <button
                  type="button"
                  className="auth-link-btn"
                  onClick={() => { setShowReset(v => !v); setResetFeedback(null); }}
                >
                  Esqueceste-te da password?
                </button>
              </div>

              {csrfError && <p className="auth-error" role="alert">{csrfError}</p>}
              {errors.login && <p className="auth-error" role="alert">{errors.login}</p>}

              <button type="submit" className="auth-submit" disabled={!csrf.data || !!csrf.error || busy !== null}>
                {busy === 'login' ? 'A entrar…' : 'Entrar'}
              </button>
            </form>

            {showReset && (
              <form className="auth-form auth-reset-form" onSubmit={event => void submitReset(event)}>
                <div className="auth-field">
                  <Mail size={16} className="auth-field-icon" />
                  <input
                    type="email"
                    value={resetEmail}
                    onChange={e => setResetEmail(e.target.value)}
                    placeholder="E-mail para recuperar password"
                    required
                  />
                </div>
                {resetFeedback && <p className="auth-error" role="status">{resetFeedback}</p>}
                <button type="submit" className="auth-submit secondary" disabled={resetBusy}>
                  {resetBusy ? 'A enviar…' : 'Enviar link de recuperação'}
                </button>
              </form>
            )}

            <div className="auth-divider">ou continuar com</div>
            <div className="auth-social">
              <a href="/accounts/github/login/" onClick={e => handleSocialClick(e, 'github', 'GitHub')}>GitHub</a>
              <a href="/accounts/google/login/" onClick={e => handleSocialClick(e, 'google', 'Google')}>Google</a>
            </div>
            {socialNotice && <p className="auth-error" role="status" style={{ marginTop: 12 }}>{socialNotice}</p>}

            <p className="auth-foot">
              Ainda não tens conta?{' '}
              <button type="button" className="auth-link-btn accent" onClick={() => switchMode('signup')}>
                Criar conta
              </button>
            </p>
          </div>
        ) : (
          <div key="signup" className="auth-pane">
            <div className="auth-head">
              <h1>Criar conta</h1>
              <p className="auth-intro">Regista-te como Investigador em menos de um minuto.</p>
            </div>

            <form className="auth-form" action="/accounts/signup/" method="post" onSubmit={event => void submit(event, 'signup')}>
              <input type="hidden" name="next" value={next} />

              <div className="auth-field">
                <UserIcon size={16} className="auth-field-icon" />
                <input name="nome" placeholder="Nome completo" maxLength={150} autoComplete="name" required />
              </div>

              <div className="auth-field">
                <Mail size={16} className="auth-field-icon" />
                <input type="email" name="email" placeholder="E-mail" autoComplete="email" required />
              </div>

              <div className="auth-field">
                <Building2 size={16} className="auth-field-icon" />
                <input name="affiliation" placeholder="Afiliação / Equipa (opcional)" autoComplete="organization" />
              </div>

              <div className="auth-field">
                <Lock size={16} className="auth-field-icon" />
                <input
                  type={showPass ? 'text' : 'password'}
                  name="password1"
                  placeholder="Password (mín. 8 caracteres)"
                  autoComplete="new-password"
                  minLength={8}
                  required
                />
                <button
                  type="button"
                  className="auth-eye-btn"
                  onClick={() => setShowPass(v => !v)}
                  aria-label={showPass ? 'Ocultar password' : 'Mostrar password'}
                >
                  {showPass ? <EyeOff size={16} /> : <Eye size={16} />}
                </button>
              </div>

              <div className="auth-field">
                <Lock size={16} className="auth-field-icon" />
                <input
                  type={showPass ? 'text' : 'password'}
                  name="password2"
                  placeholder="Confirmar password"
                  autoComplete="new-password"
                  minLength={8}
                  required
                />
              </div>

              <div className="auth-checks">
                <label className="auth-checkbox">
                  <input type="checkbox" name="terms" required />
                  <span>Aceito os Termos e a Política de Privacidade</span>
                </label>
                <label className="auth-checkbox">
                  <input type="checkbox" name="newsletter" />
                  <span>Quero receber novidades (opcional)</span>
                </label>
              </div>

              {csrfError && <p className="auth-error" role="alert">{csrfError}</p>}
              {errors.signup && <p className="auth-error" role="alert">{errors.signup}</p>}

              <button type="submit" className="auth-submit" disabled={!csrf.data || !!csrf.error || busy !== null}>
                {busy === 'signup' ? 'A criar conta…' : 'Criar conta'}
              </button>
            </form>

            <div className="auth-divider">ou continuar com</div>
            <div className="auth-social">
              <a href="/accounts/github/login/" onClick={e => handleSocialClick(e, 'github', 'GitHub')}>GitHub</a>
              <a href="/accounts/google/login/" onClick={e => handleSocialClick(e, 'google', 'Google')}>Google</a>
            </div>
            {socialNotice && <p className="auth-error" role="status" style={{ marginTop: 12 }}>{socialNotice}</p>}

            <p className="auth-role-note">
              Papel inicial: <strong>Investigador</strong> · Pede ao administrador para te tornar Contribuidor.
            </p>

            <p className="auth-foot">
              Já tens conta?{' '}
              <button type="button" className="auth-link-btn accent" onClick={() => switchMode('login')}>
                Entrar
              </button>
            </p>
          </div>
        )}
      </div>
    </main>
  );
}
