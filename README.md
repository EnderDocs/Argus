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
backend/   API, autenticação e serviços Django
db/        schema.sql, views.sql, seed.sql e dependências SQL
frontend/  aplicação React/Vite
storage/   datasets, comprovativos e evidências
logs/      auditoria append-only
docs/      casos de uso e wireframes
```

## 3. Arranque local

Requer Python 3.10+, Node.js 22+, MariaDB 11.8 (incluindo `mariadb-install-db`), `curl` e, para compilar `mysqlclient`, `libmariadb-dev`/`pkg-config`.

```bash
./argus setup
./argus start
```

`./argus setup` para os serviços, verifica as dependências de sistema e versões (Python >= 3.10, Node.js >= 22, MariaDB 11.8, headers MariaDB/MySQL, `curl`). Se faltar alguma ou estiver desatualizada, pergunta se quer instalá-la/atualizá-la via gestor de pacotes (`apt-get`, `dnf` ou `pacman`). Depois cria `.env` a partir de `.env.example` (se não existir), cria `.venv` e instala `backend/requirements.txt`, instala as dependências do frontend (`npm install`), inicializa o datadir MariaDB (se necessário), cria a base de dados e carrega `schema.sql`, `views.sql` e `seed.sql`, e aplica as migrações Django apenas se existirem pendentes. No fim volta a parar a BD; não arranca serviços — isso é feito por `./argus start`. É idempotente: só faz o que estiver em falta e termina com `setup ok, all requirements fulfilled`. `./argus setup db` verifica e prepara apenas a base de dados. O script deve ser executado como utilizador normal; se for invocado com `sudo`, re-executa-se como o utilizador original (`SUDO_USER`).

`./argus start` prepara automaticamente o que faltar (`.env`, dependências, BD) e reinicia todos os serviços do Argus, pela ordem BD, backend e frontend; `stop`, `restart` e `status` também aceitam `[all|db|backend|frontend]`. Todos os comandos são verbose (etapas `==>` e resultados `[ok]`). No fim de `start` e `restart` são mostrados os links locais (frontend, API health/docs, login, admin e MariaDB). Além dos PID files, detecta processos do backend/frontend pelo diretório e comando do projeto, e a BD pelo datadir Argus. A BD usa `ARGUS_DB_DATA_DIR` (por omissão `.local/mariadb`). Logs de execução ficam em `.run/logs/`; os logs de auditoria mantêm o formato diário.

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
