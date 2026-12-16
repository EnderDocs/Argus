# M4 — Moderar Datasets Publicados e Reviews (Diagrama de Sequência)

> **Ator:** Moderador  
> **Resumo:** Ocultar/repor reviews abusivas (RN-15, excluindo-as da média) e solicitar correções ao contribuidor por mensagem direta.

## Ficheiros
- **Visualização vetorial (SVG):** [M4_sequence.svg](./M4_sequence.svg)
- **PlantUML:** [M4_sequence.puml](./M4_sequence.puml)
- **Draw.io:** [M4_sequence.drawio](./M4_sequence.drawio)

![Diagrama de Sequência M4](./M4_sequence.svg)

## Fluxo Detalhado
1. **Moderador → DetailUI:** Abre /datasets/{id} -> tab Reviews (vê reviews visíveis e ocultadas)
2. **Moderador → DetailUI:** Clica 'Ocultar review' ou 'Repor review'
3. **DetailUI → ModerationRouter:** POST /api/v1/moderation/reviews/{review_id}/visibility { hidden }
4. **ModerationRouter → MariaDB:** UPDATE reviews SET hidden=? WHERE review_id=?
5. **ModerationRouter → Audit:** log_action(email, 'review_moderada', review_id, hidden)
6. **ModerationRouter → DetailUI:** 200 OK { review_id, hidden }
7. **Moderador → DetailUI:** [opt] Clica 'Pedir correções' -> envia mensagem ao owner

## Regras e Exceções
- RN-15: reviews com hidden=TRUE não entram no cálculo de avg_rating em vw_dataset_catalog.

## Código PlantUML
```plantuml
@startuml M4_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title M4 — Moderar Datasets Publicados e Reviews (Moderador)

actor "Moderador" as Moderador
participant "DetailUI\n<<Catalog.tsx>>" as DetailUI
participant "ModerationRouter\n<</api/v1/moderation>>" as ModerationRouter
participant "MariaDB\n<<reviews/messages>>" as MariaDB
participant "Audit\n<<YYYY_MM_DD.log>>" as Audit

activate Moderador
Moderador -> DetailUI : 1. Abre /datasets/{id} -> tab Reviews (vê reviews visíveis e ocultadas)
activate DetailUI
Moderador -> DetailUI : 2. Clica 'Ocultar review' ou 'Repor review'
DetailUI -> ModerationRouter : 3. POST /api/v1/moderation/reviews/{review_id}/visibility { hidden }
activate ModerationRouter
ModerationRouter -> MariaDB : 4. UPDATE reviews SET hidden=? WHERE review_id=?
activate MariaDB
ModerationRouter -> Audit : 5. log_action(email, 'review_moderada', review_id, hidden)
activate Audit
ModerationRouter --> DetailUI : 6. 200 OK { review_id, hidden }
deactivate ModerationRouter
Moderador -> DetailUI : 7. [opt] Clica 'Pedir correções' -> envia mensagem ao owner
deactivate Audit
deactivate MariaDB
deactivate DetailUI
deactivate Moderador

note over Moderador, Audit: RN-15: reviews com hidden=TRUE não entram no cálculo de avg_rating em vw_dataset_catalog.
@enduml
```
