# Argus — Plataforma de Datasets de Robótica

> **Unidade Curricular:** Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27  
> **Stack Tecnológica:** Django 5 (Python 3.12) + Django Ninja + React (Vite & TypeScript) + mariaDB 8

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
├── docs/                                # Documentação, modelação UML e notas
│   ├── use_cases/                       # Casos de uso (.md, .puml, .drawio, .png)
│   ├── der/                             # Modelo Entidade-Relação e dicionário de dados
│   ├── diagrams/                        # Diagramas UML
│   ├── wireframes/                      # Wireframes e fluxos de navegação
│   └── notes/                           # Notas iniciais de brainstorming
│
├── db/                                  # Scripts SQL (mariaDB 10.11.11)
│   ├── schema.sql                       # DDL das 11 tabelas (executado no arranque)
│   ├── views.sql                        # Vistas de catálogo, moderação e métricas (executado no arranque)
│   ├── seed.sql                         # Dados de demonstração (executado no arranque)
│   ├── queries.sql                      # Consultas de negócio (execução manual)
│   └── transactions.sql                 # Transações atómicas de exemplo (execução manual)
│
├── data/                             # Armazenamento físico de ficheiros
│   ├── datasets/                        # Ficheiros CSV de sensores versionados (por user_id)
│   ├── payments/                          # Comprovativos de pagamento de acesso privado (por user_id)
│   └── evidence/                        # Evidências para pedidos de certificação (por user_id)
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
2. Sobe todos os serviços (mariaDB 10.11.11 + Backend + Frontend):
   ```powershell
   docker compose up -d --build
   ```
   *(O mariaDB executa automaticamente `db/schema.sql`, `db/views.sql` e `db/seed.sql` na criação do volume.)*
3. Para fazer **reset completo** da base de dados e imagens após alterações no SQL:
   ```powershell
   docker compose down -v --rmi local; docker compose up -d --build
   ```

### Pontos de Acesso Locais
- **Frontend (React/Vite):** `http://localhost:5173`
- **Backend Health Check:** `http://localhost:8000/api/v1/health`
- **Backend Docs (Swagger):** `http://localhost:8000/api/v1/docs`
- **mariaDB 10.11.11:** `127.0.0.1:3306` | Base de dados: `argus_db` | User: `argus_user`
