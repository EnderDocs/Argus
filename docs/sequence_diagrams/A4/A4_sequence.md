# A4 — Consultar Painel Global de Analytics (Diagrama de Sequência)

> **Ator:** Administrador  
> **Resumo:** Consulta de KPIs globais (vw_admin_dashboard, vw_role_distribution, vw_monthly_downloads) e utilização real de armazenamento em storage/.

## Ficheiros
- **Visualização vetorial (SVG):** [A4_sequence.svg](./A4_sequence.svg)
- **PlantUML:** [A4_sequence.puml](./A4_sequence.puml)
- **Draw.io:** [A4_sequence.drawio](./A4_sequence.drawio)

![Diagrama de Sequência A4](./A4_sequence.svg)

## Fluxo Detalhado
1. **Administrador → AdminUI:** Acede a /admin
2. **AdminUI → AnalyticsRouter:** GET /api/v1/analytics/admin
3. **AnalyticsRouter → MariaDB:** SELECT vw_admin_dashboard, vw_role_distribution, vw_monthly_downloads
4. **MariaDB → AnalyticsRouter:** Métricas globais agregadas e série mensal real
5. **AnalyticsRouter → Storage:** Calcula tamanho real de storage/ (_storage_bytes)
6. **AnalyticsRouter → AdminUI:** 200 OK { KPIs, storage_bytes, roles[], monthly_downloads[] }
7. **AdminUI → Administrador:** Exibe KPIs, gráfico mensal real (ou 'Sem dados') e distribuição de roles

## Regras e Exceções
- Aula 11 BI: nunca fabrica dados sintéticos; quando sem registos mostra 'Sem dados'.

## Código PlantUML
```plantuml
@startuml A4_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title A4 — Consultar Painel Global de Analytics (Administrador)

actor "Administrador" as Administrador
participant "AdminUI\n<<AdminPage>>" as AdminUI
participant "AnalyticsRouter\n<</api/v1/analytics>>" as AnalyticsRouter
participant "MariaDB\n<<vw_admin_dashboard/views>>" as MariaDB
participant "Storage\n<<storage/>>" as Storage

activate Administrador
Administrador -> AdminUI : 1. Acede a /admin
activate AdminUI
AdminUI -> AnalyticsRouter : 2. GET /api/v1/analytics/admin
activate AnalyticsRouter
AnalyticsRouter -> MariaDB : 3. SELECT vw_admin_dashboard, vw_role_distribution, vw_monthly_downloads
activate MariaDB
MariaDB --> AnalyticsRouter : 4. Métricas globais agregadas e série mensal real
deactivate MariaDB
AnalyticsRouter -> Storage : 5. Calcula tamanho real de storage/ (_storage_bytes)
activate Storage
AnalyticsRouter --> AdminUI : 6. 200 OK { KPIs, storage_bytes, roles[], monthly_downloads[] }
deactivate AnalyticsRouter
AdminUI --> Administrador : 7. Exibe KPIs, gráfico mensal real (ou 'Sem dados') e distribuição de roles
deactivate AdminUI
deactivate Storage
deactivate Administrador

note over Administrador, Storage: Aula 11 BI: nunca fabrica dados sintéticos; quando sem registos mostra 'Sem dados'.
@enduml
```
