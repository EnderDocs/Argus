# M1 — Validar Certificação (Diagrama de Classes)

> **Ator:** Moderador  
> **Resumo:** Análise de pedido de certificação e evidência física, aprovando ou rejeitando com nota obrigatória e auditoria.

## Ficheiros
- **Visualização vetorial (SVG):** [M1_class.svg](./M1_class.svg)
- **PlantUML:** [M1_class.puml](./M1_class.puml)
- **Draw.io:** [M1_class.drawio](./M1_class.drawio)

![Diagrama de Classes M1](./M1_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `ModerationRouter` | `<<Router>>` | 0 | 3 |
| `Certification` | `<<Model>>` | 6 | 0 |
| `AuditService` | `<<Service>>` | 0 | 1 |

## Código PlantUML
```plantuml
@startuml M1_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title M1 — Validar Certificação · Diagrama de Classes (Moderador)

class ModerationRouter <<Router>> {
  +list_certifications(request, include_decided)
  +certification_evidence(request, cert_id)
  +decide_certification(request, cert_id, payload)
}
class Certification <<Model>> {
  +cert_id: int
  +dataset_id: int
  +status: ENUM
  +evidence_path: str
  +decided_by: int
  +decision_note: str
}
class AuditService <<Service>> {
  +log_action(actor, action, details)
}

ModerationRouter --> Certification : decide atomicamente
ModerationRouter --> AuditService : audita
@enduml
```
