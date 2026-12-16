# C3 — Solicitar Certificação do Dataset (Diagrama de Sequência)

> **Ator:** Contribuidor  
> **Resumo:** Submissão de pedido de certificação anti-IA com descrição do robô, ambiente e evidência física/calibração (<=10MB).

## Ficheiros
- **Visualização vetorial (SVG):** [C3_sequence.svg](./C3_sequence.svg)
- **PlantUML:** [C3_sequence.puml](./C3_sequence.puml)
- **Draw.io:** [C3_sequence.drawio](./C3_sequence.drawio)

![Diagrama de Sequência C3](./C3_sequence.svg)

## Fluxo Detalhado
1. **Contribuidor → DetailUI:** Preenche robot_desc, env_desc, checkboxes reais e anexa evidência
2. **DetailUI → ModerationRouter:** POST /api/v1/moderation/datasets/{id}/certifications (multipart)
3. **ModerationRouter → MariaDB:** Verifica dataset publicado do owner (RN-08) e sem pendente (RN-09)
4. **ModerationRouter → MariaDB:** INSERT INTO certifications (status='pendente', robot_desc, env_desc)
5. **ModerationRouter → Storage:** Grava storage/evidence/{uid}/{cert_id}_{filename}
6. **ModerationRouter → MariaDB:** UPDATE certifications SET evidence_path=?
7. **ModerationRouter → Audit:** log_action(email, 'certificacao_pedida', cert_id)
8. **ModerationRouter → DetailUI:** 200 OK { cert_id, status: 'pendente' }
9. **DetailUI → Contribuidor:** Pedido encaminhado para a fila do Moderador (M1)

## Regras e Exceções
- Coluna gerada pending_dataset_id + UNIQUE impede >1 pedido pendente por dataset (409 Conflict).

## Código PlantUML
```plantuml
@startuml C3_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title C3 — Solicitar Certificação do Dataset (Contribuidor)

actor "Contribuidor" as Contribuidor
participant "DetailUI\n<<React SPA>>" as DetailUI
participant "ModerationRouter\n<</api/v1/moderation>>" as ModerationRouter
participant "MariaDB\n<<datasets/certifications>>" as MariaDB
participant "Storage\n<<storage/evidence>>" as Storage
participant "Audit\n<<YYYY_MM_DD.log>>" as Audit

activate Contribuidor
Contribuidor -> DetailUI : 1. Preenche robot_desc, env_desc, checkboxes reais e anexa evidência
activate DetailUI
DetailUI -> ModerationRouter : 2. POST /api/v1/moderation/datasets/{id}/certifications (multipart)
activate ModerationRouter
ModerationRouter -> MariaDB : 3. Verifica dataset publicado do owner (RN-08) e sem pendente (RN-09)
activate MariaDB
ModerationRouter -> MariaDB : 4. INSERT INTO certifications (status='pendente', robot_desc, env_desc)
ModerationRouter -> Storage : 5. Grava storage/evidence/{uid}/{cert_id}_{filename}
activate Storage
ModerationRouter -> MariaDB : 6. UPDATE certifications SET evidence_path=?
ModerationRouter -> Audit : 7. log_action(email, 'certificacao_pedida', cert_id)
activate Audit
ModerationRouter --> DetailUI : 8. 200 OK { cert_id, status: 'pendente' }
deactivate ModerationRouter
DetailUI --> Contribuidor : 9. Pedido encaminhado para a fila do Moderador (M1)
deactivate DetailUI
deactivate Audit
deactivate Storage
deactivate MariaDB
deactivate Contribuidor

note over Contribuidor, Audit: Coluna gerada pending_dataset_id + UNIQUE impede >1 pedido pendente por dataset (409 Conflict).
@enduml
```
