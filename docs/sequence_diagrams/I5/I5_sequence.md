# I5 — Enviar Mensagem a Outro Utilizador (Diagrama de Sequência)

> **Ator:** Investigador  
> **Resumo:** Comunicação direta user-to-user onde o dataset é apenas contexto opcional que pode mudar na mesma conversa (RN-23).

## Ficheiros
- **Visualização vetorial (SVG):** [I5_sequence.svg](./I5_sequence.svg)
- **PlantUML:** [I5_sequence.puml](./I5_sequence.puml)
- **Draw.io:** [I5_sequence.drawio](./I5_sequence.drawio)

![Diagrama de Sequência I5](./I5_sequence.svg)

## Fluxo Detalhado
1. **Investigador → MessagesUI:** Abre /messages, escolhe destinatário e dataset de contexto
2. **MessagesUI → ModerationRouter:** POST /api/v1/moderation/messages { receiver_id, dataset_id?, body }
3. **ModerationRouter → MariaDB:** Valida receiver_id != sender_id (CHECK) e dataset opcional
4. **ModerationRouter → MariaDB:** INSERT INTO messages (sender_id, receiver_id, dataset_id, body)
5. **MariaDB → ModerationRouter:** message_id, created_at
6. **ModerationRouter → MessagesUI:** 200 OK { message_id, created_at }
7. **MessagesUI → Investigador:** Mostra mensagem na thread com chip do dataset em contexto

## Regras e Exceções
- RN-23: trocar dataset em contexto não cria nova conversa; gera notificação via UNION em /notifications.

## Código PlantUML
```plantuml
@startuml I5_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title I5 — Enviar Mensagem a Outro Utilizador (Investigador)

actor "Investigador" as Investigador
participant "MessagesUI\n<<Messages.tsx>>" as MessagesUI
participant "ModerationRouter\n<</api/v1/moderation>>" as ModerationRouter
participant "MariaDB\n<<users/datasets/messages>>" as MariaDB

activate Investigador
Investigador -> MessagesUI : 1. Abre /messages, escolhe destinatário e dataset de contexto
activate MessagesUI
MessagesUI -> ModerationRouter : 2. POST /api/v1/moderation/messages { receiver_id, dataset_id?, body }
activate ModerationRouter
ModerationRouter -> MariaDB : 3. Valida receiver_id != sender_id (CHECK) e dataset opcional
activate MariaDB
ModerationRouter -> MariaDB : 4. INSERT INTO messages (sender_id, receiver_id, dataset_id, body)
MariaDB --> ModerationRouter : 5. message_id, created_at
deactivate MariaDB
ModerationRouter --> MessagesUI : 6. 200 OK { message_id, created_at }
deactivate ModerationRouter
MessagesUI --> Investigador : 7. Mostra mensagem na thread com chip do dataset em contexto
deactivate MessagesUI
deactivate Investigador

note over Investigador, MariaDB: RN-23: trocar dataset em contexto não cria nova conversa; gera notificação via UNION em /notifications.
@enduml
```
