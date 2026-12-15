import { useEffect, useState } from 'react';
import { BrowserRouter, Link, Navigate, Route, Routes, useLocation } from 'react-router-dom';
import { QueryClient, QueryClientProvider, useQuery } from '@tanstack/react-query';
import i18next from 'i18next';
import { initReactI18next } from 'react-i18next';
import { ApiError, api, type User } from './api';
import { UserContext } from './common';
import { Catalog, Contributor, Detail, Library, Rankings } from './Catalog';
import { AccountPage, ContributorDashboard, ModerationPage, AdminPage } from './Management';
import { UploadWizard } from './Upload';
import { Messages } from './Messages';

const translations = {
  pt: { translation: { catalog: 'Catálogo', rankings: 'Rankings', library: 'Biblioteca', upload: 'Submeter dataset', messages: 'Mensagens', settings: 'Definições', enter: 'Entrar', logout: 'Sair' } },
  en: { translation: { catalog: 'Catalog', rankings: 'Rankings', library: 'Library', upload: 'Submit dataset', messages: 'Messages', settings: 'Settings', enter: 'Login', logout: 'Logout' } },
};

const savedLanguage = localStorage.getItem('argus_language') === 'en' ? 'en' : 'pt';
void i18next.use(initReactI18next).init({
  resources: translations,
  lng: savedLanguage,
  fallbackLng: 'pt',
  interpolation: { escapeValue: false },
});

const client = new QueryClient({
  defaultOptions: { queries: { retry: false, staleTime: 30_000 } },
});

function Shell() {
  const location = useLocation();
  const [language, setLanguage] = useState(savedLanguage);
  const [theme, setTheme] = useState(localStorage.getItem('argus_theme') === 'light' ? 'light' : 'dark');
  const { data: user } = useQuery<User | null>({
    queryKey: ['me'],
    queryFn: async () => {
      try { return await api<User>('/users/me'); }
      catch (error) { if (error instanceof ApiError && error.status === 401) return null; throw error; }
    },
  });

  useEffect(() => {
    document.documentElement.dataset.theme = theme;
    localStorage.setItem('argus_theme', theme);
  }, [theme]);

  function changeLanguage(value: 'pt' | 'en') {
    setLanguage(value);
    localStorage.setItem('argus_language', value);
    void i18next.changeLanguage(value);
  }

  return (
    <UserContext.Provider value={user ?? null}>
      <header className="topbar">
        <Link className="brand" to="/">ARGUS<span>MODSI</span></Link>
        <nav>
          <Link className={location.pathname === '/' ? 'active' : ''} to="/">Catálogo</Link>
          <Link to="/rankings">Rankings</Link>
          {user && <><Link to="/library">Biblioteca</Link><Link to="/messages">Mensagens</Link></>}
          {user?.roles.includes('contribuidor') && <Link to="/upload">Submeter</Link>}
          {user?.roles.includes('moderador') && <Link to="/moderation">Moderação</Link>}
          {user?.roles.includes('admin') && <Link to="/admin">Admin</Link>}
        </nav>
        <div className="topbar-actions">
          <select aria-label="Idioma" value={language} onChange={e => changeLanguage(e.target.value as 'pt' | 'en')}>
            <option value="pt">PT</option><option value="en">EN</option>
          </select>
          <button className="icon-button" onClick={() => setTheme(theme === 'dark' ? 'light' : 'dark')} aria-label="Alternar tema">
            {theme === 'dark' ? '☀' : '◐'}
          </button>
          {user
            ? <><Link to="/settings" title={user.nome}>Conta</Link><a href="/accounts/logout/">Sair</a></>
            : <a className="button" href="/accounts/login/">Entrar</a>}
        </div>
      </header>
      <main className="page">
        <Routes>
          <Route path="/" element={<Catalog />} />
          <Route path="/datasets/:id" element={<Detail />} />
          <Route path="/rankings" element={<Rankings />} />
          <Route path="/contributors/:id" element={<Contributor />} />
          <Route path="/library" element={<Library />} />
          <Route path="/messages" element={<Messages />} />
          <Route path="/upload" element={<UploadWizard />} />
          <Route path="/upload/:id" element={<UploadWizard />} />
          <Route path="/settings" element={<AccountPage />} />
          <Route path="/moderation" element={<ModerationPage />} />
          <Route path="/admin" element={<AdminPage />} />
          <Route path="/contributor" element={<ContributorDashboard />} />
          <Route path="*" element={<Navigate to="/" replace />} />
        </Routes>
      </main>
    </UserContext.Provider>
  );
}

export default function App() {
  return (
    <QueryClientProvider client={client}>
      <BrowserRouter>
        <Shell />
      </BrowserRouter>
    </QueryClientProvider>
  );
}
