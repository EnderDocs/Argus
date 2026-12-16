# C1 — Submeter Dataset Público (Diagrama de Sequência)

> **Ator:** Contribuidor  
> **Resumo:** Wizard de 4 passos (Informação, Sensores, Ficheiro CSV com SYS-1 e Nota Q em memória, Publicação) com preço bloqueado a 0€.

## Ficheiros
- **Visualização vetorial (SVG):** [C1_sequence.svg](./C1_sequence.svg)
- **PlantUML:** [C1_sequence.puml](./C1_sequence.puml)
- **Draw.io:** [C1_sequence.drawio](./C1_sequence.drawio)

![Diagrama de Sequência C1](./C1_sequence.svg)

## Fluxo Detalhado
1. **Contribuidor → UploadUI:** Passo 1-2: metadados (visibility='publico'), descrição>=100 e sensores
2. **Contribuidor → UploadUI:** Passo 3: carrega ficheiro .csv (<=50 MB)
3. **UploadUI → DatasetsRouter:** POST /api/v1/datasets/upload (multipart: file)
4. **DatasetsRouter → CsvDomain:** validate_csv(): UTF-8, vírgula, timestamp crescente -> Q + preview
5. **CsvDomain → DatasetsRouter:** ValidationReport { valid=true, quality, preview }
6. **DatasetsRouter → Storage:** Grava storage/staging/{uid}/{token}.csv
7. **DatasetsRouter → UploadUI:** 200 OK { token, quality, metrics, preview_json }
8. **Contribuidor → UploadUI:** Passo 4: marca declaração de integridade e clica Publicar
9. **UploadUI → DatasetsRouter:** POST /api/v1/datasets { upload_token, metadados, sensors[], tags[] }
10. **DatasetsRouter → MariaDB:** BEGIN -> INSERT datasets + sensors + tags -> COMMIT
11. **DatasetsRouter → Storage:** Move staging -> storage/datasets/{uid}/{id}/{file}.csv
12. **DatasetsRouter → UploadUI:** 200 OK { dataset_id } -> redireciona para /datasets/{id}

## Regras e Exceções
- CSV inválido devolve linha e coluna do erro (RN-04, RN-05). Nota Q não persiste na BD.

## Código PlantUML
```plantuml
@startuml C1_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title C1 — Submeter Dataset Público (Contribuidor)

actor "Contribuidor" as Contribuidor
participant "UploadUI\n<<Upload.tsx>>" as UploadUI
participant "DatasetsRouter\n<</api/v1/datasets>>" as DatasetsRouter
participant "CsvDomain\n<<validate_csv [SYS-1]>>" as CsvDomain
participant "Storage\n<<staging/datasets>>" as Storage
participant "MariaDB\n<<datasets/sensors/tags>>" as MariaDB

activate Contribuidor
Contribuidor -> UploadUI : 1. Passo 1-2: metadados (visibility='publico'), descrição>=100 e sensores
activate UploadUI
Contribuidor -> UploadUI : 2. Passo 3: carrega ficheiro .csv (<=50 MB)
UploadUI -> DatasetsRouter : 3. POST /api/v1/datasets/upload (multipart: file)
activate DatasetsRouter
DatasetsRouter -> CsvDomain : 4. validate_csv(): UTF-8, vírgula, timestamp crescente -> Q + preview
activate CsvDomain
CsvDomain --> DatasetsRouter : 5. ValidationReport { valid=true, quality, preview }
deactivate CsvDomain
DatasetsRouter -> Storage : 6. Grava storage/staging/{uid}/{token}.csv
activate Storage
DatasetsRouter --> UploadUI : 7. 200 OK { token, quality, metrics, preview_json }
deactivate DatasetsRouter
Contribuidor -> UploadUI : 8. Passo 4: marca declaração de integridade e clica Publicar
UploadUI -> DatasetsRouter : 9. POST /api/v1/datasets { upload_token, metadados, sensors[], tags[] }
activate DatasetsRouter
DatasetsRouter -> MariaDB : 10. BEGIN -> INSERT datasets + sensors + tags -> COMMIT
activate MariaDB
DatasetsRouter -> Storage : 11. Move staging -> storage/datasets/{uid}/{id}/{file}.csv
DatasetsRouter --> UploadUI : 12. 200 OK { dataset_id } -> redireciona para /datasets/{id}
deactivate DatasetsRouter
deactivate MariaDB
deactivate Storage
deactivate UploadUI
deactivate Contribuidor

note over Contribuidor, MariaDB: CSV inválido devolve linha e coluna do erro (RN-04, RN-05). Nota Q não persiste na BD.
@enduml
```
