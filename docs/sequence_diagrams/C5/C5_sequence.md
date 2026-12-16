# C5 — Responder a Mensagem (Diagrama de Sequência)

> **Ator:** Contribuidor  
> **Resumo:** Leitura de conversas diretas, marcação como lida e resposta na mesma thread (parent_id) com contexto opcional de dataset.

## Ficheiros
- **Visualização vetorial (SVG):** [C5_sequence.svg](./C5_sequence.svg)
- **PlantUML:** [C5_sequence.puml](./C5_sequence.puml)
- **Draw.io:** [C5_sequence.drawio](./C5_sequence.drawio)

![Diagrama de Sequência C5](./C5_sequence.svg)

## Fluxo Detalhado
1. **Contribuidor → MessagesUI:** Abre /messages e seleciona conversa
2. **MessagesUI → ModerationRouter:** GET /api/v1/moderation/messages
3. **ModerationRouter → MariaDB:** SELECT * FROM messages WHERE sender=user OR receiver=user
4. **ModerationRouter → MessagesUI:** 200 OK [ threads ]
5. **MessagesUI → ModerationRouter:** [opt não lida] POST /api/v1/moderation/messages/{id}/read
6. **Contribuidor → MessagesUI:** Escreve resposta e envia (mantendo ou mudando dataset)
7. **MessagesUI → ModerationRouter:** POST /api/v1/moderation/messages { receiver_id, parent_id, body }
8. **ModerationRouter → MariaDB:** INSERT INTO messages (sender, receiver, parent_id, dataset_id, body)
9. **ModerationRouter → MessagesUI:** 200 OK { message_id, created_at }

## Regras e Exceções
- Valida que parent_id pertence ao mesmo par (sender, receiver).

## Código PlantUML
```plantuml
@startuml C5_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title C5 — Responder a Mensagem (Contribuidor)

actor "Contribuidor" as Contribuidor
participant "MessagesUI\n<<Messages.tsx>>" as MessagesUI
participant "ModerationRouter\n<</api/v1/moderation>>" as ModerationRouter
participant "MariaDB\n<<messages>>" as MariaDB

activate Contribuidor
Contribuidor -> MessagesUI : 1. Abre /messages e seleciona conversa
activate MessagesUI
MessagesUI -> ModerationRouter : 2. GET /api/v1/moderation/messages
activate ModerationRouter
ModerationRouter -> MariaDB : 3. SELECT * FROM messages WHERE sender=user OR receiver=user
activate MariaDB
ModerationRouter --> MessagesUI : 4. 200 OK [ threads ]
deactivate ModerationRouter
MessagesUI -> ModerationRouter : 5. [opt não lida] POST /api/v1/moderation/messages/{id}/read
activate ModerationRouter
Contribuidor -> MessagesUI : 6. Escreve resposta e envia (mantendo ou mudando dataset)
MessagesUI -> ModerationRouter : 7. POST /api/v1/moderation/messages { receiver_id, parent_id, body }
ModerationRouter -> MariaDB : 8. INSERT INTO messages (sender, receiver, parent_id, dataset_id, body)
ModerationRouter --> MessagesUI : 9. 200 OK { message_id, created_at }
deactivate ModerationRouter
deactivate MariaDB
deactivate MessagesUI
deactivate Contribuidor

note over Contribuidor, MariaDB: Valida que parent_id pertence ao mesmo par (sender, receiver).
@enduml
```
