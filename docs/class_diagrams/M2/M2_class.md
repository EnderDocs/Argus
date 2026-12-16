# M2 — Validar Comprovativo de Pagamento (Diagrama de Classes)

> **Ator:** Moderador  
> **Resumo:** Validação de comprovativos de datasets pagos com transação atómica SYS-3 (SELECT FOR UPDATE), nota obrigatória e acesso vitalício.

## Ficheiros
- **Visualização vetorial (SVG):** [M2_class.svg](./M2_class.svg)
- **PlantUML:** [M2_class.puml](./M2_class.puml)
- **Draw.io:** [M2_class.drawio](./M2_class.drawio)

![Diagrama de Classes M2](./M2_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `AccessRouter` | `<<Router>>` | 0 | 3 |
| `DatasetAccess` | `<<Model>>` | 5 | 0 |
| `AuditService` | `<<Service>>` | 0 | 1 |

## Código PlantUML
```plantuml
@startuml M2_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title M2 — Validar Comprovativo de Pagamento · Diagrama de Classes (Moderador)

class AccessRouter <<Router>> {
  +pending_access(request, include_decided)
  +access_proof(request, access_id)
  +decide_access(request, access_id, payload)
}
class DatasetAccess <<Model>> {
  +access_id: int
  +status: ENUM
  +proof_path: str
  +decided_by: int
  +decision_note: str
}
class AuditService <<Service>> {
  +log_action(actor, action, details)
}

AccessRouter --> DatasetAccess : SYS-3 atómico
AccessRouter --> AuditService : audita
@enduml
```
