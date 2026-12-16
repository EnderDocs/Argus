# V2 — Consultar Ficha Técnica do Dataset (Diagrama de Classes)

> **Ator:** Visitante  
> **Resumo:** Consulta completa de metadados, sensores, tags, avaliação média qualitativa/quantitativa e reviews visíveis.

## Ficheiros
- **Visualização vetorial (SVG):** [V2_class.svg](./V2_class.svg)
- **PlantUML:** [V2_class.puml](./V2_class.puml)
- **Draw.io:** [V2_class.drawio](./V2_class.drawio)

![Diagrama de Classes V2](./V2_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `CatalogRouter` | `<<Router>>` | 0 | 1 |
| `DatasetCatalog` | `<<SQL View>>` | 4 | 0 |
| `Dataset` | `<<Model>>` | 5 | 0 |
| `DatasetSensor` | `<<Model>>` | 3 | 0 |
| `Review` | `<<Model>>` | 4 | 0 |

## Código PlantUML
```plantuml
@startuml V2_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title V2 — Consultar Ficha Técnica do Dataset · Diagrama de Classes (Visitante)

class CatalogRouter <<Router>> {
  +dataset_detail(request, dataset_id)
}
class DatasetCatalog <<SQL View>> {
  +dataset_id: int
  +avg_rating: Decimal
  +qualitative_label: str
  +is_certified: bool
}
class Dataset <<Model>> {
  +dataset_id: int
  +description: str
  +dataset_version: str
  +visibility: str
  +preview_json: JSON
}
class DatasetSensor <<Model>> {
  +model: str
  +position: str
  +details: str
}
class Review <<Model>> {
  +review_id: int
  +rating: int
  +comment: str
  +hidden: bool
}

CatalogRouter --> DatasetCatalog : lê resumo
CatalogRouter --> Dataset : lê detalhe
Dataset --> DatasetSensor : 1..*
Dataset --> Review : 0..*
@enduml
```
