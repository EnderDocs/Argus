# C5 — Responder a Mensagem (Diagrama de Classes)

> **Ator:** Contribuidor  
> **Resumo:** Leitura de conversas diretas, marcação como lida e resposta na mesma thread (parent_id) com contexto opcional de dataset.

## Ficheiros
- **Visualização vetorial (SVG):** [C5_class.svg](./C5_class.svg)
- **PlantUML:** [C5_class.puml](./C5_class.puml)
- **Draw.io:** [C5_class.drawio](./C5_class.drawio)

![Diagrama de Classes C5](./C5_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `ModerationRouter` | `<<Router>>` | 0 | 3 |
| `Message` | `<<Model>>` | 7 | 0 |

## Código PlantUML
```plantuml
@startuml C5_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title C5 — Responder a Mensagem · Diagrama de Classes (Contribuidor)

class ModerationRouter <<Router>> {
  +conversations(request)
  +mark_message_read(request, message_id)
  +send_message(request, payload)
}
class Message <<Model>> {
  +message_id: int
  +sender_id: int
  +receiver_id: int
  +parent_id: int
  +dataset_id: int
  +body: str
  +read_at: datetime
}

ModerationRouter --> Message : lê/responde
Message --> Message : parent_id (thread)
@enduml
```
