# A1 — Gerir Utilizadores (Diagrama de Classes)

> **Ator:** Administrador  
> **Resumo:** Listagem, criação, edição, suspensão e reativação de contas de utilizadores com proteção contra auto-suspensão.

## Ficheiros
- **Visualização vetorial (SVG):** [A1_class.svg](./A1_class.svg)
- **PlantUML:** [A1_class.puml](./A1_class.puml)
- **Draw.io:** [A1_class.drawio](./A1_class.drawio)

![Diagrama de Classes A1](./A1_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `UsersRouter` | `<<Router>>` | 0 | 3 |
| `PermissionGuard` | `<<Security>>` | 0 | 1 |
| `User` | `<<Model>>` | 6 | 0 |
| `AuditService` | `<<Service>>` | 0 | 1 |

## Código PlantUML
```plantuml
@startuml A1_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title A1 — Gerir Utilizadores · Diagrama de Classes (Administrador)

class UsersRouter <<Router>> {
  +list_users(request, q)
  +create_user(request, payload)
  +update_user(request, user_id, payload)
}
class PermissionGuard <<Security>> {
  +require_admin(request): User
}
class User <<Model>> {
  +user_id: int
  +nome: str
  +email: str
  +role: SET
  +flags: SET
  +affiliation: str
}
class AuditService <<Service>> {
  +log_action(actor, action, details)
}

UsersRouter --> PermissionGuard : exige admin
UsersRouter --> User : gere contas
UsersRouter --> AuditService : audita
@enduml
```
