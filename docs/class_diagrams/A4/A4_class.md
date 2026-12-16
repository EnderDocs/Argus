# A4 — Consultar Painel Global de Analytics (Diagrama de Classes)

> **Ator:** Administrador  
> **Resumo:** Consulta de KPIs globais (vw_admin_dashboard, vw_role_distribution, vw_monthly_downloads) e utilização real de armazenamento em storage/.

## Ficheiros
- **Visualização vetorial (SVG):** [A4_class.svg](./A4_class.svg)
- **PlantUML:** [A4_class.puml](./A4_class.puml)
- **Draw.io:** [A4_class.drawio](./A4_class.drawio)

![Diagrama de Classes A4](./A4_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `AnalyticsRouter` | `<<Router>>` | 0 | 2 |
| `AdminDashboard` | `<<SQL View>>` | 5 | 0 |
| `RoleDistribution` | `<<SQL View>>` | 2 | 0 |
| `MonthlyDownloads` | `<<SQL View>>` | 2 | 0 |

## Código PlantUML
```plantuml
@startuml A4_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title A4 — Consultar Painel Global de Analytics · Diagrama de Classes (Administrador)

class AnalyticsRouter <<Router>> {
  +admin_dashboard(request)
  -_storage_bytes(): int
}
class AdminDashboard <<SQL View>> {
  +total_users: int
  +published_datasets: int
  +total_downloads: int
  +open_reports: int
  +pending_certifications: int
}
class RoleDistribution <<SQL View>> {
  +role: str
  +total: int
}
class MonthlyDownloads <<SQL View>> {
  +year_month: str
  +total_downloads: int
}

AnalyticsRouter --> AdminDashboard : lê KPIs
AnalyticsRouter --> RoleDistribution : lê atribuições
AnalyticsRouter --> MonthlyDownloads : lê série mensal
@enduml
```
