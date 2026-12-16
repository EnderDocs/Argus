# Argus — Matriz de Rastreabilidade (Alinhamento End-to-End)

> **Referência:** `MODSI_Guia_Integrado_Projeto_e_Ferramentas.pdf` (p. 16) e `Aula 8` (p. 7).  
> Liga cada Caso de Uso (`V1–A6`) ao seu Ator, Wireframe, Tabelas/Vistas SQL, Endpoint da API e Testes Automatizados.

| UC | Ator | Funcionalidade | Wireframe | Tabelas / Vistas SQL | Endpoint API | Testes Automatizados |
|---|---|---|---|---|---|---|
| **V1** | Visitante | Pesquisar datasets | WF 01 | `vw_dataset_catalog`, `tags`, `dataset_tags`, `dataset_sensors` | `GET /api/v1/catalog/datasets` | `test_catalog.py` |
| **V2** | Visitante | Consultar ficha técnica | WF 02 | `vw_dataset_catalog`, `datasets`, `dataset_sensors`, `reviews` | `GET /api/v1/catalog/datasets/{id}` | `test_catalog.py` |
| **V3** | Visitante | Pré-visualizar dados (`preview_json`) | WF 02 | `datasets` (`preview_json`) | `GET /api/v1/datasets/{id}/preview` | `test_upload_api.py` |
| **V4** | Visitante | Consultar rankings | WF 14 | `vw_dataset_catalog` | `GET /api/v1/catalog/rankings` | `test_catalog.py` |
| **V5** | Visitante | Criar conta / entrar (Email, GitHub, Google) | WF 03 | `users`, `django_session`, `socialaccount_*` | `/accounts/login/`, `/accounts/signup/`, `/api/v1/users/auth-providers`, `/password-reset` | `test_users.py`, `test_requirements_e2e_api.py`, `Auth.test.tsx` |
| **I1** | Investigador | Download dataset (`SYS-2`) | WF 02, 16 | `datasets`, `dataset_access`, `downloads` | `GET /api/v1/access/datasets/{id}/download` & `/file` | `test_access.py` |
| **I2** | Investigador | Pedir acesso a dataset privado (+ comprovativo se pago) | WF 02, 16 | `datasets`, `dataset_access` (`TRIGGER trg_access_only_private`) | `POST /api/v1/access/datasets/{id}` | `test_access.py`, `test_database_integrity.py`, `test_services_unit.py` |
| **I3** | Investigador | Avaliar qualidade (review -1/0/+1) | WF 02 | `downloads`, `reviews` (`CHECK`, `UNIQUE`) | `POST /api/v1/moderation/datasets/{id}/reviews` | `test_moderation.py`, `test_database_integrity.py`, `Components.test.tsx` |
| **I4** | Investigador | Reportar problema | WF 02 | `reports` (`CHECK`) | `POST /api/v1/moderation/reports` | `test_moderation.py`, `test_database_integrity.py` |
| **I5** | Investigador | Enviar mensagem direta (user-to-user) | WF 08 | `messages` (`CHECK sender<>receiver`), `users` | `POST /api/v1/moderation/messages` | `test_moderation.py`, `test_database_integrity.py` |
| **C1** | Contribuidor | Submeter dataset público (4 passos, `SYS-1`) | WF 07 | `datasets`, `dataset_sensors`, `tags`, `dataset_tags` | `POST /api/v1/datasets/upload` + `POST /api/v1/datasets` | `test_csv_validation.py`, `test_upload_api.py` |
| **C2** | Contribuidor | Submeter dataset privado (`price ≥ 0 €`) | WF 07 | `datasets` (`CHECK chk_datasets_public_price`) | `POST /api/v1/datasets/upload` + `POST /api/v1/datasets` | `test_upload_api.py`, `test_database_integrity.py` |
| **C3** | Contribuidor | Solicitar certificação | WF 02, 06 | `datasets`, `certifications` (`UQ pending_dataset_id`) | `POST /api/v1/moderation/datasets/{id}/certifications` | `test_moderation.py`, `test_database_integrity.py` |
| **C4** | Contribuidor | Decidir pedido de acesso gratuito (`SYS-3`) | WF 09 | `dataset_access` (`SELECT FOR UPDATE`, `CHECK`) | `GET /api/v1/access/contributor` + `POST /api/v1/access/{id}/decision` | `test_access.py`, `test_database_integrity.py` |
| **C5** | Contribuidor | Responder a mensagem | WF 08 | `messages` (`parent_id`) | `GET/POST /api/v1/moderation/messages` | `test_moderation.py` |
| **M1** | Moderador | Validar certificação | WF 13 | `certifications`, `vw_moderation_queue` | `GET/POST /api/v1/moderation/certifications/*` | `test_moderation.py`, `test_requirements_e2e_api.py` |
| **M2** | Moderador | Validar comprovativo de pagamento (`SYS-3`) | WF 15 | `dataset_access`, `vw_moderation_queue` | `GET /api/v1/access/{id}/proof` + `POST /api/v1/access/{id}/decision` | `test_access.py`, `test_requirements_e2e_api.py` |
| **M3** | Moderador | Atuar sobre reports (+ `SYS-4` Despublicar) | WF 12 | `reports`, `datasets` (`status='escondido'`) | `POST /api/v1/moderation/reports/{id}/decision` | `test_moderation.py`, `test_requirements_e2e_api.py` |
| **M4** | Moderador | Moderar datasets e ocultar/repor reviews | WF 02, 12 | `reviews` (`hidden`), `messages` | `POST /api/v1/moderation/reviews/{id}/visibility` | `test_requirements_e2e_api.py` |
| **M5** | Moderador | Moderar transações de acesso | WF 15 | `dataset_access` | `GET /api/v1/access/pending?include_decided=true` | `test_requirements_e2e_api.py` |
| **M6** | Moderador | Moderar mensagens | WF 08, 12 | `messages`, `reports` | `GET/POST /api/v1/moderation/messages` | `test_moderation.py` |
| **M7** | Moderador | Consultar métricas (leitura) | WF 10 | `vw_admin_dashboard`, `vw_role_distribution`, `vw_monthly_downloads` | `GET /api/v1/analytics/admin` | `test_analytics.py` |
| **M8** | Moderador | Sinalizar utilizador (`sinalizado`) | WF 12 | `users` (`flags`) | `POST /api/v1/moderation/users/{id}/flag` | `test_requirements_e2e_api.py` |
| **A1** | Administrador | Gerir utilizadores (criar, suspender, reativar) | WF 11 | `users` | `GET/POST /api/v1/users`, `PATCH /api/v1/users/{id}` | `test_users.py`, `test_requirements_e2e_api.py` |
| **A2** | Administrador | Gerir permissões (roles acumuláveis) | WF 11 | `users` (`role SET`) | `PATCH /api/v1/users/{id}` | `test_users.py`, `test_requirements_e2e_api.py` |
| **A3** | Administrador | Atuar sobre utilizadores sinalizados | WF 11 | `users` (`flags SET`) | `PATCH /api/v1/users/{id}` | `test_requirements_e2e_api.py` |
| **A4** | Administrador | Consultar painel global de analytics | WF 10 | `vw_admin_dashboard`, `vw_role_distribution`, `vw_monthly_downloads` | `GET /api/v1/analytics/admin` | `test_analytics.py`, `test_requirements_e2e_api.py` |
| **A5** | Administrador | Gerir taxonomia de tags | WF 18 | `tags`, `dataset_tags` | `GET/POST/PATCH/DELETE /api/v1/catalog/tags` | `test_catalog.py`, `test_requirements_e2e_api.py` |
| **A6** | Administrador | Consultar registo de auditoria diário | Admin Audit | `logs/YYYY_MM_DD.log` (append-only) | `GET /api/v1/users/audit/log?date=YYYY_MM_DD` | `test_services_unit.py`, `test_requirements_e2e_api.py` |
