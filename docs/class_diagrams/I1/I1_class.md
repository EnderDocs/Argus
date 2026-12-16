# I1 — Download Dataset (Diagrama de Classes)

> **Ator:** Investigador  
> **Resumo:** Download autenticado de CSV com verificação de permissão (SYS-2), registo na tabela downloads (RN-14) e auditoria.

## Ficheiros
- **Visualização vetorial (SVG):** [I1_class.svg](./I1_class.svg)
- **PlantUML:** [I1_class.puml](./I1_class.puml)
- **Draw.io:** [I1_class.drawio](./I1_class.drawio)

![Diagrama de Classes I1](./I1_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `AccessRouter` | `<<Router>>` | 0 | 3 |
| `Dataset` | `<<Model>>` | 4 | 0 |
| `DatasetAccess` | `<<Model>>` | 2 | 0 |
| `Download` | `<<Model>>` | 4 | 0 |
| `AuditService` | `<<Service>>` | 0 | 1 |

## Código PlantUML
```plantuml
@startuml I1_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title I1 — Download Dataset · Diagrama de Classes (Investigador)

class AccessRouter <<Router>> {
  +download_dataset(request, dataset_id)
  +dataset_file(request, dataset_id)
  -_authorized_dataset(request, dataset_id)
}
class Dataset <<Model>> {
  +dataset_id: int
  +visibility: str
  +status: str
  +file_path: str
}
class DatasetAccess <<Model>> {
  +access_id: int
  +status: str
}
class Download <<Model>> {
  +download_id: int
  +dataset_id: int
  +user_id: int
  +downloaded_at: datetime
}
class AuditService <<Service>> {
  +log_action(actor, action, details)
}

AccessRouter --> Dataset : verifica visibilidade
AccessRouter --> DatasetAccess : verifica acesso
AccessRouter --> Download : regista evento
AccessRouter --> AuditService : audita
@enduml
```
