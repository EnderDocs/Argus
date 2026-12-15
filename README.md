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

Requer Python 3, Node.js 22 e MariaDB 11.8. O gestor não inicializa nem limpa a BD automaticamente. `schema.sql` e `seed.sql` são destrutivos se executados numa base existente.

```bash
cp .env.example .env
python3 -m venv .venv
.venv/bin/pip install -r backend/requirements.txt
cd frontend && npm install && cd ..
./argus start
```

`./argus start` reinicia todos os serviços do Argus, pela ordem BD, backend e frontend; `stop`, `restart` e `status` também aceitam `[all|db|backend|frontend]`. Além dos PID files, detecta processos do backend/frontend pelo diretório e comando do projeto, e a BD pelo datadir Argus. A BD usa `ARGUS_DB_DATA_DIR` (por omissão `.local/mariadb`) e requer um diretório MariaDB 11.8 previamente inicializado. Logs de execução ficam em `.run/logs/`; os logs de auditoria mantêm o formato diário.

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
