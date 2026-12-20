# Wireframes & Wireflow (`docs/wireframes/`)

* **Wireflow (Fluxo entre Páginas — tópico 3d do guião):** [wireflow.svg](./wireflow.svg) · [wireflow.md](./wireflow.md)
* **Mapa de Navegação do Website (rotas SPA, barra superior, painel lateral e ligações contextuais):** [navigation_map.svg](./navigation_map.svg) · gerado por [generate_navigation_map.py](./generate_navigation_map.py)
* **Fluxo de Navegação (versão simplificada, estilo fluxograma):** [navigation_map_simple.svg](./navigation_map_simple.svg)
* **Navegação (por perfil):** [Contribuidor — Visão geral](./06_contribuidor_dashboard_contribuidor.svg) · [Contribuidor — Os meus datasets](./22_contribuidor_os_meus_datasets.svg) · [Investigador — Biblioteca](./16_investigador_biblioteca.svg) · [Administração](./10_admin_dashboard.svg) · [Moderação](./12_moderador_moderacao_reports.svg)
* **Wireframes (`WF 01`–`WF 22`, PNG + SVG):**
  * Visitante / Genérico: `01_visitante_catalogo_pesquisa`, `02_generico_dataset_detail`, `03_visitante_login_signup`, `14_generico_rankings`, `17_generico_notificacoes`, `19_generico_perfil_publico`, `20_generico_estados_vazios`
  * Investigador: `05_investigador_profile`, `16_investigador_biblioteca`, `21_investigador_definicoes_conta`
  * Contribuidor: `06_contribuidor_dashboard_contribuidor`, `07_contribuidor_submeter_dataset`, `08_contribuidor_mensagens`, `09_contribuidor_pedidos_acesso`, `22_contribuidor_os_meus_datasets`
  * Moderador: `12_moderador_moderacao_reports`, `13_moderador_certificacoes`, `15_moderador_validacao_pagamentos`
  * Administrador: `10_admin_dashboard`, `11_admin_utilizadores_permissoes`, `18_admin_gestao_tags`, `21_investigador_definicoes_conta` (wireframe de Definições; nome histórico preservado)
  * Moderador + administrador: navegação combinada nos wireframes `10`–`13`, `15` e `18`

### Wireframes separados por perfil

Os ficheiros são organizados por página e role; páginas genéricas representam funcionalidades partilhadas. As páginas de gestão e de conta têm navegação lateral própria por perfil.

- As páginas públicas do topo (Datasets, Rankings e Sobre) não mostram o painel lateral, independentemente do utilizador autenticado.
- A pesquisa do topo fica oculta na página de Datasets quando existe sessão iniciada; a pesquisa do catálogo permanece disponível.
- O painel lateral aparece nas páginas de conta, notificações e submissão, com itens combinados conforme todos os roles do utilizador.
- Investigador: Biblioteca, Mensagens e Perfil.
- Contribuidor: Visão geral, Os meus datasets, Mensagens, Pedidos de acesso e Perfil.
- Administrador: Visão geral, Utilizadores & permissões, Tags, Auditoria e Definições.
- Moderador: Visão geral, Reports, Certificações, Pagamentos e Perfil.
- **Wireframe 21** apresenta Definições, painel lateral próprio do administrador. **Wireframe 17** representa Notificações como página genérica, sem painel lateral nem entrada Perfil no topo.
- **Wireframe 22** separa a gestão dos datasets do dashboard do contribuidor, evitando dois destinos para a mesma ação.
* **Gerador:** `generate_wireframes.py`
