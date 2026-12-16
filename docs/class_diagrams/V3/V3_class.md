# V3 — Pré-visualizar Dados do Dataset (Diagrama de Classes)

> **Ator:** Visitante  
> **Resumo:** Renderização gráfica SVG e tabular da amostra temporal (preview_json), regenerando a partir do CSV se estiver vazio.

## Ficheiros
- **Visualização vetorial (SVG):** [V3_class.svg](./V3_class.svg)
- **PlantUML:** [V3_class.puml](./V3_class.puml)
- **Draw.io:** [V3_class.drawio](./V3_class.drawio)

![Diagrama de Classes V3](./V3_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `DatasetsRouter` | `<<Router>>` | 0 | 1 |
| `Dataset` | `<<Model>>` | 4 | 0 |
| `CsvValidationDomain` | `<<Domain>>` | 0 | 1 |
| `StorageService` | `<<Service>>` | 0 | 1 |

## Código PlantUML
```plantuml
@startuml V3_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title V3 — Pré-visualizar Dados do Dataset · Diagrama de Classes (Visitante)

class DatasetsRouter <<Router>> {
  +get_preview(request, dataset_id)
}
class Dataset <<Model>> {
  +dataset_id: int
  +visibility: str
  +file_path: str
  +preview_json: JSON
}
class CsvValidationDomain <<Domain>> {
  +build_preview(path: Path): dict
}
class StorageService <<Service>> {
  +resolve(rel_path: str): Path
}

DatasetsRouter --> Dataset : lê/atualiza
DatasetsRouter --> StorageService : resolve CSV
DatasetsRouter --> CsvValidationDomain : gera amostra
@enduml
```
