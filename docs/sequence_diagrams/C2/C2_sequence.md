# C2 — Submeter Dataset Privado (Diagrama de Sequência)

> **Ator:** Contribuidor  
> **Resumo:** Wizard de 4 passos idêntico a C1 mas com visibility='privado' e preço >= 0€ (0€ gerido pelo Contribuidor; >0€ pelo Moderador).

## Ficheiros
- **Visualização vetorial (SVG):** [C2_sequence.svg](./C2_sequence.svg)
- **PlantUML:** [C2_sequence.puml](./C2_sequence.puml)
- **Draw.io:** [C2_sequence.drawio](./C2_sequence.drawio)

![Diagrama de Sequência C2](./C2_sequence.svg)

## Fluxo Detalhado
1. **Contribuidor → UploadUI:** Passo 1: seleciona visibility='privado' e define price >= 0,00 €
2. **Contribuidor → UploadUI:** Passo 2-3: mapeia sensores e carrega CSV
3. **UploadUI → DatasetsRouter:** POST /api/v1/datasets/upload (file)
4. **DatasetsRouter → CsvDomain:** validate_csv() -> calcula Q e preview_json
5. **DatasetsRouter → Storage:** Guarda CSV em staging com token único
6. **DatasetsRouter → UploadUI:** 200 OK { token, valid: true, quality, preview_json }
7. **Contribuidor → UploadUI:** Passo 4: confirma declaração e publica dataset privado
8. **UploadUI → DatasetsRouter:** POST /api/v1/datasets { visibility:'privado', price, upload_token }
9. **DatasetsRouter → MariaDB:** BEGIN -> INSERT datasets (CHECK price>=0) + sensors + tags -> COMMIT
10. **DatasetsRouter → Storage:** Move staging -> storage/datasets/{uid}/{id}/{file}.csv
11. **DatasetsRouter → UploadUI:** 200 OK { dataset_id, visibility:'privado', price }

## Regras e Exceções
- Preview fica restrito a utilizadores sem acesso aprovado. Nova versão (RN-03) apaga reviews e certificação.

## Código PlantUML
```plantuml
@startuml C2_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title C2 — Submeter Dataset Privado (Contribuidor)

actor "Contribuidor" as Contribuidor
participant "UploadUI\n<<Upload.tsx>>" as UploadUI
participant "DatasetsRouter\n<</api/v1/datasets>>" as DatasetsRouter
participant "CsvDomain\n<<validate_csv [SYS-1]>>" as CsvDomain
participant "Storage\n<<staging/datasets>>" as Storage
participant "MariaDB\n<<datasets/sensors/tags>>" as MariaDB

activate Contribuidor
Contribuidor -> UploadUI : 1. Passo 1: seleciona visibility='privado' e define price >= 0,00 €
activate UploadUI
Contribuidor -> UploadUI : 2. Passo 2-3: mapeia sensores e carrega CSV
UploadUI -> DatasetsRouter : 3. POST /api/v1/datasets/upload (file)
activate DatasetsRouter
DatasetsRouter -> CsvDomain : 4. validate_csv() -> calcula Q e preview_json
activate CsvDomain
DatasetsRouter -> Storage : 5. Guarda CSV em staging com token único
activate Storage
DatasetsRouter --> UploadUI : 6. 200 OK { token, valid: true, quality, preview_json }
deactivate DatasetsRouter
Contribuidor -> UploadUI : 7. Passo 4: confirma declaração e publica dataset privado
UploadUI -> DatasetsRouter : 8. POST /api/v1/datasets { visibility:'privado', price, upload_token }
activate DatasetsRouter
DatasetsRouter -> MariaDB : 9. BEGIN -> INSERT datasets (CHECK price>=0) + sensors + tags -> COMMIT
activate MariaDB
DatasetsRouter -> Storage : 10. Move staging -> storage/datasets/{uid}/{id}/{file}.csv
DatasetsRouter --> UploadUI : 11. 200 OK { dataset_id, visibility:'privado', price }
deactivate DatasetsRouter
deactivate MariaDB
deactivate Storage
deactivate CsvDomain
deactivate UploadUI
deactivate Contribuidor

note over Contribuidor, MariaDB: Preview fica restrito a utilizadores sem acesso aprovado. Nova versão (RN-03) apaga reviews e certificação.
@enduml
```
