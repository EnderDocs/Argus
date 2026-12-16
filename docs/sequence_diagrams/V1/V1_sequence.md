# V1 — Pesquisar Datasets (Diagrama de Sequência)

> **Ator:** Visitante  
> **Resumo:** Pesquisa pública no catálogo com filtros de texto, visibilidade, certificação, preço, sensor, conexão wired/wireless, sample rate e ordenação.

## Ficheiros
- **Visualização vetorial (SVG):** [V1_sequence.svg](./V1_sequence.svg)
- **PlantUML:** [V1_sequence.puml](./V1_sequence.puml)
- **Draw.io:** [V1_sequence.drawio](./V1_sequence.drawio)

![Diagrama de Sequência V1](./V1_sequence.svg)

## Fluxo Detalhado
1. **Visitante → CatalogUI:** Aplica pesquisa/filtros (q, visibility, certified, price, sensor, rate)
2. **CatalogUI → CatalogRouter:** GET /api/v1/catalog/datasets?q=...&limit=6&offset=0
3. **CatalogRouter → MariaDB:** SELECT * FROM vw_dataset_catalog WHERE filtros
4. **CatalogRouter → MariaDB:** EXISTS em dataset_tags / dataset_sensors (se q/sensor)
5. **MariaDB → CatalogRouter:** total + página de 6 datasets publicados
6. **CatalogRouter → CatalogUI:** 200 OK { total, items[] }
7. **CatalogUI → Visitante:** Mostra catálogo paginado, preço (>0€) e rating (-1 a +1)

## Regras e Exceções
- Se Visitante clicar em Download/Ação protegida -> redireciona para /login/?next=...

## Código PlantUML
```plantuml
@startuml V1_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title V1 — Pesquisar Datasets (Visitante)

actor "Visitante" as Visitante
participant "CatalogUI\n<<React SPA>>" as CatalogUI
participant "CatalogRouter\n<</api/v1/catalog>>" as CatalogRouter
participant "MariaDB\n<<vw_dataset_catalog>>" as MariaDB

activate Visitante
Visitante -> CatalogUI : 1. Aplica pesquisa/filtros (q, visibility, certified, price, sensor, rate)
activate CatalogUI
CatalogUI -> CatalogRouter : 2. GET /api/v1/catalog/datasets?q=...&limit=6&offset=0
activate CatalogRouter
CatalogRouter -> MariaDB : 3. SELECT * FROM vw_dataset_catalog WHERE filtros
activate MariaDB
CatalogRouter -> MariaDB : 4. EXISTS em dataset_tags / dataset_sensors (se q/sensor)
MariaDB --> CatalogRouter : 5. total + página de 6 datasets publicados
deactivate MariaDB
CatalogRouter --> CatalogUI : 6. 200 OK { total, items[] }
deactivate CatalogRouter
CatalogUI --> Visitante : 7. Mostra catálogo paginado, preço (>0€) e rating (-1 a +1)
deactivate CatalogUI
deactivate Visitante

note over Visitante, MariaDB: Se Visitante clicar em Download/Ação protegida -> redireciona para /login/?next=...
@enduml
```
