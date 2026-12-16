# M4 — Moderar Datasets Publicados e Reviews (Diagrama de Classes)

> **Ator:** Moderador  
> **Resumo:** Ocultar/repor reviews abusivas (RN-15, excluindo-as da média) e solicitar correções ao contribuidor por mensagem direta.

## Ficheiros
- **Visualização vetorial (SVG):** [M4_class.svg](./M4_class.svg)
- **PlantUML:** [M4_class.puml](./M4_class.puml)
- **Draw.io:** [M4_class.drawio](./M4_class.drawio)

![Diagrama de Classes M4](./M4_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `ModerationRouter` | `<<Router>>` | 0 | 2 |
| `Review` | `<<Model>>` | 4 | 0 |
| `Message` | `<<Model>>` | 3 | 0 |
| `AuditService` | `<<Service>>` | 0 | 1 |

## Código PlantUML
```plantuml
@startuml M4_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title M4 — Moderar Datasets Publicados e Reviews · Diagrama de Classes (Moderador)

class ModerationRouter <<Router>> {
  +moderate_review(request, review_id, payload)
  +send_message(request, payload)
}
class Review <<Model>> {
  +review_id: int
  +dataset_id: int
  +rating: int
  +hidden: bool
}
class Message <<Model>> {
  +message_id: int
  +dataset_id: int
  +body: str
}
class AuditService <<Service>> {
  +log_action(actor, action, details)
}

ModerationRouter --> Review : oculta/repõe
ModerationRouter --> Message : pede correções
ModerationRouter --> AuditService : audita
@enduml
```
