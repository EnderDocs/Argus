# M7 — Consultar Métricas da Plataforma (Diagrama de Classes)

> **Ator:** Moderador  
> **Resumo:** Acesso em modo de leitura ao painel global de métricas (vw_admin_dashboard, vw_role_distribution, vw_monthly_downloads).

## Ficheiros
- **Visualização vetorial (SVG):** [M7_class.svg](./M7_class.svg)
- **PlantUML:** [M7_class.puml](./M7_class.puml)
- **Draw.io:** [M7_class.drawio](./M7_class.drawio)

![Diagrama de Classes M7](./M7_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `AnalyticsRouter` | `<<Router>>` | 0 | 1 |
| `AdminDashboard` | `<<SQL View>>` | 5 | 0 |
| `RoleDistribution` | `<<SQL View>>` | 2 | 0 |
| `MonthlyDownloads` | `<<SQL View>>` | 2 | 0 |

## Código PlantUML
```plantuml
@startuml M7_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title M7 — Consultar Métricas da Plataforma · Diagrama de Classes (Moderador)

class AnalyticsRouter <<Router>> {
  +admin_dashboard(request)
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

AnalyticsRouter --> AdminDashboard : leitura
AnalyticsRouter --> RoleDistribution : leitura
AnalyticsRouter --> MonthlyDownloads : leitura
@enduml
```
