# V4 — Consultar Rankings (Diagrama de Sequência)

> **Ator:** Visitante  
> **Resumo:** Consulta dos top datasets ordenados por avaliação média visível (-1 a +1) e por total de downloads.

## Ficheiros
- **Visualização vetorial (SVG):** [V4_sequence.svg](./V4_sequence.svg)
- **PlantUML:** [V4_sequence.puml](./V4_sequence.puml)
- **Draw.io:** [V4_sequence.drawio](./V4_sequence.drawio)

![Diagrama de Sequência V4](./V4_sequence.svg)

## Fluxo Detalhado
1. **Visitante → RankingsUI:** Acede a /rankings
2. **RankingsUI → CatalogRouter:** GET /api/v1/catalog/rankings?by=rating&limit=10
3. **CatalogRouter → MariaDB:** SELECT * FROM vw_dataset_catalog ORDER BY avg_rating DESC LIMIT 10
4. **MariaDB → CatalogRouter:** Top 10 por avaliação média
5. **CatalogRouter → RankingsUI:** 200 OK [ top rating ]
6. **RankingsUI → CatalogRouter:** GET /api/v1/catalog/rankings?by=downloads&limit=10
7. **CatalogRouter → MariaDB:** SELECT * FROM vw_dataset_catalog ORDER BY downloads DESC LIMIT 10
8. **CatalogRouter → RankingsUI:** 200 OK [ top downloads ]
9. **RankingsUI → Visitante:** Renderiza pódio e tabelas (sem Índice de Confiança)

## Regras e Exceções
- Apenas datasets com status='publicado' entram nos rankings.

## Código PlantUML
```plantuml
@startuml V4_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title V4 — Consultar Rankings (Visitante)

actor "Visitante" as Visitante
participant "RankingsUI\n<<React SPA>>" as RankingsUI
participant "CatalogRouter\n<</api/v1/catalog>>" as CatalogRouter
participant "MariaDB\n<<vw_dataset_catalog>>" as MariaDB

activate Visitante
Visitante -> RankingsUI : 1. Acede a /rankings
activate RankingsUI
RankingsUI -> CatalogRouter : 2. GET /api/v1/catalog/rankings?by=rating&limit=10
activate CatalogRouter
CatalogRouter -> MariaDB : 3. SELECT * FROM vw_dataset_catalog ORDER BY avg_rating DESC LIMIT 10
activate MariaDB
MariaDB --> CatalogRouter : 4. Top 10 por avaliação média
deactivate MariaDB
CatalogRouter --> RankingsUI : 5. 200 OK [ top rating ]
deactivate CatalogRouter
RankingsUI -> CatalogRouter : 6. GET /api/v1/catalog/rankings?by=downloads&limit=10
activate CatalogRouter
CatalogRouter -> MariaDB : 7. SELECT * FROM vw_dataset_catalog ORDER BY downloads DESC LIMIT 10
activate MariaDB
CatalogRouter --> RankingsUI : 8. 200 OK [ top downloads ]
deactivate CatalogRouter
RankingsUI --> Visitante : 9. Renderiza pódio e tabelas (sem Índice de Confiança)
deactivate RankingsUI
deactivate MariaDB
deactivate Visitante

note over Visitante, MariaDB: Apenas datasets com status='publicado' entram nos rankings.
@enduml
```
