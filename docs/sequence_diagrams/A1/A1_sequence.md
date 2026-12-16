# A1 — Gerir Utilizadores (Diagrama de Sequência)

> **Ator:** Administrador  
> **Resumo:** Listagem, criação, edição, suspensão e reativação de contas de utilizadores com proteção contra auto-suspensão.

## Ficheiros
- **Visualização vetorial (SVG):** [A1_sequence.svg](./A1_sequence.svg)
- **PlantUML:** [A1_sequence.puml](./A1_sequence.puml)
- **Draw.io:** [A1_sequence.drawio](./A1_sequence.drawio)

![Diagrama de Sequência A1](./A1_sequence.svg)

## Fluxo Detalhado
1. **Administrador → AdminUsersUI:** Abre /admin/users
2. **AdminUsersUI → UsersRouter:** GET /api/v1/users
3. **UsersRouter → MariaDB:** require_admin() -> SELECT * FROM users ORDER BY nome
4. **UsersRouter → AdminUsersUI:** 200 OK [ utilizadores ]
5. **Administrador → AdminUsersUI:** Cria utilizador (+ Convidar) ou suspende/reativa conta (com confirmação)
6. **AdminUsersUI → UsersRouter:** POST /api/v1/users ou PATCH /api/v1/users/{id} { flags }
7. **UsersRouter → MariaDB:** Bloqueia auto-suspensão (403) ou executa INSERT/UPDATE users
8. **UsersRouter → Audit:** log_action(admin.email, 'utilizador_criado|atualizado', user_id)
9. **UsersRouter → AdminUsersUI:** 200 OK { user }

## Regras e Exceções
- Auto-suspensão bloqueada na UI e no backend (403 Forbidden).

## Código PlantUML
```plantuml
@startuml A1_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title A1 — Gerir Utilizadores (Administrador)

actor "Administrador" as Administrador
participant "AdminUsersUI\n<<AdminUsersPage>>" as AdminUsersUI
participant "UsersRouter\n<</api/v1/users>>" as UsersRouter
participant "MariaDB\n<<users>>" as MariaDB
participant "Audit\n<<YYYY_MM_DD.log>>" as Audit

activate Administrador
Administrador -> AdminUsersUI : 1. Abre /admin/users
activate AdminUsersUI
AdminUsersUI -> UsersRouter : 2. GET /api/v1/users
activate UsersRouter
UsersRouter -> MariaDB : 3. require_admin() -> SELECT * FROM users ORDER BY nome
activate MariaDB
UsersRouter --> AdminUsersUI : 4. 200 OK [ utilizadores ]
deactivate UsersRouter
Administrador -> AdminUsersUI : 5. Cria utilizador (+ Convidar) ou suspende/reativa conta (com confirmação)
AdminUsersUI -> UsersRouter : 6. POST /api/v1/users ou PATCH /api/v1/users/{id} { flags }
activate UsersRouter
UsersRouter -> MariaDB : 7. Bloqueia auto-suspensão (403) ou executa INSERT/UPDATE users
UsersRouter -> Audit : 8. log_action(admin.email, 'utilizador_criado|atualizado', user_id)
activate Audit
UsersRouter --> AdminUsersUI : 9. 200 OK { user }
deactivate UsersRouter
deactivate Audit
deactivate MariaDB
deactivate AdminUsersUI
deactivate Administrador

note over Administrador, Audit: Auto-suspensão bloqueada na UI e no backend (403 Forbidden).
@enduml
```
