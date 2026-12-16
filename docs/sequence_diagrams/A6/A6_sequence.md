# A6 — Consultar Registo de Auditoria (Diagrama de Sequência)

> **Ator:** Administrador  
> **Resumo:** Consulta filtrada por data do ficheiro diário append-only logs/YYYY_MM_DD.log com todas as ações sensíveis (RN-18).

## Ficheiros
- **Visualização vetorial (SVG):** [A6_sequence.svg](./A6_sequence.svg)
- **PlantUML:** [A6_sequence.puml](./A6_sequence.puml)
- **Draw.io:** [A6_sequence.drawio](./A6_sequence.drawio)

![Diagrama de Sequência A6](./A6_sequence.svg)

## Fluxo Detalhado
1. **Administrador → AuditUI:** Acede a /admin/audit e seleciona data (YYYY-MM-DD)
2. **AuditUI → UsersRouter:** GET /api/v1/users/audit/log?date=YYYY_MM_DD
3. **UsersRouter → UsersRouter:** require_admin() + valida formato de data YYYY_MM_DD
4. **UsersRouter → AuditLogs:** Lê ficheiro append-only logs/YYYY_MM_DD.log
5. **AuditLogs → UsersRouter:** Linhas de auditoria (timestamp | ator | ação | detalhes)
6. **UsersRouter → AuditUI:** 200 OK { date, lines[] }
7. **AuditUI → Administrador:** Apresenta tabela estruturada de eventos auditados

## Regras e Exceções
- RN-18: ficheiro diário append-only fora da BD; sem registo para a data devolve lista vazia.

## Código PlantUML
```plantuml
@startuml A6_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title A6 — Consultar Registo de Auditoria (Administrador)

actor "Administrador" as Administrador
participant "AuditUI\n<<AuditLogPage>>" as AuditUI
participant "UsersRouter\n<</api/v1/users>>" as UsersRouter
participant "AuditLogs\n<<logs/YYYY_MM_DD.log>>" as AuditLogs

activate Administrador
Administrador -> AuditUI : 1. Acede a /admin/audit e seleciona data (YYYY-MM-DD)
activate AuditUI
AuditUI -> UsersRouter : 2. GET /api/v1/users/audit/log?date=YYYY_MM_DD
activate UsersRouter
UsersRouter -> UsersRouter : 3. require_admin() + valida formato de data YYYY_MM_DD
UsersRouter -> AuditLogs : 4. Lê ficheiro append-only logs/YYYY_MM_DD.log
activate AuditLogs
AuditLogs --> UsersRouter : 5. Linhas de auditoria (timestamp | ator | ação | detalhes)
deactivate AuditLogs
UsersRouter --> AuditUI : 6. 200 OK { date, lines[] }
deactivate UsersRouter
AuditUI --> Administrador : 7. Apresenta tabela estruturada de eventos auditados
deactivate AuditUI
deactivate Administrador

note over Administrador, AuditLogs: RN-18: ficheiro diário append-only fora da BD; sem registo para a data devolve lista vazia.
@enduml
```
