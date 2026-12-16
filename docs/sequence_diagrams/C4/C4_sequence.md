# C4 — Decidir Pedido de Acesso Gratuito (Diagrama de Sequência)

> **Ator:** Contribuidor  
> **Resumo:** Aprovação ou rejeição atómica (SYS-3 / RN-12) de pedidos a datasets privados gratuitos (price=0€) com nota obrigatória.

## Ficheiros
- **Visualização vetorial (SVG):** [C4_sequence.svg](./C4_sequence.svg)
- **PlantUML:** [C4_sequence.puml](./C4_sequence.puml)
- **Draw.io:** [C4_sequence.drawio](./C4_sequence.drawio)

![Diagrama de Sequência C4](./C4_sequence.svg)

## Fluxo Detalhado
1. **Contribuidor → AccessUI:** Abre /contributor/access-requests
2. **AccessUI → AccessRouter:** GET /api/v1/access/contributor
3. **AccessRouter → MariaDB:** SELECT pedidos WHERE owner=user AND privado AND price=0
4. **AccessRouter → AccessUI:** 200 OK [ pedidos gratuitos ]
5. **Contribuidor → AccessUI:** Preenche nota obrigatória (RN-24) e clica Aprovar/Rejeitar
6. **AccessUI → AccessRouter:** POST /api/v1/access/{id}/decision { decision, decision_note }
7. **AccessRouter → MariaDB:** [SYS-3] BEGIN -> SELECT FOR UPDATE -> UPDATE status,decided_by,note -> COMMIT
8. **AccessRouter → Audit:** log_action(email, 'acesso_aprovado|rejeitado', access_id)
9. **AccessRouter → AccessUI:** 200 OK { access_id, status }

## Regras e Exceções
- RN-12: SELECT FOR UPDATE evita decisões concorrentes. RN-21: acesso aprovado é vitalício.

## Código PlantUML
```plantuml
@startuml C4_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title C4 — Decidir Pedido de Acesso Gratuito (Contribuidor)

actor "Contribuidor" as Contribuidor
participant "AccessUI\n<<ContributorAccessPage>>" as AccessUI
participant "AccessRouter\n<</api/v1/access>>" as AccessRouter
participant "MariaDB\n<<dataset_access>>" as MariaDB
participant "Audit\n<<YYYY_MM_DD.log>>" as Audit

activate Contribuidor
Contribuidor -> AccessUI : 1. Abre /contributor/access-requests
activate AccessUI
AccessUI -> AccessRouter : 2. GET /api/v1/access/contributor
activate AccessRouter
AccessRouter -> MariaDB : 3. SELECT pedidos WHERE owner=user AND privado AND price=0
activate MariaDB
AccessRouter --> AccessUI : 4. 200 OK [ pedidos gratuitos ]
deactivate AccessRouter
Contribuidor -> AccessUI : 5. Preenche nota obrigatória (RN-24) e clica Aprovar/Rejeitar
AccessUI -> AccessRouter : 6. POST /api/v1/access/{id}/decision { decision, decision_note }
activate AccessRouter
AccessRouter -> MariaDB : 7. [SYS-3] BEGIN -> SELECT FOR UPDATE -> UPDATE status,decided_by,note -> COMMIT
AccessRouter -> Audit : 8. log_action(email, 'acesso_aprovado|rejeitado', access_id)
activate Audit
AccessRouter --> AccessUI : 9. 200 OK { access_id, status }
deactivate AccessRouter
deactivate Audit
deactivate MariaDB
deactivate AccessUI
deactivate Contribuidor

note over Contribuidor, Audit: RN-12: SELECT FOR UPDATE evita decisões concorrentes. RN-21: acesso aprovado é vitalício.
@enduml
```
