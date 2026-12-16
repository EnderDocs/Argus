# A6 — Consultar Registo de Auditoria (Diagrama de Classes)

> **Ator:** Administrador  
> **Resumo:** Consulta filtrada por data do ficheiro diário append-only logs/YYYY_MM_DD.log com todas as ações sensíveis (RN-18).

## Ficheiros
- **Visualização vetorial (SVG):** [A6_class.svg](./A6_class.svg)
- **PlantUML:** [A6_class.puml](./A6_class.puml)
- **Draw.io:** [A6_class.drawio](./A6_class.drawio)

![Diagrama de Classes A6](./A6_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `UsersRouter` | `<<Router>>` | 0 | 1 |
| `PermissionGuard` | `<<Security>>` | 0 | 1 |
| `AuditService` | `<<Service>>` | 0 | 1 |

## Código PlantUML
```plantuml
@startuml A6_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title A6 — Consultar Registo de Auditoria · Diagrama de Classes (Administrador)

class UsersRouter <<Router>> {
  +audit_log(request, date: str)
}
class PermissionGuard <<Security>> {
  +require_admin(request): User
}
class AuditService <<Service>> {
  +log_action(actor, action, details)
}

UsersRouter --> PermissionGuard : exige admin
UsersRouter --> AuditService : lê ficheiro diário
@enduml
```
