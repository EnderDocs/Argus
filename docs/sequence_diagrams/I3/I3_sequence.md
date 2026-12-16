# I3 — Avaliar Qualidade do Dataset (Review) (Diagrama de Sequência)

> **Ator:** Investigador  
> **Resumo:** Submissão de avaliação qualitativa (-1 MAU, 0 NEUTRO, +1 BOM) apenas após download registado e no máximo 1 por par (dataset, utilizador).

## Ficheiros
- **Visualização vetorial (SVG):** [I3_sequence.svg](./I3_sequence.svg)
- **PlantUML:** [I3_sequence.puml](./I3_sequence.puml)
- **Draw.io:** [I3_sequence.drawio](./I3_sequence.drawio)

![Diagrama de Sequência I3](./I3_sequence.svg)

## Fluxo Detalhado
1. **Investigador → DetailUI:** Escolhe BOM (+1)/NEUTRA (0)/MAU (-1), comentário e submete
2. **DetailUI → ModerationRouter:** POST /api/v1/moderation/datasets/{id}/reviews { rating, comment }
3. **ModerationRouter → MariaDB:** SELECT 1 FROM downloads WHERE dataset_id=? AND user_id=? (RN-07)
4. **ModerationRouter → MariaDB:** SELECT 1 FROM reviews WHERE dataset_id=? AND user_id=? (RN-06)
5. **ModerationRouter → MariaDB:** INSERT INTO reviews (dataset_id, user_id, rating, comment, hidden=FALSE)
6. **MariaDB → ModerationRouter:** review_id (CHECK rating IN (-1,0,1))
7. **ModerationRouter → DetailUI:** 200 OK { review_id, rating, comment, created_at }
8. **DetailUI → Investigador:** Atualiza lista de reviews e gauge quantitativa/qualitativa

## Regras e Exceções
- Sem download prévio -> 403 Forbidden. Review duplicada -> 409 Conflict.

## Código PlantUML
```plantuml
@startuml I3_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title I3 — Avaliar Qualidade do Dataset (Review) (Investigador)

actor "Investigador" as Investigador
participant "DetailUI\n<<Tab Reviews>>" as DetailUI
participant "ModerationRouter\n<</api/v1/moderation>>" as ModerationRouter
participant "MariaDB\n<<downloads/reviews>>" as MariaDB

activate Investigador
Investigador -> DetailUI : 1. Escolhe BOM (+1)/NEUTRA (0)/MAU (-1), comentário e submete
activate DetailUI
DetailUI -> ModerationRouter : 2. POST /api/v1/moderation/datasets/{id}/reviews { rating, comment }
activate ModerationRouter
ModerationRouter -> MariaDB : 3. SELECT 1 FROM downloads WHERE dataset_id=? AND user_id=? (RN-07)
activate MariaDB
ModerationRouter -> MariaDB : 4. SELECT 1 FROM reviews WHERE dataset_id=? AND user_id=? (RN-06)
ModerationRouter -> MariaDB : 5. INSERT INTO reviews (dataset_id, user_id, rating, comment, hidden=FALSE)
MariaDB --> ModerationRouter : 6. review_id (CHECK rating IN (-1,0,1))
deactivate MariaDB
ModerationRouter --> DetailUI : 7. 200 OK { review_id, rating, comment, created_at }
deactivate ModerationRouter
DetailUI --> Investigador : 8. Atualiza lista de reviews e gauge quantitativa/qualitativa
deactivate DetailUI
deactivate Investigador

note over Investigador, MariaDB: Sem download prévio -> 403 Forbidden. Review duplicada -> 409 Conflict.
@enduml
```
