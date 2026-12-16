# M3 — Atuar sobre Reports e Denúncias (Diagrama de Classes)

> **Ator:** Moderador  
> **Resumo:** Análise e resolução de denúncias, com extensão condicional SYS-4 (despublicar dataset -> status='escondido' sem apagar).

## Ficheiros
- **Visualização vetorial (SVG):** [M3_class.svg](./M3_class.svg)
- **PlantUML:** [M3_class.puml](./M3_class.puml)
- **Draw.io:** [M3_class.drawio](./M3_class.drawio)

![Diagrama de Classes M3](./M3_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `ModerationRouter` | `<<Router>>` | 0 | 3 |
| `Report` | `<<Model>>` | 4 | 0 |
| `Dataset` | `<<Model>>` | 2 | 0 |
| `AuditService` | `<<Service>>` | 0 | 1 |

## Código PlantUML
```plantuml
@startuml M3_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title M3 — Atuar sobre Reports e Denúncias · Diagrama de Classes (Moderador)

class ModerationRouter <<Router>> {
  +list_reports(request, include_closed)
  +mark_report_in_review(request, report_id)
  +decide_report(request, report_id, payload)
}
class Report <<Model>> {
  +report_id: int
  +status: ENUM
  +resolved_by: int
  +resolution_note: str
}
class Dataset <<Model>> {
  +dataset_id: int
  +status: ENUM
}
class AuditService <<Service>> {
  +log_action(actor, action, details)
}

ModerationRouter --> Report : resolve/rejeita
ModerationRouter --> Dataset : esconde (SYS-4)
ModerationRouter --> AuditService : audita
@enduml
```
