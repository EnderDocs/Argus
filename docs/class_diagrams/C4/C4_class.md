# C4 — Decidir Pedido de Acesso Gratuito (Diagrama de Classes)

> **Ator:** Contribuidor  
> **Resumo:** Aprovação ou rejeição atómica (SYS-3 / RN-12) de pedidos a datasets privados gratuitos (price=0€) com nota obrigatória.

## Ficheiros
- **Visualização vetorial (SVG):** [C4_class.svg](./C4_class.svg)
- **PlantUML:** [C4_class.puml](./C4_class.puml)
- **Draw.io:** [C4_class.drawio](./C4_class.drawio)

![Diagrama de Classes C4](./C4_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `AccessRouter` | `<<Router>>` | 0 | 2 |
| `DatasetAccess` | `<<Model>>` | 5 | 0 |
| `Dataset` | `<<Model>>` | 3 | 0 |
| `AuditService` | `<<Service>>` | 0 | 1 |

## Código PlantUML
```plantuml
@startuml C4_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title C4 — Decidir Pedido de Acesso Gratuito · Diagrama de Classes (Contribuidor)

class AccessRouter <<Router>> {
  +contributor_access_requests(request)
  +decide_access(request, access_id, payload)
}
class DatasetAccess <<Model>> {
  +access_id: int
  +status: ENUM
  +decided_by: int
  +decided_at: datetime
  +decision_note: str
}
class Dataset <<Model>> {
  +dataset_id: int
  +owner_id: int
  +price: 0.00
}
class AuditService <<Service>> {
  +log_action(actor, action, details)
}

AccessRouter --> DatasetAccess : SELECT FOR UPDATE
DatasetAccess --> Dataset : dataset gratuito
AccessRouter --> AuditService : audita
@enduml
```
