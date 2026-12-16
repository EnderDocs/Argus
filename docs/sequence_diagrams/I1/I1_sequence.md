# I1 — Download Dataset (Diagrama de Sequência)

> **Ator:** Investigador  
> **Resumo:** Download autenticado de CSV com verificação de permissão (SYS-2), registo na tabela downloads (RN-14) e auditoria.

## Ficheiros
- **Visualização vetorial (SVG):** [I1_sequence.svg](./I1_sequence.svg)
- **PlantUML:** [I1_sequence.puml](./I1_sequence.puml)
- **Draw.io:** [I1_sequence.drawio](./I1_sequence.drawio)

![Diagrama de Sequência I1](./I1_sequence.svg)

## Fluxo Detalhado
1. **Investigador → DetailUI:** Clica 'Descarregar CSV' em /datasets/{id}
2. **DetailUI → AccessRouter:** GET /api/v1/access/datasets/{id}/download
3. **AccessRouter → MariaDB:** [SYS-2] Verifica role='investigador', publicado e acesso privado
4. **MariaDB → AccessRouter:** Autorizado (público, owner ou dataset_access='aprovado')
5. **AccessRouter → DetailUI:** 200 OK { filename, download_url }
6. **DetailUI → AccessRouter:** GET /api/v1/access/datasets/{id}/file
7. **AccessRouter → MariaDB:** BEGIN -> INSERT INTO downloads (dataset_id, user_id) -> COMMIT
8. **AccessRouter → Audit:** log_action(email, 'dataset_download', dataset_id)
9. **AccessRouter → Storage:** Abre ficheiro CSV (FileResponse attachment)
10. **AccessRouter → Investigador:** 200 OK stream .csv (X-Content-Type-Options: nosniff)

## Regras e Exceções
- RN-01: requer sessão. Privado sem acesso -> 403 Forbidden. RN-14: cada download cria linha em downloads.

## Código PlantUML
```plantuml
@startuml I1_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title I1 — Download Dataset (Investigador)

actor "Investigador" as Investigador
participant "DetailUI\n<<React SPA>>" as DetailUI
participant "AccessRouter\n<</api/v1/access>>" as AccessRouter
participant "MariaDB\n<<datasets/access/downloads>>" as MariaDB
participant "Storage\n<<storage/datasets>>" as Storage
participant "Audit\n<<YYYY_MM_DD.log>>" as Audit

activate Investigador
Investigador -> DetailUI : 1. Clica 'Descarregar CSV' em /datasets/{id}
activate DetailUI
DetailUI -> AccessRouter : 2. GET /api/v1/access/datasets/{id}/download
activate AccessRouter
AccessRouter -> MariaDB : 3. [SYS-2] Verifica role='investigador', publicado e acesso privado
activate MariaDB
MariaDB --> AccessRouter : 4. Autorizado (público, owner ou dataset_access='aprovado')
deactivate MariaDB
AccessRouter --> DetailUI : 5. 200 OK { filename, download_url }
deactivate AccessRouter
DetailUI -> AccessRouter : 6. GET /api/v1/access/datasets/{id}/file
activate AccessRouter
AccessRouter -> MariaDB : 7. BEGIN -> INSERT INTO downloads (dataset_id, user_id) -> COMMIT
activate MariaDB
AccessRouter -> Audit : 8. log_action(email, 'dataset_download', dataset_id)
activate Audit
AccessRouter -> Storage : 9. Abre ficheiro CSV (FileResponse attachment)
activate Storage
AccessRouter --> Investigador : 10. 200 OK stream .csv (X-Content-Type-Options: nosniff)
deactivate AccessRouter
deactivate Storage
deactivate Audit
deactivate MariaDB
deactivate DetailUI
deactivate Investigador

note over Investigador, Audit: RN-01: requer sessão. Privado sem acesso -> 403 Forbidden. RN-14: cada download cria linha em downloads.
@enduml
```
