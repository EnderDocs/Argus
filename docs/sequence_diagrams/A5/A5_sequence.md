# A5 — Gerir Taxonomia de Tags (Diagrama de Sequência)

> **Ator:** Administrador  
> **Resumo:** Criação, renomeação e eliminação de tags globais (tags + dataset_tags) com contagem real de datasets associados.

## Ficheiros
- **Visualização vetorial (SVG):** [A5_sequence.svg](./A5_sequence.svg)
- **PlantUML:** [A5_sequence.puml](./A5_sequence.puml)
- **Draw.io:** [A5_sequence.drawio](./A5_sequence.drawio)

![Diagrama de Sequência A5](./A5_sequence.svg)

## Fluxo Detalhado
1. **Administrador → TagsUI:** Acede a /admin/tags
2. **TagsUI → CatalogRouter:** GET /api/v1/catalog/tags
3. **CatalogRouter → MariaDB:** SELECT tag_id, name, COUNT(DISTINCT dataset_id) FROM tags LEFT JOIN dataset_tags
4. **CatalogRouter → TagsUI:** 200 OK [ tags com dataset_count real ]
5. **Administrador → TagsUI:** Cria nova tag, renomeia ou elimina tag (com confirmação)
6. **TagsUI → CatalogRouter:** POST / PATCH / DELETE /api/v1/catalog/tags/{id}
7. **CatalogRouter → MariaDB:** require_admin() -> INSERT / UPDATE / DELETE tags
8. **CatalogRouter → Audit:** log_action(admin.email, 'tag_criada|atualizada|eliminada', ...)
9. **CatalogRouter → TagsUI:** 200 OK -> atualiza tabela e contagens

## Regras e Exceções
- Taxonomia aberta em tabela própria (exceção à regra ENUM/SET); apenas Admin gere.

## Código PlantUML
```plantuml
@startuml A5_sequence
skinparam backgroundColor #FFFFFF
skinparam shadowing false
skinparam sequenceMessageAlign center
skinparam sequenceLifeLineBorderColor #475569
skinparam sequenceLifeLineBackgroundColor #DBEAFE
title A5 — Gerir Taxonomia de Tags (Administrador)

actor "Administrador" as Administrador
participant "TagsUI\n<<TagsPage>>" as TagsUI
participant "CatalogRouter\n<</api/v1/catalog>>" as CatalogRouter
participant "MariaDB\n<<tags/dataset_tags>>" as MariaDB
participant "Audit\n<<YYYY_MM_DD.log>>" as Audit

activate Administrador
Administrador -> TagsUI : 1. Acede a /admin/tags
activate TagsUI
TagsUI -> CatalogRouter : 2. GET /api/v1/catalog/tags
activate CatalogRouter
CatalogRouter -> MariaDB : 3. SELECT tag_id, name, COUNT(DISTINCT dataset_id) FROM tags LEFT JOIN dataset_tags
activate MariaDB
CatalogRouter --> TagsUI : 4. 200 OK [ tags com dataset_count real ]
deactivate CatalogRouter
Administrador -> TagsUI : 5. Cria nova tag, renomeia ou elimina tag (com confirmação)
TagsUI -> CatalogRouter : 6. POST / PATCH / DELETE /api/v1/catalog/tags/{id}
activate CatalogRouter
CatalogRouter -> MariaDB : 7. require_admin() -> INSERT / UPDATE / DELETE tags
CatalogRouter -> Audit : 8. log_action(admin.email, 'tag_criada|atualizada|eliminada', ...)
activate Audit
CatalogRouter --> TagsUI : 9. 200 OK -> atualiza tabela e contagens
deactivate CatalogRouter
deactivate Audit
deactivate MariaDB
deactivate TagsUI
deactivate Administrador

note over Administrador, Audit: Taxonomia aberta em tabela própria (exceção à regra ENUM/SET); apenas Admin gere.
@enduml
```
