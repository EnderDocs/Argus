# A3 — Atuar sobre Utilizadores Sinalizados (Diagrama de Classes)

> **Ator:** Administrador  
> **Resumo:** Tratamento administrativo de contas sinalizadas pelo Moderador (M8): suspender conta ou remover flag 'sinalizado'.

## Ficheiros
- **Visualização vetorial (SVG):** [A3_class.svg](./A3_class.svg)
- **PlantUML:** [A3_class.puml](./A3_class.puml)
- **Draw.io:** [A3_class.drawio](./A3_class.drawio)

![Diagrama de Classes A3](./A3_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `UsersRouter` | `<<Router>>` | 0 | 2 |
| `User` | `<<Model>>` | 2 | 1 |
| `AuditService` | `<<Service>>` | 0 | 1 |

## Código PlantUML
```plantuml
@startuml A3_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title A3 — Atuar sobre Utilizadores Sinalizados · Diagrama de Classes (Administrador)

class UsersRouter <<Router>> {
  +list_users(request, q)
  +update_user(request, user_id, payload)
}
class User <<Model>> {
  +user_id: int
  +flags: SET(susp,ban,verif,sinal)
  --
  +is_suspended: bool
}
class AuditService <<Service>> {
  +log_action(actor, action, details)
}

UsersRouter --> User : suspende/limpa flag
UsersRouter --> AuditService : audita
@enduml
```
