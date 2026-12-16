# Argus — Arquitetura do Sistema por Camadas

> **Disciplina:** Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27  
> **Stack:** React 18 + TypeScript (Vite) · Django 5 + Django Ninja · MariaDB 11.8 · Docker Compose  
> **Diagramas:** [Arquitetura por Camadas](./Argus_Layers_Architecture.svg) · [Instalação Docker](./Argus_Deployment.svg) · [Máquinas de Estados](./Argus_State_Machines.svg)

---

## 1. Visão Geral por Camadas (Layered Architecture)

Em vez de forçar DDD pesado num projeto Django + React + MariaDB, o Argus segue uma **Arquitetura Modular em 4 Camadas** com fronteiras claras de responsabilidade:

![Arquitetura por Camadas](./Argus_Layers_Architecture.svg)

| Camada | Localização no Repositório | Responsabilidade Principal |
|---|---|---|
| **1. Apresentação (Presentation)** | `frontend/src/` (`App.tsx`, `Auth.tsx`, `Catalog.tsx`, `Management.tsx`, `Upload.tsx`, `Messages.tsx`, `Notifications.tsx`, `i18n.ts`) | SPA React/TypeScript, validação de formulários, visualização gráfica (SVG), gestão de estado/cache assíncrono (`React Query`), temas Claro/Escuro, i18n PT↔EN e responsividade mobile. |
| **2. Aplicação / Controllers (API)** | `backend/config/api.py`, `backend/apps/*/api.py`, `backend/config/auth_views.py` | Endpoints REST `/api/v1/*` (OpenAPI 3.1 / Swagger), controlo de permissões por role (`require_investigator`, `require_contributor`, `require_moderator`, `require_admin`), serialização/validação de payloads e orquestração de transações (`transaction.atomic()`). |
| **3. Domínio & Serviços (Domain)** | `backend/apps/datasets/domain/csv_validation.py`, `backend/apps/access/proofs.py`, `backend/apps/users/adapters.py`, `backend/apps/audit/services.py` | Regras de negócio puras e reutilizáveis: validação CSV + cálculo da nota **Q** em memória (`SYS-1`), validação binária de comprovativos ≤ 2 MB (`RN-11`), adaptadores de autenticação local/OAuth e serviço de auditoria append-only (`RN-18`). |
| **4. Persistência & Infraestrutura** | `backend/apps/*/models.py`, `db/*.sql`, `backend/apps/datasets/storage.py`, `docker-compose.yml` | Modelos ORM mapeados às **11 tabelas** (`managed = False`) e **5 vistas SQL** em MariaDB 11.8 (`InnoDB`, `TRIGGER`, `CHECK`, coluna gerada), gestão de ficheiros em `storage/` (staging → definitivo) e logs em `logs/YYYY_MM_DD.log`. |

---

## 2. Módulos Funcionais (`backend/apps/`)

| Módulo | Responsabilidade | Tabelas / Vistas Principais |
|---|---|---|
| `apps.users` | Contas, roles acumuláveis (`SET`), flags (`suspenso`/`banido`/`verificado`/`sinalizado`), OAuth GitHub/Google, notificações derivadas (`UNION`) | `users`, `django_session`, `socialaccount_*` |
| `apps.datasets` | Upload 2 passos (`staging` → `datasets`), validação CSV (`SYS-1`), nota `Q`, `preview_json`, sensores | `datasets`, `dataset_sensors`, `tags`, `dataset_tags` |
| `apps.catalog` | Pesquisa filtrada, detalhe público/privado, rankings, perfil público e gestão de tags | `vw_dataset_catalog`, `tags`, `dataset_tags` |
| `apps.access` | Pedidos de acesso privado (gratuito/pago), comprovativos (`RN-11`), decisão atómica (`SYS-3`), downloads (`RN-14`) | `dataset_access` (+ `trg_access_only_private`), `downloads` |
| `apps.moderation` | Certificações anti-IA, reports/despublicação (`SYS-4`), reviews (`-1/0/+1`, `RN-15`), mensagens user-to-user (`RN-23`) | `certifications`, `reports`, `reviews`, `messages`, `vw_moderation_queue` |
| `apps.analytics` | Painéis BI Admin/Moderador/Contribuidor sem dados sintéticos e cálculo real de `storage/` | `vw_admin_dashboard`, `vw_role_distribution`, `vw_monthly_downloads` |
| `apps.audit` | Registo diário append-only de ações sensíveis fora da BD (`RN-18`) | `logs/YYYY_MM_DD.log` |

---

## 3. Ciclos de Vida Críticos (Máquinas de Estados)

![Máquinas de Estados](./Argus_State_Machines.svg)

---

## 4. Infraestrutura, Docker e Autenticação OAuth 2.0 (GitHub & Google)

![Instalação Docker](./Argus_Deployment.svg)

### 4.1 Arranque Portátil (1 comando)
```bash
docker compose up -d --build
```
* Sobe `argus_mariadb` (11.8), `argus_backend` (Django 5 + Ninja) e `argus_frontend` (Vite + proxy `/api/v1` e `/accounts` com `xfwd: true`).
* Na primeira execução, `backend/entrypoint.sh` carrega `db/schema.sql`, `db/views.sql` e `db/seed.sql`, aplica migrações, configura o site e gera os 12 CSVs de demonstração via `ensure_seed_files`.

### 4.2 Autenticação OAuth 2.0 (GitHub & Google)
* **Fluxo:** `SOCIALACCOUNT_LOGIN_ON_GET = True` salta diretamente para GitHub/Google; `USE_X_FORWARDED_HOST = True` garante que o `redirect_uri` usa a origem pública (`http://localhost:5173/accounts/<provider>/login/callback/`); `SocialAccountAdapter` cria automaticamente novos utilizadores com `role = 'investigador'`.
* **Configuração no `.env`** *(nunca comitado — protegido no `.gitignore`)*:
  * **GitHub OAuth App:** Homepage `http://localhost:5173` · Callback `http://localhost:5173/accounts/github/login/callback/` → `GITHUB_CLIENT_ID` / `GITHUB_CLIENT_SECRET`.
  * **Google Cloud OAuth Client (Web):** Origin `http://localhost:5173` · Redirect `http://localhost:5173/accounts/google/login/callback/` → `GOOGLE_CLIENT_ID` / `GOOGLE_CLIENT_SECRET`.
  * **Ativar:** `docker compose up -d backend` e confirmar `GET /api/v1/users/auth-providers` → `{"github": true, "google": true}`.
  * **Em servidor remoto (`<host>`):** definir `CSRF_TRUSTED_ORIGINS=http://<host>:5173`, `CORS_ALLOWED_ORIGINS=http://<host>:5173` e acrescentar o callback `<host>` nas apps OAuth.

---

## 5. Indicadores de Apoio à Decisão (BI / KPIs — Aula 11)

| KPI | Fórmula / Fonte SQL | Unidade | Meta / Regra de Validação |
|---|---|---|---|
| **Downloads Mensais** | `COUNT(download_id)` por `year_month` (`vw_monthly_downloads`) | downloads / mês | Sem dados sintéticos: se vazio mostra `"Sem dados"` |
| **Avaliação Comunitária (`R`)** | `ROUND(AVG(rating), 2)` com `hidden = FALSE` (`vw_dataset_catalog`) | `[-1,00; +1,00]` | Meta `R ≥ +0,34` (`BOM`); `n = 0` → `"Sem avaliações"` (nunca `0,00`) |
| **Fila de Curadoria** | `open_reports + pending_certifications + pending_payments` (`vw_admin_dashboard`) | nº de itens | Manter `< 5` itens pendentes |
| **Cobertura Certificada** | `datasets certificados / datasets publicados` (`vw_dataset_catalog`) | `%` | ≥ 25% certificados (independente de `R`) |
| **Distribuição de Roles** | `SUM(FIND_IN_SET(r, role) > 0)` (`vw_role_distribution`) | atribuições | Contabiliza papéis acumuláveis, não apenas contas |
| **Qualidade Técnica (`Q`)** | `validate_csv()` em memória (desvio, lacunas, saturação, omissos) | `[0,00; 1,00]` | Recomendado `Q ≥ 0,85` no upload (não persiste na BD) |

---

## 6. Matriz de Rastreabilidade (Resumo por Ator — 29 UCs)

| Ator | Casos de Uso | Wireframes | Endpoints Principais | Testes Automatizados |
|---|---|---|---|---|
| **Visitante (5)** | `V1`–`V5` | `WF 01, 02, 03, 14, 19` | `/api/v1/catalog/*`, `/api/v1/datasets/{id}/preview`, `/accounts/*` | `test_catalog.py`, `test_users.py`, `Auth.test.tsx` |
| **Investigador (5)** | `I1`–`I5` | `WF 02, 08, 16, 17, 21` | `/api/v1/access/*`, `/api/v1/moderation/datasets/{id}/reviews`, `/reports`, `/messages` | `test_access.py`, `test_moderation.py`, `test_database_integrity.py` |
| **Contribuidor (5)** | `C1`–`C5` | `WF 06, 07, 08, 09, 22` | `/api/v1/datasets/upload`, `/api/v1/datasets`, `/access/contributor`, `/certifications` | `test_csv_validation.py`, `test_upload_api.py`, `test_services_unit.py` |
| **Moderador (8)** | `M1`–`M8` | `WF 10, 12, 13, 15` | `/api/v1/moderation/*`, `/api/v1/access/pending`, `/api/v1/analytics/admin` | `test_moderation.py`, `test_requirements_e2e_api.py`, `test_analytics.py` |
| **Administrador (6)** | `A1`–`A6` | `WF 10, 11, 18` | `/api/v1/users/*`, `/api/v1/catalog/tags`, `/api/v1/users/audit/log`, `/api/v1/analytics/admin` | `test_users.py`, `test_requirements_e2e_api.py`, `test_catalog.py` |
