# M7 — Consultar Métricas da Plataforma (Diagrama de Sequência)

> **Ator:** Moderador  
> **Resumo:** Acesso em modo de leitura ao painel global de métricas (vw_admin_dashboard, vw_role_distribution, vw_monthly_downloads).

## Ficheiros
- **Visualização vetorial (SVG):** [M7_sequence.svg](./M7_sequence.svg)
- **PlantUML:** [M7_sequence.puml](./M7_sequence.puml)
- **Draw.io:** [M7_sequence.drawio](./M7_sequence.drawio)

![Diagrama de Sequência M7](./M7_sequence.svg)

## Fluxo Detalhado
1. **Moderador → AdminUI:** Clica 'Visão geral' (/admin)
2. **AdminUI → AnalyticsRouter:** GET /api/v1/analytics/admin
3. **AnalyticsRouter → MariaDB:** Verifica user.has_role('admin', 'moderador')
4. **AnalyticsRouter → MariaDB:** SELECT * FROM vw_admin_dashboard, vw_role_distribution, vw_monthly_downloads
5. **MariaDB → AnalyticsRouter:** Métricas globais agregadas
6. **AnalyticsRouter → AdminUI:** 200 OK { KPIs, roles[], monthly_downloads[] }
7. **AdminUI → Moderador:** Exibe métricas em modo leitura + atalhos para filas de moderação

## Regras e Exceções
- Moderador não vê nem pode executar ações administrativas (gestão de users, roles, tags ou audit log).

## Código PlantUML
```plantuml
@startuml M7_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title M7 — Consultar Métricas da Plataforma (Moderador)

actor "Moderador" as Moderador
participant "AdminUI\n<<AdminPage (leitura)>>" as AdminUI
participant "AnalyticsRouter\n<</api/v1/analytics>>" as AnalyticsRouter
participant "MariaDB\n<<vw_admin_dashboard/views>>" as MariaDB

activate Moderador
Moderador -> AdminUI : 1. Clica 'Visão geral' (/admin)
activate AdminUI
AdminUI -> AnalyticsRouter : 2. GET /api/v1/analytics/admin
activate AnalyticsRouter
AnalyticsRouter -> MariaDB : 3. Verifica user.has_role('admin', 'moderador')
activate MariaDB
AnalyticsRouter -> MariaDB : 4. SELECT * FROM vw_admin_dashboard, vw_role_distribution, vw_monthly_downloads
MariaDB --> AnalyticsRouter : 5. Métricas globais agregadas
deactivate MariaDB
AnalyticsRouter --> AdminUI : 6. 200 OK { KPIs, roles[], monthly_downloads[] }
deactivate AnalyticsRouter
AdminUI --> Moderador : 7. Exibe métricas em modo leitura + atalhos para filas de moderação
deactivate AdminUI
deactivate Moderador

note over Moderador, MariaDB: Moderador não vê nem pode executar ações administrativas (gestão de users, roles, tags ou audit log).
@enduml
```
