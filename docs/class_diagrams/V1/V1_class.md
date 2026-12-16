# V1 — Pesquisar Datasets (Diagrama de Classes)

> **Ator:** Visitante  
> **Resumo:** Pesquisa pública no catálogo com filtros de texto, visibilidade, certificação, preço, sensor, conexão wired/wireless, sample rate e ordenação.

## Ficheiros
- **Visualização vetorial (SVG):** [V1_class.svg](./V1_class.svg)
- **PlantUML:** [V1_class.puml](./V1_class.puml)
- **Draw.io:** [V1_class.drawio](./V1_class.drawio)

![Diagrama de Classes V1](./V1_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `CatalogRouter` | `<<Router>>` | 0 | 1 |
| `DatasetCatalog` | `<<SQL View>>` | 8 | 0 |
| `Tag` | `<<Model>>` | 2 | 0 |
| `DatasetSensor` | `<<Model>>` | 4 | 0 |

## Código PlantUML
```plantuml
@startuml V1_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title V1 — Pesquisar Datasets · Diagrama de Classes (Visitante)

class CatalogRouter <<Router>> {
  +list_datasets(q, visibility, certified, price_type, sensor, connection, min_rate, max_rate, ordering, limit, offset)
}
class DatasetCatalog <<SQL View>> {
  +dataset_id: int
  +name: str
  +visibility: str
  +price: Decimal
  +sample_rate: Decimal
  +downloads: int
  +avg_rating: Decimal
  +is_certified: bool
}
class Tag <<Model>> {
  +tag_id: int
  +name: str
}
class DatasetSensor <<Model>> {
  +sensor_id: int
  +dataset_id: int
  +model: str
  +position: str
}

CatalogRouter --> DatasetCatalog : consulta
CatalogRouter --> Tag : filtra
CatalogRouter --> DatasetSensor : filtra
@enduml
```
