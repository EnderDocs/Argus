# A5 — Gerir Taxonomia de Tags (Diagrama de Classes)

> **Ator:** Administrador  
> **Resumo:** Criação, renomeação e eliminação de tags globais (tags + dataset_tags) com contagem real de datasets associados.

## Ficheiros
- **Visualização vetorial (SVG):** [A5_class.svg](./A5_class.svg)
- **PlantUML:** [A5_class.puml](./A5_class.puml)
- **Draw.io:** [A5_class.drawio](./A5_class.drawio)

![Diagrama de Classes A5](./A5_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `CatalogRouter` | `<<Router>>` | 0 | 4 |
| `Tag` | `<<Model>>` | 2 | 0 |
| `AuditService` | `<<Service>>` | 0 | 1 |

## Código PlantUML
```plantuml
@startuml A5_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title A5 — Gerir Taxonomia de Tags · Diagrama de Classes (Administrador)

class CatalogRouter <<Router>> {
  +list_tags(request)
  +create_tag(request, payload)
  +update_tag(request, tag_id, payload)
  +delete_tag(request, tag_id)
}
class Tag <<Model>> {
  +tag_id: int
  +name: str
}
class AuditService <<Service>> {
  +log_action(actor, action, details)
}

CatalogRouter --> Tag : CRUD taxonomia
CatalogRouter --> AuditService : audita
@enduml
```
