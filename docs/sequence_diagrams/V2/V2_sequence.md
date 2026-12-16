# V2 — Consultar Ficha Técnica do Dataset (Diagrama de Sequência)

> **Ator:** Visitante  
> **Resumo:** Consulta completa de metadados, sensores, tags, avaliação média qualitativa/quantitativa e reviews visíveis.

## Ficheiros
- **Visualização vetorial (SVG):** [V2_sequence.svg](./V2_sequence.svg)
- **PlantUML:** [V2_sequence.puml](./V2_sequence.puml)
- **Draw.io:** [V2_sequence.drawio](./V2_sequence.drawio)

![Diagrama de Sequência V2](./V2_sequence.svg)

## Fluxo Detalhado
1. **Visitante → DetailUI:** Abre /datasets/{dataset_id}
2. **DetailUI → CatalogRouter:** GET /api/v1/catalog/datasets/{dataset_id}
3. **CatalogRouter → MariaDB:** SELECT * FROM vw_dataset_catalog WHERE dataset_id=?
4. **CatalogRouter → MariaDB:** SELECT sensors, tags e reviews (hidden=FALSE)
5. **MariaDB → CatalogRouter:** Metadados + sensores + tags + reviews visíveis
6. **CatalogRouter → DetailUI:** 200 OK { metadados, sensors[], tags[], reviews[], preview_json }
7. **DetailUI → Visitante:** Renderiza ficha técnica, gauge (-1 a +1) e separadores

## Regras e Exceções
- Dataset inexistente ou não publicado -> 404 Not Found. Privado sem acesso -> preview_restricted=true.

## Código PlantUML
```plantuml
@startuml V2_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title V2 — Consultar Ficha Técnica do Dataset (Visitante)

actor "Visitante" as Visitante
participant "DetailUI\n<<React SPA>>" as DetailUI
participant "CatalogRouter\n<</api/v1/catalog>>" as CatalogRouter
participant "MariaDB\n<<datasets/sensors/reviews>>" as MariaDB

activate Visitante
Visitante -> DetailUI : 1. Abre /datasets/{dataset_id}
activate DetailUI
DetailUI -> CatalogRouter : 2. GET /api/v1/catalog/datasets/{dataset_id}
activate CatalogRouter
CatalogRouter -> MariaDB : 3. SELECT * FROM vw_dataset_catalog WHERE dataset_id=?
activate MariaDB
CatalogRouter -> MariaDB : 4. SELECT sensors, tags e reviews (hidden=FALSE)
MariaDB --> CatalogRouter : 5. Metadados + sensores + tags + reviews visíveis
deactivate MariaDB
CatalogRouter --> DetailUI : 6. 200 OK { metadados, sensors[], tags[], reviews[], preview_json }
deactivate CatalogRouter
DetailUI --> Visitante : 7. Renderiza ficha técnica, gauge (-1 a +1) e separadores
deactivate DetailUI
deactivate Visitante

note over Visitante, MariaDB: Dataset inexistente ou não publicado -> 404 Not Found. Privado sem acesso -> preview_restricted=true.
@enduml
```
