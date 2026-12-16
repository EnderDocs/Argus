# M8 — Sinalizar Utilizador (Diagrama de Classes)

> **Ator:** Moderador  
> **Resumo:** Adição da flag 'sinalizado' em users.flags para posterior decisão administrativa (A3), sem suspender a conta (RN-25).

## Ficheiros
- **Visualização vetorial (SVG):** [M8_class.svg](./M8_class.svg)
- **PlantUML:** [M8_class.puml](./M8_class.puml)
- **Draw.io:** [M8_class.drawio](./M8_class.drawio)

![Diagrama de Classes M8](./M8_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `ModerationRouter` | `<<Router>>` | 0 | 1 |
| `User` | `<<Model>>` | 3 | 1 |
| `AuditService` | `<<Service>>` | 0 | 1 |

## Código PlantUML
```plantuml
@startuml M8_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title M8 — Sinalizar Utilizador · Diagrama de Classes (Moderador)

class ModerationRouter <<Router>> {
  +flag_user(request, user_id)
}
class User <<Model>> {
  +user_id: int
  +nome: str
  +flags: SET
  --
  +flag_set: set
}
class AuditService <<Service>> {
  +log_action(actor, action, details)
}

ModerationRouter --> User : adiciona flag 'sinalizado'
ModerationRouter --> AuditService : audita
@enduml
```
