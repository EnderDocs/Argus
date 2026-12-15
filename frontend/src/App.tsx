import { useEffect, useState, type FormEvent } from 'react';
import { BrowserRouter, Link, NavLink, Route, Routes, useLocation, useNavigate } from 'react-router-dom';
import { QueryClient, QueryClientProvider, useQuery } from '@tanstack/react-query';
import i18next from 'i18next';
import { initReactI18next } from 'react-i18next';
import {
  Bell, BarChart3, Box, Check, Download, Flag, Grid2x2, KeyRound, Mail,
  Plus, Search, Settings, Tag, Users, User as UserIcon, LogOut, Sun, Moon,
} from 'lucide-react';
import { ApiError, api, type User } from './api';
import { Avatar, UserContext } from './common';
import { Catalog, Contributor, Detail, Library, Rankings } from './Catalog';
import {
  AccountPage, AdminPage, AdminUsersPage, ContributorAccessPage, ContributorDashboard,
  ModerationPage, CertificationsPage, PaymentsPage, TagsPage,
} from './Management';
import { UploadWizard } from './Upload';
import { Messages } from './Messages';
import { Notifications } from './Notifications';
import { AuthPage } from './Auth';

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

function NotFound() {
  return (
    <section className="not-found">
      <span className="not-found-code">404</span>
      <h1>Página não encontrada</h1>
      <p>O dataset ou a página que procuras pode ter sido removido, despublicado ou nunca existiu.</p>
      <div className="row center">
        <Link className="btn primary" to="/">Ir para o catálogo</Link>
        <Link className="btn ghost" to="/rankings">Pesquisar</Link>
      </div>
      <small className="mono muted">Código de erro: ARG-404 · ref. 8f2c1a</small>
    </section>
  );
}

function About() {
  return (
    <section className="page-inner">
      <div className="page-title">
        <h1>Sobre o Argus</h1>
        <p>Plataforma de partilha, certificação e descoberta de datasets de sensores de robótica.</p>
      </div>
      <div className="grid-2">
        <div className="panel pad">
          <h2>Dados reais, verificados</h2>
          <p className="muted">A certificação valida que os dados foram recolhidos por robôs reais e não são simulados. É independente das avaliações da comunidade.</p>
        </div>
        <div className="panel pad">
          <h2>Avaliação da comunidade</h2>
          <p className="muted">As reviews são qualitativas (MAU, NEUTRA, BOM) e convertem-se numa escala de -1 a +1. A média visível aparece na ficha de cada dataset.</p>
        </div>
      </div>
    </section>
  );
}

type SidebarItem = { label: string; to: string; icon: React.ReactNode; badge?: number; end?: boolean };
type SidebarSection = { label: string; items: SidebarItem[] };

function useSidebar(user: User | null, pendingAccess: number, unreadMessages: number): SidebarSection[] {
  if (!user) return [];
  const isContributor = user.roles.includes('contribuidor');
  const isModerator = user.roles.includes('moderador');
  const isAdmin = user.roles.includes('admin');
  const isInvestigator = user.roles.includes('investigador');

  if (isAdmin || isModerator) {
    const sections: SidebarSection[] = [
      {
        label: 'PAINEL',
        items: [
          { label: 'Visão geral', to: '/admin', icon: <Grid2x2 size={16} />, end: true },
          ...(isAdmin ? [
            { label: 'Utilizadores & permissões', to: '/admin/users', icon: <Users size={16} />, end: true },
          ] : []),
        ],
      },
      ...(isModerator && !isAdmin ? [{
        label: 'MODERAÇÃO',
        items: [
          { label: 'Reports', to: '/moderation', icon: <Flag size={16} />, end: true },
          { label: 'Certificações', to: '/moderation/certifications', icon: <Check size={16} /> },
          { label: 'Pagamentos', to: '/moderation/payments', icon: <KeyRound size={16} /> },
        ],
      }] : []),
      {
        label: 'SISTEMA',
        items: [
          ...(isAdmin ? [{ label: 'Tags', to: '/admin/tags', icon: <Tag size={16} /> }] : []),
          { label: 'Definições', to: '/settings', icon: <Settings size={16} /> },
        ],
      },
    ];
    return sections;
  }

  const accountItems: SidebarItem[] = [
    { label: 'Visão geral', to: isContributor ? '/contributor' : '/library', icon: <Grid2x2 size={16} />, end: true },
  ];
  if (isContributor) {
    accountItems.push({ label: 'Os meus datasets', to: '/contributor', icon: <Box size={16} /> });
  }
  if (isInvestigator) {
    accountItems.push({ label: 'Biblioteca', to: '/library', icon: <Download size={16} /> });
  }
  accountItems.push(
    { label: 'Mensagens', to: '/messages', icon: <Mail size={16} />, badge: unreadMessages || undefined },
    { label: 'Pedidos de acesso', to: isContributor ? '/contributor/access-requests' : '/library', icon: <KeyRound size={16} />, badge: pendingAccess || undefined },
    { label: 'Perfil', to: '/settings', icon: <UserIcon size={16} /> },
  );
  return [
    { label: 'CONTA', items: accountItems },
    {
      label: 'EXPLORAR',
      items: [
        { label: 'Catálogo', to: '/', icon: <Search size={16} />, end: true },
        { label: 'Rankings', to: '/rankings', icon: <BarChart3 size={16} /> },
      ],
    },
  ];
}

function Sidebar({ sections }: { sections: SidebarSection[] }) {
  return (
    <aside className="sidebar">
      {sections.map(section => (
        <div className="sidebar-section" key={section.label}>
          <span className="sidebar-label">{section.label}</span>
          {section.items.map(item => (
            <NavLink
              key={`${section.label}-${item.label}`}
              to={item.to}
              end={item.end ?? true}
              className={({ isActive }) => `sidebar-item ${isActive ? 'active' : ''}`}
            >
              {item.icon}
              <span>{item.label}</span>
              {item.badge ? <span className="sidebar-badge">{item.badge}</span> : null}
            </NavLink>
          ))}
        </div>
      ))}
    </aside>
  );
}

function Topbar({ user, notificationCount }: { user: User | null; notificationCount: number }) {
  const navigate = useNavigate();
  const [query, setQuery] = useState('');
  const [language, setLanguage] = useState(savedLanguage);
  const [theme, setTheme] = useState(localStorage.getItem('argus_theme') === 'light' ? 'light' : 'dark');

  useEffect(() => {
    document.documentElement.dataset.theme = theme;
    localStorage.setItem('argus_theme', theme);
  }, [theme]);

  useEffect(() => {
    function onKey(event: KeyboardEvent) {
      if ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === 'k') {
        event.preventDefault();
        document.getElementById('global-search')?.focus();
      }
    }
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, []);

  function changeLanguage(value: 'pt' | 'en') {
    setLanguage(value);
    localStorage.setItem('argus_language', value);
    void i18next.changeLanguage(value);
  }

  function submitSearch(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    navigate(`/?q=${encodeURIComponent(query.trim())}`);
  }

  const isContributor = user?.roles.includes('contribuidor');

  return (
    <header className="topbar">
      <Link className="brand" to="/">
        <span className="brand-mark"><span /></span>
        <span className="brand-name">Argus</span>
        <span className="brand-pill">ModSI</span>
      </Link>
      <form className="global-search" onSubmit={submitSearch}>
        <Search size={15} />
        <input
          id="global-search"
          value={query}
          onChange={e => setQuery(e.target.value)}
          placeholder="Pesquisar datasets, tags, utilizadores…"
          aria-label="Pesquisa global"
        />
        <kbd>Ctrl K</kbd>
      </form>
      <nav className="topnav">
        <NavLink to="/" end className={({ isActive }) => (isActive || location.pathname.startsWith('/datasets') ? 'active' : '')}>Datasets</NavLink>
        <NavLink to="/rankings" className={({ isActive }) => (isActive ? 'active' : '')}>Rankings</NavLink>
        <NavLink to="/about" className={({ isActive }) => (isActive ? 'active' : '')}>Sobre</NavLink>
      </nav>
      <div className="topbar-actions">
        {user ? (
          <>
            {isContributor && <Link className="btn primary sm" to="/upload"><Plus size={14} /> Submeter</Link>}
            <Link className="icon-btn" to="/notifications" aria-label="Notificações">
              <Bell size={17} />
              {notificationCount > 0 && <span className="dot" />}
            </Link>
            <Link className="icon-btn" to="/rankings" aria-label="Rankings"><BarChart3 size={17} /></Link>
            <Link to="/settings" className="avatar-link" title={user.nome}><Avatar name={user.nome} size={30} /></Link>
            <select className="lang-select" aria-label="Idioma" value={language} onChange={e => changeLanguage(e.target.value as 'pt' | 'en')}>
              <option value="pt">PT</option><option value="en">EN</option>
            </select>
            <button className="icon-btn" onClick={() => setTheme(theme === 'dark' ? 'light' : 'dark')} aria-label="Alternar tema">
              {theme === 'dark' ? <Sun size={16} /> : <Moon size={16} />}
            </button>
            <a className="icon-btn" href="/accounts/logout/?next=%2Flogin%2F" aria-label="Sair" title="Sair"><LogOut size={16} /></a>
          </>
        ) : (
          <>
            <Link className="btn ghost sm" to="/login/">Entrar</Link>
            <Link className="btn primary sm" to="/login/">Criar conta</Link>
          </>
        )}
      </div>
    </header>
  );
}

function Shell() {
  const location = useLocation();
  const isAuthPage = location.pathname.replace(/\/+$/, '') === '/login';
  const { data: user } = useQuery<User | null>({
    queryKey: ['me'],
    queryFn: async () => {
      try { return await api<User>('/users/me'); }
      catch (error) { if (error instanceof ApiError && error.status === 401) return null; throw error; }
    },
  });
  const notificationSince = new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString();
  const { data: notificationItems } = useQuery<{ id: number }[]>({
    queryKey: ['notification-count', notificationSince],
    queryFn: () => api<{ id: number }[]>(`/notifications?since=${encodeURIComponent(notificationSince)}`),
    enabled: !!user,
    retry: false,
  });
  const { data: messages } = useQuery<{ receiver_id: number; read_at: string | null }[]>({
    queryKey: ['messages-unread'],
    queryFn: () => api<{ receiver_id: number; read_at: string | null }[]>('/moderation/messages'),
    enabled: !!user,
    retry: false,
  });
  const { data: pendingAccess } = useQuery<unknown[]>({
    queryKey: ['pending-access-count'],
    queryFn: () => api<unknown[]>('/access/pending'),
    enabled: !!user && (user.roles.includes('contribuidor') || user.roles.includes('moderador')),
    retry: false,
  });
  const { data: contributorRequests } = useQuery<unknown[]>({
    queryKey: ['contributor-access-count'],
    queryFn: () => api<unknown[]>('/access/contributor'),
    enabled: !!user && user.roles.includes('contribuidor'),
    retry: false,
  });

  const unreadMessages = (messages ?? []).filter(m => m.receiver_id === user?.user_id && !m.read_at).length;
  const pendingCount = user?.roles.includes('contribuidor') ? (contributorRequests?.length ?? 0) : (pendingAccess?.length ?? 0);
  const sections = useSidebar(user ?? null, pendingCount, unreadMessages);
  const hasSidebar = !!user && sections.length > 0;

  return (
    <UserContext.Provider value={user ?? null}>
      {!isAuthPage && <Topbar user={user ?? null} notificationCount={notificationItems?.length ?? 0} />}
      <div className={`app-shell ${hasSidebar && !isAuthPage ? 'with-sidebar' : ''} ${isAuthPage ? 'auth-shell' : ''}`}>
        {hasSidebar && !isAuthPage && <Sidebar sections={sections} />}
        <main className={isAuthPage ? 'auth-route' : 'page'}>
          <Routes>
            <Route path="/login" element={<AuthPage />} />
            <Route path="/" element={<Catalog />} />
            <Route path="/datasets/:id" element={<Detail />} />
            <Route path="/rankings" element={<Rankings />} />
            <Route path="/contributors/:id" element={<Contributor />} />
            <Route path="/library" element={<Library />} />
            <Route path="/messages" element={<Messages />} />
            <Route path="/notifications" element={<Notifications />} />
            <Route path="/upload" element={<UploadWizard />} />
            <Route path="/upload/:id" element={<UploadWizard />} />
            <Route path="/settings" element={<AccountPage />} />
            <Route path="/moderation" element={<ModerationPage />} />
            <Route path="/moderation/certifications" element={<CertificationsPage />} />
            <Route path="/moderation/payments" element={<PaymentsPage />} />
            <Route path="/admin" element={<AdminPage />} />
            <Route path="/admin/users" element={<AdminUsersPage />} />
            <Route path="/admin/tags" element={<TagsPage />} />
            <Route path="/contributor" element={<ContributorDashboard />} />
            <Route path="/contributor/access-requests" element={<ContributorAccessPage />} />
            <Route path="/about" element={<About />} />
            <Route path="*" element={<NotFound />} />
          </Routes>
        </main>
      </div>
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
