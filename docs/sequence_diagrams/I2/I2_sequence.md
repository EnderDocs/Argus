# I2 — Comprar / Pedir Acesso a Dataset Privado (Diagrama de Sequência)

> **Ator:** Investigador  
> **Resumo:** Submissão de pedido de acesso a dataset privado gratuito (pendente -> Contribuidor) ou pago (com comprovativo <=2MB -> em_validacao -> Moderador).

## Ficheiros
- **Visualização vetorial (SVG):** [I2_sequence.svg](./I2_sequence.svg)
- **PlantUML:** [I2_sequence.puml](./I2_sequence.puml)
- **Draw.io:** [I2_sequence.drawio](./I2_sequence.drawio)

![Diagrama de Sequência I2](./I2_sequence.svg)

## Fluxo Detalhado
1. **Investigador → DetailUI:** Preenche justificação (+ comprovativo PDF/PNG/JPG se price>0€)
2. **DetailUI → AccessRouter:** POST /api/v1/access/datasets/{id} (multipart/form-data)
3. **AccessRouter → ProofValidator:** [extend price>0] Valida extensão, magic bytes e tamanho <=2MB
4. **AccessRouter → MariaDB:** BEGIN -> SELECT dataset FOR UPDATE + verifica pedido ativo (RN-10)
5. **AccessRouter → MariaDB:** INSERT/UPDATE dataset_access (status='pendente'|'em_validacao')
6. **AccessRouter → Storage:** [opt pago] Grava storage/payments/{uid}/{access_id}_{hex}.{ext}
7. **AccessRouter → MariaDB:** COMMIT + Audit log_action('acesso_pedido')
8. **AccessRouter → DetailUI:** 200 OK { access_id, status }
9. **DetailUI → Investigador:** Confirma submissão do pedido de acesso

## Regras e Exceções
- Trigger trg_access_only_private rejeita públicos. Duplicado ativo -> 409 Conflict. RN-11: máx 2MB.

## Código PlantUML
```plantuml
@startuml I2_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title I2 — Comprar / Pedir Acesso a Dataset Privado (Investigador)

actor "Investigador" as Investigador
participant "DetailUI\n<<React SPA>>" as DetailUI
participant "AccessRouter\n<</api/v1/access>>" as AccessRouter
participant "ProofValidator\n<<validate_proof>>" as ProofValidator
participant "MariaDB\n<<dataset_access+TRG>>" as MariaDB
participant "Storage\n<<storage/payments>>" as Storage

activate Investigador
Investigador -> DetailUI : 1. Preenche justificação (+ comprovativo PDF/PNG/JPG se price>0€)
activate DetailUI
DetailUI -> AccessRouter : 2. POST /api/v1/access/datasets/{id} (multipart/form-data)
activate AccessRouter
AccessRouter -> ProofValidator : 3. [extend price>0] Valida extensão, magic bytes e tamanho <=2MB
activate ProofValidator
AccessRouter -> MariaDB : 4. BEGIN -> SELECT dataset FOR UPDATE + verifica pedido ativo (RN-10)
activate MariaDB
AccessRouter -> MariaDB : 5. INSERT/UPDATE dataset_access (status='pendente'|'em_validacao')
AccessRouter -> Storage : 6. [opt pago] Grava storage/payments/{uid}/{access_id}_{hex}.{ext}
activate Storage
AccessRouter -> MariaDB : 7. COMMIT + Audit log_action('acesso_pedido')
AccessRouter --> DetailUI : 8. 200 OK { access_id, status }
deactivate AccessRouter
DetailUI --> Investigador : 9. Confirma submissão do pedido de acesso
deactivate DetailUI
deactivate Storage
deactivate MariaDB
deactivate ProofValidator
deactivate Investigador

note over Investigador, Storage: Trigger trg_access_only_private rejeita públicos. Duplicado ativo -> 409 Conflict. RN-11: máx 2MB.
@enduml
```
