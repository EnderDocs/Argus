# I5 — Enviar Mensagem a Outro Utilizador (Diagrama de Classes)

> **Ator:** Investigador  
> **Resumo:** Comunicação direta user-to-user onde o dataset é apenas contexto opcional que pode mudar na mesma conversa (RN-23).

## Ficheiros
- **Visualização vetorial (SVG):** [I5_class.svg](./I5_class.svg)
- **PlantUML:** [I5_class.puml](./I5_class.puml)
- **Draw.io:** [I5_class.drawio](./I5_class.drawio)

![Diagrama de Classes I5](./I5_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `ModerationRouter` | `<<Router>>` | 0 | 3 |
| `UsersRouter` | `<<Router>>` | 0 | 1 |
| `Message` | `<<Model>>` | 7 | 0 |
| `User` | `<<Model>>` | 2 | 0 |

## Código PlantUML
```plantuml
@startuml I5_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title I5 — Enviar Mensagem a Outro Utilizador · Diagrama de Classes (Investigador)

class ModerationRouter <<Router>> {
  +conversations(request)
  +send_message(request, payload)
  +mark_message_read(request, message_id)
}
class UsersRouter <<Router>> {
  +user_directory(request, q)
}
class Message <<Model>> {
  +message_id: int
  +sender_id: int
  +receiver_id: int
  +dataset_id: int
  +parent_id: int
  +body: str
  +read_at: datetime
}
class User <<Model>> {
  +user_id: int
  +nome: str
}

ModerationRouter --> Message : cria/lista
UsersRouter --> User : pesquisa destinatário
Message --> User : sender/receiver
@enduml
```
