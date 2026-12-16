# M6 — Moderar Mensagens (Diagrama de Sequência)

> **Ator:** Moderador  
> **Resumo:** Supervisão de comunicações reportadas por comportamento abusivo e intervenção por mensagem direta ou sinalização (M8).

## Ficheiros
- **Visualização vetorial (SVG):** [M6_sequence.svg](./M6_sequence.svg)
- **PlantUML:** [M6_sequence.puml](./M6_sequence.puml)
- **Draw.io:** [M6_sequence.drawio](./M6_sequence.drawio)

![Diagrama de Sequência M6](./M6_sequence.svg)

## Fluxo Detalhado
1. **Moderador → MessagesUI:** Analisa report de categoria 'comportamento' ou conversa direta
2. **MessagesUI → ModerationRouter:** GET /api/v1/moderation/messages
3. **ModerationRouter → MariaDB:** SELECT * FROM messages WHERE sender=user OR receiver=user
4. **ModerationRouter → MessagesUI:** 200 OK [ mensagens ]
5. **Moderador → MessagesUI:** Envia aviso formal ao utilizador ou sinaliza conta (M8)
6. **MessagesUI → ModerationRouter:** POST /api/v1/moderation/messages ou POST /users/{id}/flag
7. **ModerationRouter → Audit:** [opt flag] log_action(email, 'utilizador_sinalizado', user_id)

## Regras e Exceções
- RN-25: Moderador sinaliza mas não suspende contas; suspensão cabe ao Admin (A3).

## Código PlantUML
```plantuml
@startuml M6_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title M6 — Moderar Mensagens (Moderador)

actor "Moderador" as Moderador
participant "MessagesUI\n<<Messages/Moderation>>" as MessagesUI
participant "ModerationRouter\n<</api/v1/moderation>>" as ModerationRouter
participant "MariaDB\n<<messages/reports/users>>" as MariaDB
participant "Audit\n<<YYYY_MM_DD.log>>" as Audit

activate Moderador
Moderador -> MessagesUI : 1. Analisa report de categoria 'comportamento' ou conversa direta
activate MessagesUI
MessagesUI -> ModerationRouter : 2. GET /api/v1/moderation/messages
activate ModerationRouter
ModerationRouter -> MariaDB : 3. SELECT * FROM messages WHERE sender=user OR receiver=user
activate MariaDB
ModerationRouter --> MessagesUI : 4. 200 OK [ mensagens ]
deactivate ModerationRouter
Moderador -> MessagesUI : 5. Envia aviso formal ao utilizador ou sinaliza conta (M8)
MessagesUI -> ModerationRouter : 6. POST /api/v1/moderation/messages ou POST /users/{id}/flag
activate ModerationRouter
ModerationRouter -> Audit : 7. [opt flag] log_action(email, 'utilizador_sinalizado', user_id)
activate Audit
deactivate Audit
deactivate ModerationRouter
deactivate MariaDB
deactivate MessagesUI
deactivate Moderador

note over Moderador, Audit: RN-25: Moderador sinaliza mas não suspende contas; suspensão cabe ao Admin (A3).
@enduml
```
