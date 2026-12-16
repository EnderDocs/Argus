# M2 — Validar Comprovativo de Pagamento (Diagrama de Sequência)

> **Ator:** Moderador  
> **Resumo:** Validação de comprovativos de datasets pagos com transação atómica SYS-3 (SELECT FOR UPDATE), nota obrigatória e acesso vitalício.

## Ficheiros
- **Visualização vetorial (SVG):** [M2_sequence.svg](./M2_sequence.svg)
- **PlantUML:** [M2_sequence.puml](./M2_sequence.puml)
- **Draw.io:** [M2_sequence.drawio](./M2_sequence.drawio)

![Diagrama de Sequência M2](./M2_sequence.svg)

## Fluxo Detalhado
1. **Moderador → PaymentsUI:** Abre /moderation/payments
2. **PaymentsUI → AccessRouter:** GET /api/v1/access/pending?include_decided=true
3. **AccessRouter → PaymentsUI:** 200 OK [ em_validacao, aprovados, rejeitados ]
4. **Moderador → PaymentsUI:** Consulta comprovativo (GET /api/v1/access/{id}/proof)
5. **AccessRouter → Storage:** Serve ficheiro de storage/payments/ (no-store)
6. **Moderador → PaymentsUI:** Preenche nota obrigatória (RN-24) e clica Validar/Rejeitar
7. **PaymentsUI → AccessRouter:** POST /api/v1/access/{id}/decision { decision, decision_note }
8. **AccessRouter → MariaDB:** [SYS-3] BEGIN -> SELECT FOR UPDATE -> UPDATE status,decided_by,note -> COMMIT
9. **AccessRouter → Audit:** log_action(email, 'acesso_aprovado|rejeitado', access_id)
10. **AccessRouter → PaymentsUI:** 200 OK { access_id, status }

## Regras e Exceções
- RN-12: aprovação concorrente devolve 409 Conflict. RN-21: acesso aprovado é vitalício.

## Código PlantUML
```plantuml
@startuml M2_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title M2 — Validar Comprovativo de Pagamento (Moderador)

actor "Moderador" as Moderador
participant "PaymentsUI\n<<PaymentsPage>>" as PaymentsUI
participant "AccessRouter\n<</api/v1/access>>" as AccessRouter
participant "Storage\n<<storage/payments>>" as Storage
participant "MariaDB\n<<dataset_access>>" as MariaDB
participant "Audit\n<<YYYY_MM_DD.log>>" as Audit

activate Moderador
Moderador -> PaymentsUI : 1. Abre /moderation/payments
activate PaymentsUI
PaymentsUI -> AccessRouter : 2. GET /api/v1/access/pending?include_decided=true
activate AccessRouter
AccessRouter --> PaymentsUI : 3. 200 OK [ em_validacao, aprovados, rejeitados ]
deactivate AccessRouter
Moderador -> PaymentsUI : 4. Consulta comprovativo (GET /api/v1/access/{id}/proof)
AccessRouter -> Storage : 5. Serve ficheiro de storage/payments/ (no-store)
activate Storage
Moderador -> PaymentsUI : 6. Preenche nota obrigatória (RN-24) e clica Validar/Rejeitar
PaymentsUI -> AccessRouter : 7. POST /api/v1/access/{id}/decision { decision, decision_note }
activate AccessRouter
AccessRouter -> MariaDB : 8. [SYS-3] BEGIN -> SELECT FOR UPDATE -> UPDATE status,decided_by,note -> COMMIT
activate MariaDB
AccessRouter -> Audit : 9. log_action(email, 'acesso_aprovado|rejeitado', access_id)
activate Audit
AccessRouter --> PaymentsUI : 10. 200 OK { access_id, status }
deactivate AccessRouter
deactivate Audit
deactivate MariaDB
deactivate Storage
deactivate PaymentsUI
deactivate Moderador

note over Moderador, Audit: RN-12: aprovação concorrente devolve 409 Conflict. RN-21: acesso aprovado é vitalício.
@enduml
```
