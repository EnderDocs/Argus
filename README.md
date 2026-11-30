# Argus — Plataforma de Datasets de Robótica

> **Unidade Curricular:** Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27  
> **Stack Tecnológica:** Django 5 (Python 3.12) + Django Ninja + React (Vite & TypeScript) + MySQL 8

---

## 1. Visão Geral da Arquitetura

O Argus adota uma **Arquitetura Baseada em Serviços (*Service Layer Architecture*) e Domínios Modulares**, seguindo uma leitura pragmática do padrão **MVC (Model-View-Controller)** adaptado a uma Single-Page Application (SPA):

- **View (Visão):** SPA desacoplada em React + Vite + Tailwind CSS no cliente (`frontend/`).
- **Controller (Controlador):** Routers do Django Ninja (`api.py` nas apps) que tratam pedidos HTTP, validação de esquemas (Pydantic) e autenticação.
- **Model (Modelo):** Composto pela **Camada de Serviços** (`services.py`), que orquestra a lógica de negócio e transações atómicas, apoiada por módulos de **Domínio Puro** (`domain/`) para cálculos e algoritmos, e pelo **Django ORM** (`models.py`) para persistência no MySQL 8.

---

## 2. Estrutura do Projeto

```text
argus/
├── docs/                                # Documentação, modelação UML, DER e notas
│   ├── use_cases/                       # Casos de uso (.md, .puml, .drawio, .png)
│   ├── der/                             # Modelo Entidade-Relação e dicionário de dados
│   ├── diagrams/                        # Diagramas UML (Sequência RN-12, Estados)
│   ├── wireframes/                      # Wireframes e fluxos de navegação
│   └── notes/                           # Notas iniciais de brainstorming
│
├── db/                                  # Scripts SQL (MySQL 8)
│   ├── schema.sql                       # DDL das 23 tabelas em 3FN e restrições
│   ├── views.sql                        # As 3 vistas SQL (catálogo, moderação, métricas)
│   ├── transactions.sql                 # Transação atómica com FOR UPDATE e ROLLBACK (RN-12)
│   ├── queries.sql                      # As 8 pesquisas de negócio em SQL (Q1 a Q8)
│   └── seed.sql                         # Carga inicial de demonstração (12 datasets, 8 users)
│
├── storage/                             # Armazenamento físico de ficheiros (ignorado pelo Git)
│   ├── datasets/                        # Ficheiros CSV de sensores versionados
│   ├── proofs/                          # Comprovativos de pagamento de acesso privado
│   └── evidence/                        # Evidências para pedidos de certificação
│
├── podman/                              # Dockerfiles e compose alternativo para Podman
│
├── frontend/                            # Aplicação cliente (React + Vite + TypeScript + Tailwind)
│   ├── figma_template/                  # Referência visual (26 SVGs do Figma por papel/área)
│   │   ├── public_visitante/
│   │   ├── auth/
│   │   ├── investigador/
│   │   ├── contribuidor/
│   │   ├── moderador/
│   │   ├── administrador/
│   │   └── componentes_modais/
│   └── src/                             # Código fonte da SPA React
│
└── backend/                             # Servidor aplicacional (Django 5 + Django Ninja)
    ├── manage.py
    ├── config/                          # Configuração global do projeto Django
    │   └── settings/                    # Configurações de ambiente (base, development)
    └── apps/                            # Módulos verticais de negócio
        ├── users/                       # Utilizadores, autenticação e papéis
        ├── catalog/                     # Catálogos de referência (sensores, unidades, etc.)
        ├── datasets/                    # Datasets, versões imutáveis, nota Q e download
        ├── access/                      # Pedidos de acesso e transação atómica (RN-12)
        ├── moderation/                  # Certificações, reports, reviews, mensagens e flags
        ├── audit/                       # Registo de auditoria imutável (AuditLog / RN-18)
        └── analytics/                   # Consultas e métricas do painel administrativo
```

---

## 3. Arranque Rápido (Docker / Podman)

1. Copia `.env.example` para `.env` na raiz do projeto (se ainda não existir).
2. Sobe todos os serviços (MySQL 8 + Backend + Frontend):
   ```powershell
   docker compose up -d --build
   ```
   *(O MySQL executa automaticamente `db/schema.sql`, `db/views.sql` e `db/seed.sql` na criação do volume.)*
3. Para fazer **reset completo** da base de dados e imagens após alterações no SQL:
   ```powershell
   docker compose down -v --rmi local; docker compose up -d --build
   ```

### Pontos de Acesso Locais
- **Frontend (React/Vite):** `http://localhost:5173`
- **Backend Health Check:** `http://localhost:8000/api/v1/health`
- **Backend Docs (Swagger):** `http://localhost:8000/api/v1/docs`
- **MySQL 8:** `127.0.0.1:3306` | Base de dados: `argus_db` | User: `argus_user`

---

## 4. Explicação Detalhada das Pastas

### `docs/`
Guarda os artefactos exigidos nas componentes de modelação e relatório:
- **`use_cases/`**: Especificação completa dos atores, casos de uso (`V1`–`V5`, `I1`–`I5`, `C1`–`C5`, `M1`–`M8`, `A1`–`A4`), comportamentos internos (`SYS-1`–`SYS-4`), fórmulas ($IC$ e $Q$) e regras de negócio (`RN-01`–`RN-20`), alinhados entre Markdown, PlantUML e Draw.io.
- **`der/`**: Modelo Entidade-Relação e dicionário de dados.
- **`diagrams/`**: Diagrama de Estados e Diagrama de Sequência da transação atómica (`RN-12`).
- **`wireframes/`**: Wireframes e fluxos de navegação.
- **`notes/`**: Notas manuscritas de brainstorming inicial.

### `db/`
Reúne os ficheiros SQL do projeto:
- **`schema.sql`**: 23 tabelas em 3ª Forma Normal com integridade referencial (`ON DELETE RESTRICT` nas entidades históricas), colunas geradas (`active_key`, `active_access_key`, `active_version_id`) para unicidade condicional e `dataset_inquiries` para pedidos/mensagens.
- **`views.sql`**: As 3 vistas SQL (`vw_dataset_catalog`, `vw_moderation_queue` e `vw_monthly_downloads`).
- **`transactions.sql`**: Demonstração da transação atómica com `SELECT ... FOR UPDATE`, guarda `ROW_COUNT()` e `ROLLBACK` (RN-12).
- **`queries.sql`**: As 8 pesquisas de negócio (`Q1` a `Q8`).
- **`seed.sql`**: Carga inicial de demonstração (12 datasets, 8 utilizadores com password `argus2026!`, sensores, certificações, pedidos, reviews, denúncias, mensagens e auditoria).

### `storage/`
Pasta onde são gravados os ficheiros reais carregados na plataforma (fora do Git):
- Os datasets não são servidos diretamente como ficheiros estáticos da web; o acesso é protegido e auditado através de endpoints do Django Ninja.

### `backend/`
- **`config/`**: Configurações do Django (`settings/`), URLs centrais e instância `NinjaAPI(version="1.0.0", title="Argus API")`.
- **`apps/`**: Módulos organizados verticalmente por domínio funcional (`users`, `catalog`, `datasets`, `access`, `moderation`, `audit`, `analytics`).

### `frontend/`
- **`figma_template/`**: 26 ecrãs de referência exportados do Figma em SVG, organizados por papel/área (`public_visitante`, `auth`, `investigador`, `contribuidor`, `moderador`, `administrador`, `componentes_modais`).
- **`src/`**: Aplicação SPA em React 18 + TypeScript + Tailwind CSS (com `react-router-dom`, `@tanstack/react-query`, `recharts` e `react-i18next` preparados).
