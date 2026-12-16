import '@testing-library/jest-dom/vitest';
import { describe, expect, it, vi, beforeEach } from 'vitest';
import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { AuthPage } from '../Auth';

function renderAuth(url = '/login/') {
  window.history.replaceState({}, '', url);
  const qc = new QueryClient({ defaultOptions: { queries: { retry: false } } });
  return render(
    <QueryClientProvider client={qc}>
      <AuthPage />
    </QueryClientProvider>,
  );
}

describe('AuthPage UI (V5: single centered card with Login/Signup toggle)', () => {
  beforeEach(() => {
    vi.stubGlobal('fetch', vi.fn(async (input: RequestInfo | URL) => {
      const url = String(input);
      if (url.includes('/users/csrf')) {
        return new Response(JSON.stringify({ csrf_token: 'tok-123' }), { status: 200 });
      }
      if (url.includes('/users/auth-providers')) {
        return new Response(JSON.stringify({ github: false, google: false }), { status: 200 });
      }
      return new Response(JSON.stringify({ success: true }), { status: 200 });
    }));
  });

  it('shows only Login by default and switches to Signup when clicking Criar conta', () => {
    renderAuth('/login/');
    expect(screen.getByRole('heading', { name: 'Entrar' })).toBeInTheDocument();
    expect(screen.queryByPlaceholderText('Nome completo')).not.toBeInTheDocument();
    expect(screen.getByText('Manter sessão iniciada')).toBeInTheDocument();
    expect(screen.getByText('Esqueceste-te da password?')).toBeInTheDocument();

    fireEvent.click(screen.getByRole('button', { name: 'Criar conta' }));
    expect(screen.getByRole('heading', { name: 'Criar conta' })).toBeInTheDocument();
    expect(screen.getByPlaceholderText('Nome completo')).toBeInTheDocument();
  });

  it('shows clean SPA error banner when redirected with ?error=inactive (RN-17)', () => {
    renderAuth('/login/?error=inactive');
    expect(screen.getByRole('alert')).toHaveTextContent(/suspensa ou desativada/i);
  });

  it('shows inline SPA notice when GitHub OAuth is not configured in .env', async () => {
    renderAuth('/login/');
    await waitFor(() => expect(fetch).toHaveBeenCalledTimes(2));
    await new Promise(r => setTimeout(r, 20));
    fireEvent.click(screen.getByText('GitHub'));
    expect(await screen.findByRole('status')).toHaveTextContent(/GitHub não está configurada/i);
  });
});
