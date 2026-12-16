# M3 — Atuar sobre Reports e Denúncias (Diagrama de Sequência)

> **Ator:** Moderador  
> **Resumo:** Análise e resolução de denúncias, com extensão condicional SYS-4 (despublicar dataset -> status='escondido' sem apagar).

## Ficheiros
- **Visualização vetorial (SVG):** [M3_sequence.svg](./M3_sequence.svg)
- **PlantUML:** [M3_sequence.puml](./M3_sequence.puml)
- **Draw.io:** [M3_sequence.drawio](./M3_sequence.drawio)

![Diagrama de Sequência M3](./M3_sequence.svg)

## Fluxo Detalhado
1. **Moderador → ModerationUI:** Abre /moderation e seleciona report
2. **ModerationUI → ModerationRouter:** GET /api/v1/moderation/reports?include_closed=true
3. **ModerationRouter → ModerationUI:** 200 OK [ abertos, em_analise, resolvidos, rejeitados ]
4. **Moderador → ModerationUI:** [opt] Marca 'Em análise' -> POST /reports/{id}/review
5. **Moderador → ModerationUI:** Escreve nota (+ opcional 'Esconder dataset' com confirmação) e resolve
6. **ModerationUI → ModerationRouter:** POST /api/v1/moderation/reports/{id}/decision { decision, note, unpublish }
7. **ModerationRouter → MariaDB:** BEGIN -> UPDATE reports SET status, resolved_by, resolution_note
8. **ModerationRouter → MariaDB:** [extend unpublish=true SYS-4] UPDATE datasets SET status='escondido'
9. **ModerationRouter → MariaDB:** COMMIT
10. **ModerationRouter → Audit:** log_action('report_resolvido' + opt 'dataset_despublicado')
11. **ModerationRouter → ModerationUI:** 200 OK { report_id, status }

## Regras e Exceções
- RN-19: dataset despublicado nunca é apagado da BD.

## Código PlantUML
```plantuml
@startuml M3_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title M3 — Atuar sobre Reports e Denúncias (Moderador)

actor "Moderador" as Moderador
participant "ModerationUI\n<<ModerationPage>>" as ModerationUI
participant "ModerationRouter\n<</api/v1/moderation>>" as ModerationRouter
participant "MariaDB\n<<reports/datasets>>" as MariaDB
participant "Audit\n<<YYYY_MM_DD.log>>" as Audit

activate Moderador
Moderador -> ModerationUI : 1. Abre /moderation e seleciona report
activate ModerationUI
ModerationUI -> ModerationRouter : 2. GET /api/v1/moderation/reports?include_closed=true
activate ModerationRouter
ModerationRouter --> ModerationUI : 3. 200 OK [ abertos, em_analise, resolvidos, rejeitados ]
deactivate ModerationRouter
Moderador -> ModerationUI : 4. [opt] Marca 'Em análise' -> POST /reports/{id}/review
Moderador -> ModerationUI : 5. Escreve nota (+ opcional 'Esconder dataset' com confirmação) e resolve
ModerationUI -> ModerationRouter : 6. POST /api/v1/moderation/reports/{id}/decision { decision, note, unpublish }
activate ModerationRouter
ModerationRouter -> MariaDB : 7. BEGIN -> UPDATE reports SET status, resolved_by, resolution_note
activate MariaDB
ModerationRouter -> MariaDB : 8. [extend unpublish=true SYS-4] UPDATE datasets SET status='escondido'
ModerationRouter -> MariaDB : 9. COMMIT
ModerationRouter -> Audit : 10. log_action('report_resolvido' + opt 'dataset_despublicado')
activate Audit
ModerationRouter --> ModerationUI : 11. 200 OK { report_id, status }
deactivate ModerationRouter
deactivate Audit
deactivate MariaDB
deactivate ModerationUI
deactivate Moderador

note over Moderador, Audit: RN-19: dataset despublicado nunca é apagado da BD.
@enduml
```
