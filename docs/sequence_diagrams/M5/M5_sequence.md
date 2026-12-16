# M5 — Moderar Transações de Acesso (Diagrama de Sequência)

> **Ator:** Moderador  
> **Resumo:** Supervisão do histórico de pedidos e concessões de acesso pago (em validação, aprovados e rejeitados).

## Ficheiros
- **Visualização vetorial (SVG):** [M5_sequence.svg](./M5_sequence.svg)
- **PlantUML:** [M5_sequence.puml](./M5_sequence.puml)
- **Draw.io:** [M5_sequence.drawio](./M5_sequence.drawio)

![Diagrama de Sequência M5](./M5_sequence.svg)

## Fluxo Detalhado
1. **Moderador → PaymentsUI:** Navega entre separadores Em validação / Aprovados / Rejeitados
2. **PaymentsUI → AccessRouter:** GET /api/v1/access/pending?include_decided=true
3. **AccessRouter → MariaDB:** SELECT da.*, d.name, d.price, u.nome FROM dataset_access WHERE price>0
4. **MariaDB → AccessRouter:** Lista completa de transações de acesso pago
5. **AccessRouter → PaymentsUI:** 200 OK [ transações com proof_path e decision_note ]
6. **PaymentsUI → Moderador:** Apresenta detalhes, comprovativos e notas de quem validou

## Regras e Exceções
- Permite auditoria completa de quem autorizou cada acesso vitalício.

## Código PlantUML
```plantuml
@startuml M5_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title M5 — Moderar Transações de Acesso (Moderador)

actor "Moderador" as Moderador
participant "PaymentsUI\n<<PaymentsPage>>" as PaymentsUI
participant "AccessRouter\n<</api/v1/access>>" as AccessRouter
participant "MariaDB\n<<dataset_access/datasets/users>>" as MariaDB

activate Moderador
Moderador -> PaymentsUI : 1. Navega entre separadores Em validação / Aprovados / Rejeitados
activate PaymentsUI
PaymentsUI -> AccessRouter : 2. GET /api/v1/access/pending?include_decided=true
activate AccessRouter
AccessRouter -> MariaDB : 3. SELECT da.*, d.name, d.price, u.nome FROM dataset_access WHERE price>0
activate MariaDB
MariaDB --> AccessRouter : 4. Lista completa de transações de acesso pago
deactivate MariaDB
AccessRouter --> PaymentsUI : 5. 200 OK [ transações com proof_path e decision_note ]
deactivate AccessRouter
PaymentsUI --> Moderador : 6. Apresenta detalhes, comprovativos e notas de quem validou
deactivate PaymentsUI
deactivate Moderador

note over Moderador, MariaDB: Permite auditoria completa de quem autorizou cada acesso vitalício.
@enduml
```
