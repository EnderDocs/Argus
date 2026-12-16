# A3 — Atuar sobre Utilizadores Sinalizados (Diagrama de Sequência)

> **Ator:** Administrador  
> **Resumo:** Tratamento administrativo de contas sinalizadas pelo Moderador (M8): suspender conta ou remover flag 'sinalizado'.

## Ficheiros
- **Visualização vetorial (SVG):** [A3_sequence.svg](./A3_sequence.svg)
- **PlantUML:** [A3_sequence.puml](./A3_sequence.puml)
- **Draw.io:** [A3_sequence.drawio](./A3_sequence.drawio)

![Diagrama de Sequência A3](./A3_sequence.svg)

## Fluxo Detalhado
1. **Administrador → AdminUsersUI:** Filtra /admin/users por flag = 'sinalizado'
2. **AdminUsersUI → Administrador:** Mostra contas sinalizadas pelo Moderador (M8)
3. **Administrador → AdminUsersUI:** Decide suspender (adiciona 'suspenso') ou limpar sinalização
4. **AdminUsersUI → UsersRouter:** PATCH /api/v1/users/{user_id} { flags: [...] }
5. **UsersRouter → MariaDB:** UPDATE users SET flags=? WHERE user_id=?
6. **UsersRouter → Audit:** log_action(admin.email, 'utilizador_atualizado', user_id)
7. **UsersRouter → AdminUsersUI:** 200 OK { user_id, flags[] }

## Regras e Exceções
- RN-17: utilizador com flag 'suspenso' fica imediatamente impedido de fazer login.

## Código PlantUML
```plantuml
@startuml A3_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title A3 — Atuar sobre Utilizadores Sinalizados (Administrador)

actor "Administrador" as Administrador
participant "AdminUsersUI\n<<AdminUsersPage>>" as AdminUsersUI
participant "UsersRouter\n<</api/v1/users>>" as UsersRouter
participant "MariaDB\n<<users>>" as MariaDB
participant "Audit\n<<YYYY_MM_DD.log>>" as Audit

activate Administrador
Administrador -> AdminUsersUI : 1. Filtra /admin/users por flag = 'sinalizado'
activate AdminUsersUI
AdminUsersUI --> Administrador : 2. Mostra contas sinalizadas pelo Moderador (M8)
deactivate AdminUsersUI
Administrador -> AdminUsersUI : 3. Decide suspender (adiciona 'suspenso') ou limpar sinalização
activate AdminUsersUI
AdminUsersUI -> UsersRouter : 4. PATCH /api/v1/users/{user_id} { flags: [...] }
activate UsersRouter
UsersRouter -> MariaDB : 5. UPDATE users SET flags=? WHERE user_id=?
activate MariaDB
UsersRouter -> Audit : 6. log_action(admin.email, 'utilizador_atualizado', user_id)
activate Audit
UsersRouter --> AdminUsersUI : 7. 200 OK { user_id, flags[] }
deactivate UsersRouter
deactivate Audit
deactivate MariaDB
deactivate AdminUsersUI
deactivate Administrador

note over Administrador, Audit: RN-17: utilizador com flag 'suspenso' fica imediatamente impedido de fazer login.
@enduml
```
