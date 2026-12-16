# M5 — Moderar Transações de Acesso (Diagrama de Classes)

> **Ator:** Moderador  
> **Resumo:** Supervisão do histórico de pedidos e concessões de acesso pago (em validação, aprovados e rejeitados).

## Ficheiros
- **Visualização vetorial (SVG):** [M5_class.svg](./M5_class.svg)
- **PlantUML:** [M5_class.puml](./M5_class.puml)
- **Draw.io:** [M5_class.drawio](./M5_class.drawio)

![Diagrama de Classes M5](./M5_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `AccessRouter` | `<<Router>>` | 0 | 1 |
| `DatasetAccess` | `<<Model>>` | 5 | 0 |
| `Dataset` | `<<Model>>` | 3 | 0 |

## Código PlantUML
```plantuml
@startuml M5_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title M5 — Moderar Transações de Acesso · Diagrama de Classes (Moderador)

class AccessRouter <<Router>> {
  +pending_access(request, include_decided)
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
  +name: str
  +price: Decimal
}

AccessRouter --> DatasetAccess : supervisiona
DatasetAccess --> Dataset : referencia
@enduml
```
