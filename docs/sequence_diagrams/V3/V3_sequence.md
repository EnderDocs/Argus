# V3 — Pré-visualizar Dados do Dataset (Diagrama de Sequência)

> **Ator:** Visitante  
> **Resumo:** Renderização gráfica SVG e tabular da amostra temporal (preview_json), regenerando a partir do CSV se estiver vazio.

## Ficheiros
- **Visualização vetorial (SVG):** [V3_sequence.svg](./V3_sequence.svg)
- **PlantUML:** [V3_sequence.puml](./V3_sequence.puml)
- **Draw.io:** [V3_sequence.drawio](./V3_sequence.drawio)

![Diagrama de Sequência V3](./V3_sequence.svg)

## Fluxo Detalhado
1. **Visitante → PreviewUI:** Visualiza secção Pré-visualização em /datasets/{id}
2. **PreviewUI → DatasetsRouter:** GET /api/v1/datasets/{id}/preview
3. **DatasetsRouter → MariaDB:** SELECT visibility, file_path, preview_json FROM datasets
4. **MariaDB → DatasetsRouter:** visibility='publico', preview_json (ou NULL)
5. **DatasetsRouter → Storage:** [opt NULL] Abre storage/datasets/{uid}/{id}/{file}.csv
6. **DatasetsRouter → CsvDomain:** [opt NULL] build_preview(path) -> amostra JSON
7. **DatasetsRouter → MariaDB:** [opt NULL] UPDATE datasets SET preview_json=?
8. **DatasetsRouter → PreviewUI:** 200 OK { columns[], rows[][], total_rows, truncated }
9. **PreviewUI → Visitante:** Renderiza gráfico SVG multi-canal e tabela truncada

## Regras e Exceções
- Dataset privado sem acesso aprovado -> 403 Forbidden (mostra caixa de acesso restrito).

## Código PlantUML
```plantuml
@startuml V3_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title V3 — Pré-visualizar Dados do Dataset (Visitante)

actor "Visitante" as Visitante
participant "PreviewUI\n<<PreviewChart>>" as PreviewUI
participant "DatasetsRouter\n<</api/v1/datasets>>" as DatasetsRouter
participant "CsvDomain\n<<build_preview>>" as CsvDomain
participant "Storage\n<<storage/datasets>>" as Storage
participant "MariaDB\n<<datasets>>" as MariaDB

activate Visitante
Visitante -> PreviewUI : 1. Visualiza secção Pré-visualização em /datasets/{id}
activate PreviewUI
PreviewUI -> DatasetsRouter : 2. GET /api/v1/datasets/{id}/preview
activate DatasetsRouter
DatasetsRouter -> MariaDB : 3. SELECT visibility, file_path, preview_json FROM datasets
activate MariaDB
MariaDB --> DatasetsRouter : 4. visibility='publico', preview_json (ou NULL)
deactivate MariaDB
DatasetsRouter -> Storage : 5. [opt NULL] Abre storage/datasets/{uid}/{id}/{file}.csv
activate Storage
DatasetsRouter -> CsvDomain : 6. [opt NULL] build_preview(path) -> amostra JSON
activate CsvDomain
DatasetsRouter -> MariaDB : 7. [opt NULL] UPDATE datasets SET preview_json=?
activate MariaDB
DatasetsRouter --> PreviewUI : 8. 200 OK { columns[], rows[][], total_rows, truncated }
deactivate DatasetsRouter
PreviewUI --> Visitante : 9. Renderiza gráfico SVG multi-canal e tabela truncada
deactivate PreviewUI
deactivate MariaDB
deactivate CsvDomain
deactivate Storage
deactivate Visitante

note over Visitante, MariaDB: Dataset privado sem acesso aprovado -> 403 Forbidden (mostra caixa de acesso restrito).
@enduml
```
