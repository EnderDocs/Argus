# C1 — Submeter Dataset Público (Diagrama de Classes)

> **Ator:** Contribuidor  
> **Resumo:** Wizard de 4 passos (Informação, Sensores, Ficheiro CSV com SYS-1 e Nota Q em memória, Publicação) com preço bloqueado a 0€.

## Ficheiros
- **Visualização vetorial (SVG):** [C1_class.svg](./C1_class.svg)
- **PlantUML:** [C1_class.puml](./C1_class.puml)
- **Draw.io:** [C1_class.drawio](./C1_class.drawio)

![Diagrama de Classes C1](./C1_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `DatasetsRouter` | `<<Router>>` | 0 | 2 |
| `CsvValidationDomain` | `<<Domain>>` | 0 | 1 |
| `ValidationReport` | `<<ValueObject>>` | 5 | 0 |
| `StorageService` | `<<Service>>` | 0 | 2 |
| `Dataset` | `<<Model>>` | 5 | 0 |
| `DatasetSensor` | `<<Model>>` | 3 | 0 |

## Código PlantUML
```plantuml
@startuml C1_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title C1 — Submeter Dataset Público · Diagrama de Classes (Contribuidor)

class DatasetsRouter <<Router>> {
  +upload_csv(request, file)
  +create_dataset(request, payload)
}
class CsvValidationDomain <<Domain>> {
  +validate_csv(data: bytes): ValidationReport
}
class ValidationReport <<ValueObject>> {
  +valid: bool
  +quality: float
  +metrics: dict
  +preview: dict
  +errors: list
}
class StorageService <<Service>> {
  +write_staging()
  +commit_staging()
}
class Dataset <<Model>> {
  +dataset_id: int
  +visibility: 'publico'
  +price: 0.00
  +file_path: str
  +preview_json: JSON
}
class DatasetSensor <<Model>> {
  +model: str
  +position: str
  +details: str
}

DatasetsRouter --> CsvValidationDomain : SYS-1
CsvValidationDomain --> ValidationReport : calcula Q
DatasetsRouter --> StorageService : staging->final
DatasetsRouter --> Dataset : persiste
Dataset --> DatasetSensor : 1..*
@enduml
```
