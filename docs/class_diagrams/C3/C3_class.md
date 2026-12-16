# C3 — Solicitar Certificação do Dataset (Diagrama de Classes)

> **Ator:** Contribuidor  
> **Resumo:** Submissão de pedido de certificação anti-IA com descrição do robô, ambiente e evidência física/calibração (<=10MB).

## Ficheiros
- **Visualização vetorial (SVG):** [C3_class.svg](./C3_class.svg)
- **PlantUML:** [C3_class.puml](./C3_class.puml)
- **Draw.io:** [C3_class.drawio](./C3_class.drawio)

![Diagrama de Classes C3](./C3_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `ModerationRouter` | `<<Router>>` | 0 | 1 |
| `Dataset` | `<<Model>>` | 3 | 0 |
| `Certification` | `<<Model>>` | 7 | 0 |
| `AuditService` | `<<Service>>` | 0 | 1 |

## Código PlantUML
```plantuml
@startuml C3_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title C3 — Solicitar Certificação do Dataset · Diagrama de Classes (Contribuidor)

class ModerationRouter <<Router>> {
  +request_certification(request, dataset_id, robot_desc, env_desc, evidence)
}
class Dataset <<Model>> {
  +dataset_id: int
  +owner_id: int
  +status: str
}
class Certification <<Model>> {
  +cert_id: int
  +dataset_id: int
  +status: ENUM
  +robot_desc: str
  +env_desc: str
  +evidence_path: str
  +pending_dataset_id: int
}
class AuditService <<Service>> {
  +log_action(actor, action, details)
}

ModerationRouter --> Dataset : valida owner/publicado
ModerationRouter --> Certification : cria pendente
ModerationRouter --> AuditService : audita
@enduml
```
