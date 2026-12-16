# C2 — Submeter Dataset Privado (Diagrama de Classes)

> **Ator:** Contribuidor  
> **Resumo:** Wizard de 4 passos idêntico a C1 mas com visibility='privado' e preço >= 0€ (0€ gerido pelo Contribuidor; >0€ pelo Moderador).

## Ficheiros
- **Visualização vetorial (SVG):** [C2_class.svg](./C2_class.svg)
- **PlantUML:** [C2_class.puml](./C2_class.puml)
- **Draw.io:** [C2_class.drawio](./C2_class.drawio)

![Diagrama de Classes C2](./C2_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `DatasetsRouter` | `<<Router>>` | 0 | 3 |
| `CsvValidationDomain` | `<<Domain>>` | 0 | 1 |
| `Dataset` | `<<Model>>` | 5 | 0 |
| `DatasetSensor` | `<<Model>>` | 2 | 0 |
| `Tag` | `<<Model>>` | 2 | 0 |

## Código PlantUML
```plantuml
@startuml C2_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title C2 — Submeter Dataset Privado · Diagrama de Classes (Contribuidor)

class DatasetsRouter <<Router>> {
  +upload_csv(request, file)
  +create_dataset(request, payload)
  +update_dataset(request, id, payload)
}
class CsvValidationDomain <<Domain>> {
  +validate_csv(data: bytes): ValidationReport
}
class Dataset <<Model>> {
  +dataset_id: int
  +visibility: 'privado'
  +price: Decimal
  +file_path: str
  +preview_json: JSON
}
class DatasetSensor <<Model>> {
  +model: str
  +position: str
}
class Tag <<Model>> {
  +tag_id: int
  +name: str
}

DatasetsRouter --> CsvValidationDomain : valida
DatasetsRouter --> Dataset : persiste privado
Dataset --> DatasetSensor : 1..*
Dataset --> Tag : 1..*
@enduml
```
