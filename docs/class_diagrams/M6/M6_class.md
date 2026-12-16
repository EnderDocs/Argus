# M6 — Moderar Mensagens (Diagrama de Classes)

> **Ator:** Moderador  
> **Resumo:** Supervisão de comunicações reportadas por comportamento abusivo e intervenção por mensagem direta ou sinalização (M8).

## Ficheiros
- **Visualização vetorial (SVG):** [M6_class.svg](./M6_class.svg)
- **PlantUML:** [M6_class.puml](./M6_class.puml)
- **Draw.io:** [M6_class.drawio](./M6_class.drawio)

![Diagrama de Classes M6](./M6_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `ModerationRouter` | `<<Router>>` | 0 | 3 |
| `Message` | `<<Model>>` | 4 | 0 |
| `Report` | `<<Model>>` | 3 | 0 |

## Código PlantUML
```plantuml
@startuml M6_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title M6 — Moderar Mensagens · Diagrama de Classes (Moderador)

class ModerationRouter <<Router>> {
  +conversations(request)
  +send_message(request, payload)
  +flag_user(request, user_id)
}
class Message <<Model>> {
  +message_id: int
  +sender_id: int
  +receiver_id: int
  +body: str
}
class Report <<Model>> {
  +report_id: int
  +category: 'comportamento'
  +target_user_id: int
}

ModerationRouter --> Message : comunica
ModerationRouter --> Report : atua
@enduml
```
