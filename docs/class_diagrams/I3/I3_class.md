# I3 — Avaliar Qualidade do Dataset (Review) (Diagrama de Classes)

> **Ator:** Investigador  
> **Resumo:** Submissão de avaliação qualitativa (-1 MAU, 0 NEUTRO, +1 BOM) apenas após download registado e no máximo 1 por par (dataset, utilizador).

## Ficheiros
- **Visualização vetorial (SVG):** [I3_class.svg](./I3_class.svg)
- **PlantUML:** [I3_class.puml](./I3_class.puml)
- **Draw.io:** [I3_class.drawio](./I3_class.drawio)

![Diagrama de Classes I3](./I3_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `ModerationRouter` | `<<Router>>` | 0 | 1 |
| `Download` | `<<Model>>` | 3 | 0 |
| `Review` | `<<Model>>` | 6 | 0 |
| `Dataset` | `<<Model>>` | 2 | 0 |

## Código PlantUML
```plantuml
@startuml I3_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title I3 — Avaliar Qualidade do Dataset (Review) · Diagrama de Classes (Investigador)

class ModerationRouter <<Router>> {
  +create_review(request, dataset_id, payload)
}
class Download <<Model>> {
  +download_id: int
  +dataset_id: int
  +user_id: int
}
class Review <<Model>> {
  +review_id: int
  +dataset_id: int
  +user_id: int
  +rating: TINYINT
  +comment: str
  +hidden: bool
}
class Dataset <<Model>> {
  +dataset_id: int
  +status: str
}

ModerationRouter --> Download : verifica pré-condição
ModerationRouter --> Review : cria única
Review --> Dataset : avalia
@enduml
```
