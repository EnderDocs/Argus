# V4 — Consultar Rankings (Diagrama de Classes)

> **Ator:** Visitante  
> **Resumo:** Consulta dos top datasets ordenados por avaliação média visível (-1 a +1) e por total de downloads.

## Ficheiros
- **Visualização vetorial (SVG):** [V4_class.svg](./V4_class.svg)
- **PlantUML:** [V4_class.puml](./V4_class.puml)
- **Draw.io:** [V4_class.drawio](./V4_class.drawio)

![Diagrama de Classes V4](./V4_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `CatalogRouter` | `<<Router>>` | 0 | 1 |
| `DatasetCatalog` | `<<SQL View>>` | 6 | 0 |

## Código PlantUML
```plantuml
@startuml V4_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title V4 — Consultar Rankings · Diagrama de Classes (Visitante)

class CatalogRouter <<Router>> {
  +rankings(request, by: str, limit: int)
}
class DatasetCatalog <<SQL View>> {
  +dataset_id: int
  +name: str
  +owner_name: str
  +downloads: int
  +avg_rating: Decimal
  +is_certified: bool
}

CatalogRouter --> DatasetCatalog : ordena por rating/downloads
@enduml
```
