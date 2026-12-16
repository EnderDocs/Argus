# M1 — Validar Certificação (Diagrama de Sequência)

> **Ator:** Moderador  
> **Resumo:** Análise de pedido de certificação e evidência física, aprovando ou rejeitando com nota obrigatória e auditoria.

## Ficheiros
- **Visualização vetorial (SVG):** [M1_sequence.svg](./M1_sequence.svg)
- **PlantUML:** [M1_sequence.puml](./M1_sequence.puml)
- **Draw.io:** [M1_sequence.drawio](./M1_sequence.drawio)

![Diagrama de Sequência M1](./M1_sequence.svg)

## Fluxo Detalhado
1. **Moderador → CertsUI:** Abre /moderation/certifications
2. **CertsUI → ModerationRouter:** GET /api/v1/moderation/certifications?include_decided=true
3. **ModerationRouter → CertsUI:** 200 OK [ pendentes, aprovadas, rejeitadas ]
4. **Moderador → CertsUI:** Clica 'Abrir evidência'
5. **CertsUI → ModerationRouter:** GET /api/v1/moderation/certifications/{id}/evidence
6. **ModerationRouter → Storage:** Lê evidência + Audit 'evidencia_certificacao_consultada'
7. **Moderador → CertsUI:** Preenche nota obrigatória e clica Certificar / Rejeitar
8. **CertsUI → ModerationRouter:** POST /api/v1/moderation/certifications/{id}/decision { decision, note }
9. **ModerationRouter → MariaDB:** BEGIN -> SELECT FOR UPDATE -> UPDATE status,decided_by,note -> COMMIT
10. **ModerationRouter → Audit:** log_action(email, 'certificacao_aprovado|rejeitado', cert_id)
11. **ModerationRouter → CertsUI:** 200 OK { cert_id, status }

## Regras e Exceções
- Aprovação ativa is_certified=1 em vw_dataset_catalog (independente das reviews).

## Código PlantUML
```plantuml
@startuml M1_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title M1 — Validar Certificação (Moderador)

actor "Moderador" as Moderador
participant "CertsUI\n<<CertificationsPage>>" as CertsUI
participant "ModerationRouter\n<</api/v1/moderation>>" as ModerationRouter
participant "Storage\n<<storage/evidence>>" as Storage
participant "MariaDB\n<<certifications>>" as MariaDB
participant "Audit\n<<YYYY_MM_DD.log>>" as Audit

activate Moderador
Moderador -> CertsUI : 1. Abre /moderation/certifications
activate CertsUI
CertsUI -> ModerationRouter : 2. GET /api/v1/moderation/certifications?include_decided=true
activate ModerationRouter
ModerationRouter --> CertsUI : 3. 200 OK [ pendentes, aprovadas, rejeitadas ]
deactivate ModerationRouter
Moderador -> CertsUI : 4. Clica 'Abrir evidência'
CertsUI -> ModerationRouter : 5. GET /api/v1/moderation/certifications/{id}/evidence
activate ModerationRouter
ModerationRouter -> Storage : 6. Lê evidência + Audit 'evidencia_certificacao_consultada'
activate Storage
Moderador -> CertsUI : 7. Preenche nota obrigatória e clica Certificar / Rejeitar
CertsUI -> ModerationRouter : 8. POST /api/v1/moderation/certifications/{id}/decision { decision, note }
ModerationRouter -> MariaDB : 9. BEGIN -> SELECT FOR UPDATE -> UPDATE status,decided_by,note -> COMMIT
activate MariaDB
ModerationRouter -> Audit : 10. log_action(email, 'certificacao_aprovado|rejeitado', cert_id)
activate Audit
ModerationRouter --> CertsUI : 11. 200 OK { cert_id, status }
deactivate ModerationRouter
deactivate Audit
deactivate MariaDB
deactivate Storage
deactivate CertsUI
deactivate Moderador

note over Moderador, Audit: Aprovação ativa is_certified=1 em vw_dataset_catalog (independente das reviews).
@enduml
```
