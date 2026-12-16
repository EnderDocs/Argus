# I2 — Comprar / Pedir Acesso a Dataset Privado (Diagrama de Classes)

> **Ator:** Investigador  
> **Resumo:** Submissão de pedido de acesso a dataset privado gratuito (pendente -> Contribuidor) ou pago (com comprovativo <=2MB -> em_validacao -> Moderador).

## Ficheiros
- **Visualização vetorial (SVG):** [I2_class.svg](./I2_class.svg)
- **PlantUML:** [I2_class.puml](./I2_class.puml)
- **Draw.io:** [I2_class.drawio](./I2_class.drawio)

![Diagrama de Classes I2](./I2_class.svg)

## Classes Envolvidas

| Classe | Estereótipo | Atributos | Métodos |
|---|---|---:|---:|
| `AccessRouter` | `<<Router>>` | 0 | 2 |
| `ProofValidator` | `<<Domain>>` | 0 | 1 |
| `Dataset` | `<<Model>>` | 3 | 0 |
| `DatasetAccess` | `<<Model>>` | 5 | 0 |

## Código PlantUML
```plantuml
@startuml I2_class
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam classAttributeIconSize 0
title I2 — Comprar / Pedir Acesso a Dataset Privado · Diagrama de Classes (Investigador)

class AccessRouter <<Router>> {
  +request_access(request, dataset_id, justification, proof)
  +my_access_requests(request)
}
class ProofValidator <<Domain>> {
  +validate_proof(file: UploadedFile): tuple
}
class Dataset <<Model>> {
  +dataset_id: int
  +visibility: str
  +price: Decimal
}
class DatasetAccess <<Model>> {
  +access_id: int
  +status: ENUM
  +justification: str
  +proof_path: str
  +requested_at: datetime
}

AccessRouter --> ProofValidator : valida comprovativo
AccessRouter --> Dataset : verifica privado/preço
AccessRouter --> DatasetAccess : cria/reutiliza
@enduml
```
