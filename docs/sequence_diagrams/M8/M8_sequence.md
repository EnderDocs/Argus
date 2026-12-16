# M8 — Sinalizar Utilizador (Diagrama de Sequência)

> **Ator:** Moderador  
> **Resumo:** Adição da flag 'sinalizado' em users.flags para posterior decisão administrativa (A3), sem suspender a conta (RN-25).

## Ficheiros
- **Visualização vetorial (SVG):** [M8_sequence.svg](./M8_sequence.svg)
- **PlantUML:** [M8_sequence.puml](./M8_sequence.puml)
- **Draw.io:** [M8_sequence.drawio](./M8_sequence.drawio)

![Diagrama de Sequência M8](./M8_sequence.svg)

## Fluxo Detalhado
1. **Moderador → ModerationUI:** Num report contra utilizador, marca e clica 'Sinalizar utilizador'
2. **ModerationUI → ModerationRouter:** POST /api/v1/moderation/users/{target_user_id}/flag
3. **ModerationRouter → MariaDB:** require_moderator() -> UPDATE users SET flags = flags | 'sinalizado'
4. **MariaDB → ModerationRouter:** flags atualizadas
5. **ModerationRouter → Audit:** log_action(moderador.email, 'utilizador_sinalizado', user_id)
6. **ModerationRouter → ModerationUI:** 200 OK { user_id, flags }
7. **ModerationUI → Moderador:** Confirmação: conta sinalizada para decisão do Admin (A3)

## Regras e Exceções
- RN-25: separação de poderes — Moderador sinaliza, Administrador decide suspensão.

## Código PlantUML
```plantuml
@startuml M8_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title M8 — Sinalizar Utilizador (Moderador)

actor "Moderador" as Moderador
participant "ModerationUI\n<<ModerationPage>>" as ModerationUI
participant "ModerationRouter\n<</api/v1/moderation>>" as ModerationRouter
participant "MariaDB\n<<users>>" as MariaDB
participant "Audit\n<<YYYY_MM_DD.log>>" as Audit

activate Moderador
Moderador -> ModerationUI : 1. Num report contra utilizador, marca e clica 'Sinalizar utilizador'
activate ModerationUI
ModerationUI -> ModerationRouter : 2. POST /api/v1/moderation/users/{target_user_id}/flag
activate ModerationRouter
ModerationRouter -> MariaDB : 3. require_moderator() -> UPDATE users SET flags = flags | 'sinalizado'
activate MariaDB
MariaDB --> ModerationRouter : 4. flags atualizadas
deactivate MariaDB
ModerationRouter -> Audit : 5. log_action(moderador.email, 'utilizador_sinalizado', user_id)
activate Audit
ModerationRouter --> ModerationUI : 6. 200 OK { user_id, flags }
deactivate ModerationRouter
ModerationUI --> Moderador : 7. Confirmação: conta sinalizada para decisão do Admin (A3)
deactivate ModerationUI
deactivate Audit
deactivate Moderador

note over Moderador, Audit: RN-25: separação de poderes — Moderador sinaliza, Administrador decide suspensão.
@enduml
```
