# A2 — Gerir Permissões (Roles Acumuláveis) (Diagrama de Sequência)

> **Ator:** Administrador  
> **Resumo:** Atribuição e revogação de múltiplos roles (investigador, contribuidor, moderador, admin) a outros utilizadores (RN-22).

## Ficheiros
- **Visualização vetorial (SVG):** [A2_sequence.svg](./A2_sequence.svg)
- **PlantUML:** [A2_sequence.puml](./A2_sequence.puml)
- **Draw.io:** [A2_sequence.drawio](./A2_sequence.drawio)

![Diagrama de Sequência A2](./A2_sequence.svg)

## Fluxo Detalhado
1. **Administrador → AdminUsersUI:** Clica num role na linha de outro utilizador (ex.: '+ contribuidor')
2. **AdminUsersUI → UsersRouter:** PATCH /api/v1/users/{user_id} { roles: ['contribuidor','investigador'] }
3. **UsersRouter → UsersRouter:** require_admin() + valida user_id != admin.user_id e roles não vazios
4. **UsersRouter → MariaDB:** UPDATE users SET role='contribuidor,investigador' WHERE user_id=?
5. **MariaDB → UsersRouter:** OK
6. **UsersRouter → Audit:** log_action(admin.email, 'utilizador_atualizado', user_id)
7. **UsersRouter → AdminUsersUI:** 200 OK { user_id, roles[] }
8. **AdminUsersUI → Administrador:** Atualiza badges de roles acumuláveis na tabela

## Regras e Exceções
- RN-22: único ator autorizado a alterar roles. Tentar alterar os próprios roles -> 403 Forbidden.

## Código PlantUML
```plantuml
@startuml A2_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title A2 — Gerir Permissões (Roles Acumuláveis) (Administrador)

actor "Administrador" as Administrador
participant "AdminUsersUI\n<<AdminUsersPage>>" as AdminUsersUI
participant "UsersRouter\n<</api/v1/users>>" as UsersRouter
participant "MariaDB\n<<users>>" as MariaDB
participant "Audit\n<<YYYY_MM_DD.log>>" as Audit

activate Administrador
Administrador -> AdminUsersUI : 1. Clica num role na linha de outro utilizador (ex.: '+ contribuidor')
activate AdminUsersUI
AdminUsersUI -> UsersRouter : 2. PATCH /api/v1/users/{user_id} { roles: ['contribuidor','investigador'] }
activate UsersRouter
UsersRouter -> UsersRouter : 3. require_admin() + valida user_id != admin.user_id e roles não vazios
UsersRouter -> MariaDB : 4. UPDATE users SET role='contribuidor,investigador' WHERE user_id=?
activate MariaDB
MariaDB --> UsersRouter : 5. OK
deactivate MariaDB
UsersRouter -> Audit : 6. log_action(admin.email, 'utilizador_atualizado', user_id)
activate Audit
UsersRouter --> AdminUsersUI : 7. 200 OK { user_id, roles[] }
deactivate UsersRouter
AdminUsersUI --> Administrador : 8. Atualiza badges de roles acumuláveis na tabela
deactivate AdminUsersUI
deactivate Audit
deactivate Administrador

note over Administrador, Audit: RN-22: único ator autorizado a alterar roles. Tentar alterar os próprios roles -> 403 Forbidden.
@enduml
```
