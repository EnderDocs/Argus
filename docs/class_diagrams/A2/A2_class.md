# A2 — Gerir Permissões (Roles Acumuláveis) (Diagrama de Classes)

> **Ator:** Administrador  
> **Resumo:** Atribuição e revogação de múltiplos roles (investigador, contribuidor, moderador, admin) a outros utilizadores (RN-22).

## Ficheiros
- **Visualização vetorial (SVG):** [A2_class.svg](./A2_class.svg)
- **PlantUML:** [A2_class.puml](./A2_class.puml)
- **Draw.io:** [A2_class.drawio](./A2_class.drawio)

![Diagrama de Classes A2](./A2_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `UsersRouter` | `<<Router>>` | 0 | 1 |
| `PermissionGuard` | `<<Security>>` | 0 | 1 |
| `User` | `<<Model>>` | 2 | 2 |
| `AuditService` | `<<Service>>` | 0 | 1 |

## Código PlantUML
```plantuml
@startuml A2_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title A2 — Gerir Permissões (Roles Acumuláveis) · Diagrama de Classes (Administrador)

class UsersRouter <<Router>> {
  +update_user(request, user_id, payload)
}
class PermissionGuard <<Security>> {
  +require_admin(request): User
}
class User <<Model>> {
  +user_id: int
  +role: SET(inv,contrib,mod,admin)
  --
  +roles: set
  +has_role(*roles): bool
}
class AuditService <<Service>> {
  +log_action(actor, action, details)
}

UsersRouter --> PermissionGuard : valida admin
UsersRouter --> User : atualiza SET role
UsersRouter --> AuditService : audita
@enduml
```
