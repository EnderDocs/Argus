# Argus — Plataforma de Datasets de Robótica

> **ModSI — ISEP 2026/27**
> **Stack:** Django 5 + Django Ninja + React/Vite + MariaDB 11.8

## 1. Visão geral

Plataforma para publicar, pesquisar, certificar e descarregar datasets de sensores de robótica.

- Frontend React/TypeScript em `frontend/`; API e autenticação Django em `backend/`.
- MariaDB e SQL inicial em `db/`; ficheiros em `storage/`; auditoria em `logs/YYYY_MM_DD.log`.
- Os processos locais são geridos por `./argus`; a BD e os seus dados não são apagados ao parar.

## 2. Estrutura

```text
backend/            API Django Ninja, autenticação allauth e serviços (82 testes pytest)
db/                 schema.sql, views.sql, seed.sql, queries.sql, transactions.sql, argus_dump.sql
frontend/           aplicação React/Vite/TypeScript PT+EN (12 testes Vitest)
storage/            datasets CSV, comprovativos e evidências
logs/               auditoria diária append-only (YYYY_MM_DD.log)
docs/               architecture/, use_cases/, der/, wireframes/, sequence_diagrams/, class_diagrams/
```

## 3. Arranque (Linux / Servidor)

O modo de desenvolvimento usa os processos locais geridos por `./argus`.

### Arranque nativo Linux (`./argus`)

Requer Python 3.10+, Node.js 22+, MariaDB 11.8 (incluindo `mariadb-install-db`), `curl` e, para compilar `mysqlclient`, `libmariadb-dev`/`pkg-config`. O script `./argus` seleciona explicitamente as definições de desenvolvimento. Para servir produção, use `config.settings.production`, configure uma `DJANGO_SECRET_KEY` forte (mínimo de 50 caracteres), hosts/origens reais e TLS no proxy; as opções de HTTPS, cookies seguros e HSTS são ativadas por omissão e configuráveis via `DJANGO_SECURE_SSL_REDIRECT`, `DJANGO_SESSION_COOKIE_SECURE`, `DJANGO_CSRF_COOKIE_SECURE` e `DJANGO_SECURE_HSTS_*`.

```bash
./argus setup
./argus start
```


`./argus setup` para os serviços, verifica as dependências de sistema e versões (Python >= 3.10, Node.js >= 22, MariaDB 11.8, headers Python e MariaDB/MySQL, `curl`). Em Debian/Ubuntu, quando for preciso instalar/atualizar MariaDB e os índices APT não oferecerem 11.8, configura o repositório oficial MariaDB 11.8 com verificação GPG antes de instalar. Se faltarem headers Python ou MariaDB/MySQL, pergunta se quer instalá-los via gestor de pacotes. As restantes dependências ausentes/desatualizadas também são apresentadas para confirmação. Depois cria `.env` a partir de `.env.example` (se não existir), cria `.venv` e instala `backend/requirements.txt`, instala as dependências do frontend (`npm install`), inicializa o datadir MariaDB (se necessário), cria a base de dados e carrega `schema.sql`, `views.sql` e `seed.sql`, e aplica as migrações Django apenas se existirem pendentes. No fim volta a parar a BD; não arranca serviços — isso é feito por `./argus start`. É idempotente: só faz o que estiver em falta e termina com `setup ok, all requirements fulfilled`. `./argus setup db` verifica e prepara apenas a base de dados. O script deve ser executado como utilizador normal; se for invocado com `sudo`, re-executa-se como o utilizador original (`SUDO_USER`).

`./argus start` prepara automaticamente o que faltar (`.env`, dependências, BD) e reinicia todos os serviços do Argus, pela ordem BD, backend e frontend; `stop`, `restart` e `status` também aceitam `[all|db|backend|frontend]`. Todos os comandos são verbose (etapas `==>` e resultados `[ok]`). No fim de `start` e `restart` são mostrados os links locais (frontend, API health/docs, login, admin e MariaDB). Além dos PID files, detecta processos do backend/frontend pelo diretório e comando do projeto, e a BD pelo datadir Argus. A BD usa `ARGUS_DB_DATA_DIR` (por omissão `.local/mariadb`). Logs de execução ficam em `.run/logs/`; os logs de auditoria mantêm o formato diário.

`./argus build` compila o frontend para `frontend/dist` e executa `collectstatic` para reunir os estáticos Django em `backend/staticfiles`. Por omissão, usa `config.settings.production`; configure uma `DJANGO_SECRET_KEY` de produção antes de executar. É possível escolher outras definições, por exemplo `DJANGO_SETTINGS_MODULE=config.settings.development ./argus build`. Este comando não arranca os serviços: `./argus start` continua a usar o servidor de desenvolvimento Vite e não compila o frontend. Em produção, sirva `frontend/dist` pelo Nginx e configure o `index.html` para não ficar em cache; os nomes com hash dos assets Vite podem ser guardados em cache. O identificador de build é incluído no HTML e no bundle para detetar alterações entre builds.

### 3.5 Onde verificar

| Serviço | URL |
|---|---|
| Frontend | http://localhost:5173 |
| API health check | http://localhost:8000/api/v1/health |
| API docs (Swagger) | http://localhost:8000/api/v1/docs |
| Login / criação de conta | http://localhost:8000/accounts/login/ |
| Admin Django | http://localhost:8000/admin/ |
| MariaDB | `127.0.0.1:3306` |

### 3.6 Utilizadores de demonstração

Password comum: `argus2026!`

| Email | Papel |
|---|---|
| `admin@argus.isep.ipp.pt` | admin |
| `ines.moderadora@argus.isep.ipp.pt` | moderador |
| `rui.contribuidor@isep.ipp.pt` | investigador + contribuidor |
| `ana.investigadora@fe.up.pt` | investigador |

## 4. Testes Automatizados (94 testes)

```bash
# Backend: 82 testes (MariaDB, serviços e API)
./.venv/bin/python -m pytest -c backend/pytest.ini -v

# Frontend: 12 testes (Unitários + UI Components + i18n PT/EN)
npm --prefix frontend test
```

## 5. Documentação e Modelação

Ver índice completo em **[docs/README.md](./docs/README.md)** (Arquitetura em 4 Camadas + OAuth/Docker/BI em `docs/architecture/architecture.md`, Casos de Uso `V1–A6`, DER 11 tabelas, Diagrama de Classes de Domínio + 29 diagramas por US, 29 Diagramas de Sequência e Wireframes/Wireflow).
