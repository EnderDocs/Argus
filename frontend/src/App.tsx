import { useEffect, useState, type FormEvent } from 'react';
import { BrowserRouter, Link, NavLink, Route, Routes, useLocation, useNavigate } from 'react-router-dom';
import { QueryClient, QueryClientProvider, useQuery } from '@tanstack/react-query';
import i18next from 'i18next';
import {
  Bell, Box, Check, Download, FileText, Flag, Grid2x2, KeyRound, Mail,
  Plus, Search, Settings, Tag, Users, User as UserIcon, LogOut, Sun, Moon,
} from 'lucide-react';
import { ApiError, api, type User } from './api';
import { applyDomLanguage, getSavedLanguage, type Language } from './i18n';
import { Avatar, UserContext } from './common';
import { Catalog, Contributor, Detail, Library, Rankings } from './Catalog';
import {
  AccountPage, AdminPage, AdminUsersPage, AuditLogPage, ContributorAccessPage, ContributorDashboard, ContributorDatasetsPage,
  ModerationPage, CertificationsPage, PaymentsPage, TagsPage, ContributorDraftsPage,
} from './Management';
import { UploadWizard } from './Upload';
import { Messages } from './Messages';
import { Notifications } from './Notifications';
import { AuthPage } from './Auth';

const savedLanguage: Language = getSavedLanguage();
const SEARCH_SUGGESTIONS = ['lidar', 'imu', 'ros2', 'manipulação'];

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
  const roles = user.roles;
  const isContributor = roles.includes('contribuidor');
  const isModerator = roles.includes('moderador');
  const isAdmin = roles.includes('admin');
  const isInvestigator = roles.includes('investigador');
  const accountItems: SidebarItem[] = [];

  if (isAdmin || isModerator || isContributor) {
    accountItems.push({
      label: 'Visão geral',
      to: isAdmin || isModerator ? '/admin' : '/contributor',
      icon: <Grid2x2 size={16} />,
      end: true,
    });
  }
  if (isContributor) {
    if (isAdmin || isModerator) {
      accountItems.push({ label: 'Visão geral do contribuidor', to: '/contributor', icon: <Grid2x2 size={16} />, end: true });
    }
    accountItems.push(
      { label: 'Os meus datasets', to: '/contributor/datasets', icon: <Box size={16} />, end: true },
      { label: 'Os meus rascunhos', to: '/contributor/drafts', icon: <FileText size={16} />, end: true },
    );
  }
  if (isInvestigator) {
    accountItems.push({ label: 'Biblioteca', to: '/library', icon: <Download size={16} />, end: true });
  }
  if (isAdmin) {
    accountItems.push(
      { label: 'Utilizadores & permissões', to: '/admin/users', icon: <Users size={16} />, end: true },
      { label: 'Tags', to: '/admin/tags', icon: <Tag size={16} /> },
      { label: 'Auditoria', to: '/admin/audit', icon: <FileText size={16} /> },
    );
  }
  if (isModerator) {
    accountItems.push(
      { label: 'Reports', to: '/moderation', icon: <Flag size={16} />, end: true },
      { label: 'Certificações', to: '/moderation/certifications', icon: <Check size={16} /> },
      { label: 'Pagamentos', to: '/moderation/payments', icon: <KeyRound size={16} /> },
    );
  }
  if (isContributor || isInvestigator) {
    accountItems.push({ label: 'Mensagens', to: '/messages', icon: <Mail size={16} />, badge: unreadMessages || undefined });
  }
  if (isContributor) {
    accountItems.push({ label: 'Pedidos de acesso', to: '/contributor/access-requests', icon: <KeyRound size={16} />, badge: pendingAccess || undefined });
  }
  if (isAdmin || isModerator || isContributor || isInvestigator) {
    accountItems.push({
      label: isAdmin && !isModerator && !isContributor && !isInvestigator ? 'Definições' : 'Perfil',
      to: '/settings',
      icon: isAdmin && !isModerator && !isContributor && !isInvestigator ? <Settings size={16} /> : <UserIcon size={16} />,
    });
  }

  return accountItems.length ? [{ label: 'CONTA', items: accountItems }] : [];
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

function Topbar({ user, notificationCount, language, onLanguageChange }: { user: User | null; notificationCount: number; language: Language; onLanguageChange: (v: Language) => void }) {
  const navigate = useNavigate();
  const location = useLocation();
  const [query, setQuery] = useState('');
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
  }, [location.pathname]);

  function changeLanguage(value: Language) {
    onLanguageChange(value);
  }

  function submitSearch(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    navigate(`/?q=${encodeURIComponent(query.trim())}`);
  }

  function selectSuggestion(value: string) {
    setQuery(value);
    navigate(`/?q=${encodeURIComponent(value)}`);
  }

  const isContributor = user?.roles.includes('contribuidor');

  return (
    <>
    <header className="topbar">
      <Link className="brand" to={!user ? '/' : user.roles.includes('admin') || user.roles.includes('moderador') ? '/admin' : user.roles.includes('contribuidor') ? '/contributor' : '/library'}>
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
        <NavLink to="/" end className={location.pathname === '/' || location.pathname.startsWith('/datasets/') ? 'active' : ''}>Datasets</NavLink>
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
            <Link to="/settings" className="avatar-link" title={user.nome}><Avatar name={user.nome} size={30} /></Link>
          </>
        ) : (
          <>
            <Link className="btn ghost sm" to="/login/">Entrar</Link>
            <Link className="btn primary sm" to="/login/?mode=signup">Criar conta</Link>
          </>
        )}
        <select className="lang-select" aria-label="Idioma" value={language} onChange={e => changeLanguage(e.target.value as 'pt' | 'en')}>
          <option value="pt">PT</option><option value="en">EN</option>
        </select>
        <button className="icon-btn" onClick={() => setTheme(theme === 'dark' ? 'light' : 'dark')} aria-label="Alternar tema">
          {theme === 'dark' ? <Sun size={16} /> : <Moon size={16} />}
        </button>
        {user && (
          <a className="icon-btn" href="/accounts/logout/?next=%2Flogin%2F" aria-label="Sair" title="Sair"><LogOut size={16} /></a>
        )}
      </div>
    </header>
    {location.pathname === '/' && (
      <div className="topbar-suggestions" aria-label="Sugestões de pesquisa">
        <span className="muted">Sugestões:</span>
        {SEARCH_SUGGESTIONS.map(suggestion => (
          <button key={suggestion} className="pill pill-orange pill-btn" onClick={() => selectSuggestion(suggestion)}>
            {suggestion}
          </button>
        ))}
      </div>
    )}
    </>
  );
}

function Shell() {
  const location = useLocation();
  const isAuthPage = location.pathname.replace(/\/+$/, '') === '/login';
  const isPublicTopPage = ['/', '/rankings', '/about'].includes(location.pathname)
    || location.pathname.startsWith('/datasets/');
  const [language, setLanguage] = useState<Language>(savedLanguage);

  function handleLanguageChange(next: Language) {
    setLanguage(next);
    localStorage.setItem('argus_language', next);
    void i18next.changeLanguage(next);
    applyDomLanguage(next);
  }

  useEffect(() => {
    applyDomLanguage(language);
    if (language !== 'en') return;
    let frame = 0;
    const observer = new MutationObserver(() => {
      if (frame) return;
      frame = window.requestAnimationFrame(() => {
        frame = 0;
        applyDomLanguage('en');
      });
    });
    observer.observe(document.body, { childList: true, subtree: true });
    return () => {
      observer.disconnect();
      if (frame) window.cancelAnimationFrame(frame);
    };
  }, [language, location.pathname]);
  const { data: user } = useQuery<User | null>({
    queryKey: ['me'],
    queryFn: async () => {
      try { return await api<User>('/users/me'); }
      catch (error) { if (error instanceof ApiError && error.status === 401) return null; throw error; }
    },
  });
  const [notificationSince] = useState(() => new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString());
  const { data: notificationItems } = useQuery<{ id: number }[]>({
    queryKey: ['notification-count', notificationSince],
    queryFn: () => api<{ id: number }[]>(`/notifications?since=${encodeURIComponent(notificationSince)}`),
    enabled: !!user,
    refetchInterval: 60_000,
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
  const { data: contributorRequests } = useQuery<{ status: string }[]>({
    queryKey: ['contributor-access-count'],
    queryFn: () => api<{ status: string }[]>('/access/contributor'),
    enabled: !!user && user.roles.includes('contribuidor'),
    retry: false,
  });

  const unreadMessages = (messages ?? []).filter(m => m.receiver_id === user?.user_id && !m.read_at).length;
  const pendingCount = user?.roles.includes('contribuidor')
    ? (contributorRequests ?? []).filter(r => r.status === 'pendente').length
    : (pendingAccess?.length ?? 0);
  const sections = useSidebar(user ?? null, pendingCount, unreadMessages);
  const hasSidebar = !!user && sections.length > 0 && !isPublicTopPage;

  return (
    <UserContext.Provider value={user ?? null}>
      {!isAuthPage && <Topbar user={user ?? null} notificationCount={notificationItems?.length ?? 0} language={language} onLanguageChange={handleLanguageChange} />}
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
            <Route path="/upload/draft/:draftId" element={<UploadWizard />} />
            <Route path="/upload/:id" element={<UploadWizard />} />
            <Route path="/settings" element={<AccountPage />} />
            <Route path="/moderation" element={<ModerationPage />} />
            <Route path="/moderation/certifications" element={<CertificationsPage />} />
            <Route path="/moderation/payments" element={<PaymentsPage />} />
            <Route path="/admin" element={<AdminPage />} />
            <Route path="/admin/users" element={<AdminUsersPage />} />
            <Route path="/admin/tags" element={<TagsPage />} />
            <Route path="/admin/audit" element={<AuditLogPage />} />
            <Route path="/contributor" element={<ContributorDashboard />} />
            <Route path="/contributor/datasets" element={<ContributorDatasetsPage />} />
            <Route path="/contributor/drafts" element={<ContributorDraftsPage />} />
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
