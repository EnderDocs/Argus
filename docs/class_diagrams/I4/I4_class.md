# I4 — Reportar Problema (Diagrama de Classes)

> **Ator:** Investigador  
> **Resumo:** Denúncia de dataset (ficheiro corrompido, metadados incorretos, dados falsos, privacidade) encaminhada para a fila de moderação.

## Ficheiros
- **Visualização vetorial (SVG):** [I4_class.svg](./I4_class.svg)
- **PlantUML:** [I4_class.puml](./I4_class.puml)
- **Draw.io:** [I4_class.drawio](./I4_class.drawio)

![Diagrama de Classes I4](./I4_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `ModerationRouter` | `<<Router>>` | 0 | 1 |
| `Report` | `<<Model>>` | 7 | 0 |
| `AuditService` | `<<Service>>` | 0 | 1 |

## Código PlantUML
```plantuml
@startuml I4_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title I4 — Reportar Problema · Diagrama de Classes (Investigador)

class ModerationRouter <<Router>> {
  +create_report(request, payload)
}
class Report <<Model>> {
  +report_id: int
  +reporter_id: int
  +dataset_id: int
  +target_user_id: int
  +category: ENUM
  +description: str
  +status: ENUM
}
class AuditService <<Service>> {
  +log_action(actor, action, details)
}

ModerationRouter --> Report : cria denúncia
ModerationRouter --> AuditService : audita
@enduml
```
