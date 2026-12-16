import i18next from 'i18next';
import { initReactI18next } from 'react-i18next';

export type Language = 'pt' | 'en';

export const PT_TO_EN: Record<string, string> = {
  // Navigation & Topbar
  'Datasets': 'Datasets',
  'Rankings': 'Rankings',
  'Sobre': 'About',
  'Submeter': 'Submit',
  'Submeter dataset': 'Submit dataset',
  'Entrar': 'Sign in',
  'Criar conta': 'Create account',
  'Sair': 'Sign out',
  'Pesquisar datasets, tags, utilizadores…': 'Search datasets, tags, users…',
  'PAINEL': 'DASHBOARD',
  'MODERAÇÃO': 'MODERATION',
  'SISTEMA': 'SYSTEM',
  'CONTA': 'ACCOUNT',
  'EXPLORAR': 'EXPLORE',
  'Visão geral': 'Overview',
  'Utilizadores & permissões': 'Users & permissions',
  'Reports': 'Reports',
  'Certificações': 'Certifications',
  'Pagamentos': 'Payments',
  'Tags': 'Tags',
  'Auditoria': 'Audit Log',
  'Definições': 'Settings',
  'Os meus datasets': 'My datasets',
  'Biblioteca': 'Library',
  'Mensagens': 'Messages',
  'Pedidos de acesso': 'Access requests',
  'Perfil': 'Profile',
  'Catálogo': 'Catalog',
  'Notificações': 'Notifications',

  // Auth page
  'Leva menos de um minuto.': 'Takes less than a minute.',
  'Continuar com GitHub': 'Continue with GitHub',
  'Continuar com Google': 'Continue with Google',
  'ou com e-mail': 'or with email',
  'NOME COMPLETO': 'FULL NAME',
  'E-MAIL': 'EMAIL',
  'AFILIAÇÃO / EQUIPA': 'AFFILIATION / TEAM',
  'PASSWORD': 'PASSWORD',
  'CONFIRMAR PASSWORD': 'CONFIRM PASSWORD',
  'Aceito os Termos e a Política de Privacidade': 'I accept the Terms and Privacy Policy',
  'Quero receber novidades (opcional)': 'I want to receive updates (optional)',
  'A criar conta…': 'Creating account…',
  'Já tens conta? ': 'Already have an account? ',
  'Bem-vindo de volta. Introduz os teus dados.': 'Welcome back. Enter your details.',
  'Manter sessão iniciada': 'Keep me signed in',
  'Esqueceste-te da password?': 'Forgot your password?',
  'A entrar…': 'Signing in…',
  'RECUPERAR PASSWORD (E-MAIL)': 'RESET PASSWORD (EMAIL)',
  'Enviar link de recuperação': 'Send recovery link',
  'A enviar…': 'Sending…',
  'O TEU PAPEL INICIAL': 'YOUR INITIAL ROLE',
  'Investigador': 'Researcher',
  'Podes pesquisar, descarregar e avaliar datasets.': 'You can search, download and review datasets.',
  'Pede ao administrador para te tornar Contribuidor.': 'Ask an administrator to grant you the Contributor role.',
  'Ao entrar aceitas os Termos e a Política de Privacidade.': 'By signing in you accept the Terms and Privacy Policy.',
  'A tua conta encontra-se suspensa ou desativada. Contacta um administrador.': 'Your account is suspended or deactivated. Contact an administrator.',

  // Catalog & Filters
  'Explorar datasets de robótica': 'Explore robotics datasets',
  'Séries temporais de sensores, validadas e certificadas pela comunidade.': 'Sensor time-series, validated and certified by the community.',
  'Sugestões:': 'Suggestions:',
  'Filtros': 'Filters',
  'Limpar': 'Clear',
  'VISIBILIDADE': 'VISIBILITY',
  'Público': 'Public',
  'Privado': 'Private',
  'Privado (com acesso)': 'Private (access required)',
  'CERTIFICAÇÃO': 'CERTIFICATION',
  'Apenas certificados': 'Certified only',
  'PREÇO': 'PRICE',
  'Grátis': 'Free',
  'Pago': 'Paid',
  'SENSOR': 'SENSOR',
  'CONEXÃO': 'CONNECTION',
  'Mais recentes': 'Most recent',
  'Mais descarregados': 'Most downloaded',
  'Melhor avaliados': 'Highest rated',
  'Nome': 'Name',
  '· download requer sessão iniciada': '· sign in required to download',
  'Ver ficha': 'View details',
  'Descarregar': 'Download',
  'Descarregar CSV': 'Download CSV',
  'Reportar problema': 'Report issue',
  'Pedir acesso': 'Request access',
  'Enviar pedido': 'Submit request',
  'Justificação': 'Justification',
  'Avaliar': 'Review',
  'Avaliar dataset': 'Review dataset',
  'Submeter avaliação': 'Submit review',
  'Avaliação': 'Rating',
  'Comentário': 'Comment',
  'Pré-visualização': 'Preview',
  'Amostra das primeiras linhas · canal / scan': 'Sample of first rows · channel / scan',
  'Este dataset é privado': 'This dataset is private',
  'Precisas de um pedido de acesso aprovado pelo contribuidor.': 'You need an approved access request to view this dataset.',
  'Sensores': 'Sensors',
  'Metadados': 'Metadata',
  'Reviews': 'Reviews',
  'Versões': 'Versions',
  'Descrição': 'Description',
  'Obter dataset': 'Get dataset',
  'Requer sessão iniciada · sem sessão vai para login': 'Requires sign in · redirects to login when signed out',
  'Métricas': 'Metrics',
  'Downloads': 'Downloads',
  'Certificação': 'Certification',
  'Aprovada': 'Approved',
  'Não certificado': 'Not certified',
  '✓ Certificado': '✓ Certified',
  'Contribuidor': 'Contributor',
  'Enviar mensagem': 'Send message',
  'Ocultar review': 'Hide review',
  'Repor review': 'Restore review',
  'ocultada': 'hidden',
  'Gratuito': 'Free',
  'Dispositivo': 'Device',
  'Conexão': 'Connection',
  'Frequência': 'Sample rate',
  'Versão': 'Version',
  'Visibilidade': 'Visibility',
  'Preço': 'Price',
  'Criado': 'Created',
  'Atualizado': 'Updated',
  'Publicar nova versão': 'Publish new version',
  'Uma nova versão é imutável e apaga reviews e certificação anteriores.': 'A new version is immutable and removes previous reviews and certification.',

  // Contributor Dashboard & Access
  'Dashboard do contribuidor': 'Contributor dashboard',
  'Resumo da atividade dos teus datasets · últimos 30 dias': 'Activity summary for your datasets · last 30 days',
  'Ver catálogo': 'Browse catalog',
  '+ Submeter': '+ Submit',
  'Datasets publicados': 'Published datasets',
  'Downloads totais': 'Total downloads',
  'acumulados': 'all time',
  'Pedidos pendentes': 'Pending requests',
  'a decidir': 'to decide',
  'Avaliação média': 'Average rating',
  'reviews visíveis': 'visible reviews',
  'Downloads nos últimos 30 dias': 'Downloads in the last 30 days',
  'Comparação com o período anterior': 'Comparison with previous period',
  'Pedidos de acesso pendentes': 'Pending access requests',
  'Decide os pedidos a datasets privados gratuitos': 'Decide requests for free private datasets',
  'Ver todos': 'View all',
  'Sem pedidos pendentes.': 'No pending requests.',
  'Ordenar': 'Sort',
  'Filtrar…': 'Filter…',
  'Aprova ou rejeita pedidos aos teus datasets privados gratuitos': 'Approve or reject requests for your free private datasets',
  'Pendentes': 'Pending',
  'Aprovados': 'Approved',
  'Aprovadas': 'Approved',
  'Rejeitados': 'Rejected',
  'Rejeitadas': 'Rejected',
  'Todos': 'All',
  'Aprovar': 'Approve',
  'Rejeitar': 'Reject',
  'Ver decisão': 'View decision',
  'Nota de decisão (obrigatória)…': 'Decision note (required)…',

  // Upload Wizard
  'Nova versão do dataset': 'New dataset version',
  'Preenche os metadados, associa sensores e carrega o ficheiro CSV': 'Fill metadata, map sensors and upload the CSV file',
  'Atenção: publicar uma nova versão apaga a certificação e as reviews anteriores deste dataset.': 'Warning: publishing a new version removes previous certification and reviews for this dataset.',
  'INFORMAÇÃO GERAL': 'GENERAL INFORMATION',
  'Nome do dataset': 'Dataset name',
  'Versão (dataset_version)': 'Version (dataset_version)',
  'Só para datasets privados': 'Private datasets only',
  'DISPOSITIVO E AQUISIÇÃO': 'DEVICE & ACQUISITION',
  'Modelo do dispositivo': 'Device model',
  'Continuar': 'Continue',
  'Voltar': 'Back',
  'Adicionar sensor': 'Add sensor',
  'Publicar dataset': 'Publish dataset',

  // Admin & Moderation
  'Painel de administração': 'Administration panel',
  'Visão geral da plataforma': 'Platform overview',
  'Estado global da plataforma Argus': 'Global status of the Argus platform',
  'Métricas da plataforma em modo de leitura': 'Platform metrics in read-only mode',
  'Utilizadores': 'Users',
  'Reports abertos': 'Open reports',
  'a rever': 'to review',
  'pendentes': 'pending',
  'Downloads mensais': 'Monthly downloads',
  'Evolução registada na plataforma': 'Recorded platform trend',
  'Distribuição por role': 'Distribution by role',
  'Um utilizador pode acumular roles (ex.: investigador + contribuidor).': 'A user can hold multiple roles (e.g. researcher + contributor).',
  'Ações administrativas': 'Administrative actions',
  'Filas de moderação': 'Moderation queues',
  'Gerir utilizadores e permissões': 'Manage users & permissions',
  'Gerir tags': 'Manage tags',
  'Consultar registo de auditoria': 'View audit log',
  'Armazenamento utilizado (storage/)': 'Storage used (storage/)',
  '+ Convidar': '+ Invite',
  'Criar utilizador': 'Create user',
  'Nome, email ou afiliação…': 'Name, email or affiliation…',
  'Flags: todas': 'Flags: all',
  'Moderação de reports': 'Report moderation',
  'Denúncias de datasets e sinalizações de utilizadores': 'Dataset reports and user flags',
  'Abertos': 'Open',
  'Em análise': 'In review',
  'Resolvidos': 'Resolved',
  'Resolver': 'Resolve',
  'Pedir correções': 'Request corrections',
  'Sinalizar utilizador': 'Flag user',
  'Valida a evidência de recolha antes de certificar um dataset': 'Validate collection evidence before certifying a dataset',
  'Certificar': 'Certify',
  'Validação de pagamentos': 'Payment validation',
  'Confirma os comprovativos dos pedidos a datasets pagos': 'Verify payment proofs for paid dataset requests',
  'Em validação': 'In validation',
  'Validar acesso': 'Validate access',
  'Validar': 'Validate',
  'Comprovativo': 'Payment proof',
  'Abrir original': 'Open original',
  'Gestão de tags': 'Tag management',
  '+ Nova tag': '+ New tag',
  'Tags ativas': 'Active tags',
  'na taxonomia': 'in taxonomy',
  'Sem uso': 'Unused',
  'candidatas a remoção': 'candidates for removal',
  'Associações': 'Associations',
  'Média por dataset': 'Average per dataset',
  'recomendado 3–8': 'recommended 3–8',
  'Nova tag': 'New tag',
  'Criar tag': 'Create tag',
  'Registo de auditoria': 'Audit log',
  'Ficheiro diário append-only (logs/YYYY_MM_DD.log)': 'Daily append-only log file (logs/YYYY_MM_DD.log)',
  'Data': 'Date',

  // Account & Settings
  'Definições de conta': 'Account settings',
  'Segurança, privacidade e preferências da conta': 'Security, privacy and account preferences',
  'Segurança': 'Security',
  'Privacidade': 'Privacy',
  'Sessões': 'Sessions',
  'Dados pessoais': 'Personal details',
  'Afiliação': 'Affiliation',
  'Guardar': 'Save',
  'Cancelar': 'Cancel',
  'Preferências': 'Preferences',
  'Idioma': 'Language',
  'Tema': 'Theme',
  'Escuro': 'Dark',
  'Claro': 'Light',
  'Escuro ou claro': 'Dark or light',
  'Notificações por e-mail': 'Email notifications',
  'Novas mensagens e decisões de acesso': 'New messages and access decisions',
  'Zona de perigo': 'Danger zone',
  'Apagar conta': 'Delete account',
  'Confirmar eliminação': 'Confirm deletion',
  'Sessões ativas': 'Active sessions',
  'Este dispositivo': 'This device',
  'Outra sessão': 'Other session',
  'Terminar': 'Terminate',
  'Terminar todas as outras sessões': 'Terminate all other sessions',

  // About & 404
  'Sobre o Argus': 'About Argus',
  'Plataforma de partilha, certificação e descoberta de datasets de sensores de robótica.': 'Platform for sharing, certifying and discovering robotics sensor datasets.',
  'Dados reais, verificados': 'Real, verified data',
  'Avaliação da comunidade': 'Community reviews',
  'Página não encontrada': 'Page not found',
  'Ir para o catálogo': 'Go to catalog',
  'Pesquisar': 'Search',

  // Table headers
  'DATASET': 'DATASET',
  'ESTADO': 'STATUS',
  'DOWNLOADS': 'DOWNLOADS',
  'AVALIAÇÃO': 'RATING',
  'ATUALIZADO': 'UPDATED',
  'AÇÕES': 'ACTIONS',
  'INVESTIGADOR': 'RESEARCHER',
  'JUSTIFICAÇÃO': 'JUSTIFICATION',
  'PEDIDO': 'REQUESTED',
  'UTILIZADOR': 'USER',
  'ROLE': 'ROLE',
  'FLAGS': 'FLAGS',
  'AFILIAÇÃO': 'AFFILIATION',
  'REGISTO': 'JOINED',
  'MODELO': 'MODEL',
  'POSIÇÃO': 'POSITION',
  'DETALHES': 'DETAILS',
  'VALOR': 'AMOUNT',
  'COMPROVATIVO': 'PROOF',
  'TAG': 'TAG',
  'DATASETS': 'DATASETS',
  'TIMESTAMP': 'TIMESTAMP',
  'ATOR': 'ACTOR',
  'AÇÃO': 'ACTION',
};

const savedLanguage: Language = localStorage.getItem('argus_language') === 'en' ? 'en' : 'pt';

void i18next.use(initReactI18next).init({
  resources: {
    pt: { translation: {} },
    en: { translation: PT_TO_EN },
  },
  lng: savedLanguage,
  fallbackLng: 'pt',
  interpolation: { escapeValue: false },
});

const originalTextMap = new WeakMap<Text, string>();
const originalAttrMap = new WeakMap<Element, Record<string, string>>();

function translateText(raw: string, lang: Language): string {
  if (lang === 'pt') return raw;
  const trimmed = raw.trim();
  if (!trimmed) return raw;
  const direct = PT_TO_EN[trimmed];
  if (direct) return raw.replace(trimmed, direct);

  // Common dynamic patterns
  const patterns: [RegExp, (...m: string[]) => string][] = [
    [/^(\d+)\s+datasets$/, (_, n) => `${n} datasets`],
    [/^(\d+)\s+pedidos por decidir$/, (_, n) => `${n} pending requests`],
    [/^(\d+)\s+registos$/, (_, n) => `${n} entries`],
    [/^(\d+)\s+dispositivos$/, (_, n) => `${n} devices`],
    [/^(\d+)\s+sinalizados$/, (_, n) => `${n} flagged`],
    [/^(\d+)\s+total$/, (_, n) => `${n} total`],
    [/^(\d+)\s+publicados$/, (_, n) => `${n} published`],
    [/^Sem registos de auditoria para (.+)\.$/, (_, d) => `No audit log entries for ${d}.`],
    [/^(\d+)\s+datasets publicados\.$/, (_, n) => `${n} published datasets.`],
  ];
  for (const [regex, fn] of patterns) {
    const match = trimmed.match(regex);
    if (match) return raw.replace(trimmed, fn(...match));
  }
  return raw;
}

function applyNode(node: Node, lang: Language) {
  if (node.nodeType === Node.TEXT_NODE) {
    const textNode = node as Text;
    const parentTag = textNode.parentElement?.tagName;
    if (parentTag === 'SCRIPT' || parentTag === 'STYLE' || parentTag === 'CODE' || parentTag === 'PRE') return;
    if (!originalTextMap.has(textNode)) {
      originalTextMap.set(textNode, textNode.nodeValue ?? '');
    }
    const base = originalTextMap.get(textNode) ?? '';
    const next = translateText(base, lang);
    if (textNode.nodeValue !== next) {
      textNode.nodeValue = next;
    }
    return;
  }
  if (node.nodeType === Node.ELEMENT_NODE) {
    const el = node as Element;
    for (const attr of ['placeholder', 'title']) {
      const val = el.getAttribute(attr);
      if (val !== null) {
        let store = originalAttrMap.get(el);
        if (!store) {
          store = {};
          originalAttrMap.set(el, store);
        }
        if (!(attr in store)) store[attr] = val;
        const next = translateText(store[attr], lang);
        if (val !== next) el.setAttribute(attr, next);
      }
    }
    el.childNodes.forEach(child => applyNode(child, lang));
  }
}

export function applyDomLanguage(lang: Language) {
  document.documentElement.lang = lang;
  if (document.body) applyNode(document.body, lang);
}

export function getSavedLanguage(): Language {
  return localStorage.getItem('argus_language') === 'en' ? 'en' : 'pt';
}
