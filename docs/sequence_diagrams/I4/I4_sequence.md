# I4 — Reportar Problema (Diagrama de Sequência)

> **Ator:** Investigador  
> **Resumo:** Denúncia de dataset (ficheiro corrompido, metadados incorretos, dados falsos, privacidade) encaminhada para a fila de moderação.

## Ficheiros
- **Visualização vetorial (SVG):** [I4_sequence.svg](./I4_sequence.svg)
- **PlantUML:** [I4_sequence.puml](./I4_sequence.puml)
- **Draw.io:** [I4_sequence.drawio](./I4_sequence.drawio)

![Diagrama de Sequência I4](./I4_sequence.svg)

## Fluxo Detalhado
1. **Investigador → DetailUI:** Clica 'Reportar problema', seleciona categoria e descrição
2. **DetailUI → ModerationRouter:** POST /api/v1/moderation/reports { dataset_id, category, description }
3. **ModerationRouter → MariaDB:** INSERT INTO reports (reporter_id, dataset_id, category, status='aberto')
4. **MariaDB → ModerationRouter:** report_id (CHECK dataset_id OR target_user_id)
5. **ModerationRouter → Audit:** log_action(email, 'report_criado', report_id)
6. **ModerationRouter → DetailUI:** 200 OK { report_id, status: 'aberto' }
7. **DetailUI → Investigador:** Confirmação de denúncia enviada ao Moderador

## Regras e Exceções
- Aparece imediatamente em vw_moderation_queue para o Moderador (M3).

## Código PlantUML
```plantuml
@startuml I4_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title I4 — Reportar Problema (Investigador)

actor "Investigador" as Investigador
participant "DetailUI\n<<React SPA>>" as DetailUI
participant "ModerationRouter\n<</api/v1/moderation>>" as ModerationRouter
participant "MariaDB\n<<reports>>" as MariaDB
participant "Audit\n<<YYYY_MM_DD.log>>" as Audit

activate Investigador
Investigador -> DetailUI : 1. Clica 'Reportar problema', seleciona categoria e descrição
activate DetailUI
DetailUI -> ModerationRouter : 2. POST /api/v1/moderation/reports { dataset_id, category, description }
activate ModerationRouter
ModerationRouter -> MariaDB : 3. INSERT INTO reports (reporter_id, dataset_id, category, status='aberto')
activate MariaDB
MariaDB --> ModerationRouter : 4. report_id (CHECK dataset_id OR target_user_id)
deactivate MariaDB
ModerationRouter -> Audit : 5. log_action(email, 'report_criado', report_id)
activate Audit
ModerationRouter --> DetailUI : 6. 200 OK { report_id, status: 'aberto' }
deactivate ModerationRouter
DetailUI --> Investigador : 7. Confirmação de denúncia enviada ao Moderador
deactivate DetailUI
deactivate Audit
deactivate Investigador

note over Investigador, Audit: Aparece imediatamente em vw_moderation_queue para o Moderador (M3).
@enduml
```
