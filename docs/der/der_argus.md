# Argus — Modelo Entidade-Relação (DER) e Modelo Relacional

> **Disciplina:** Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27  
> **SGBD:** MariaDB 11.8 (`InnoDB`, `utf8mb4_unicode_ci`)  
> **Escopo:** 11 tabelas normalizadas (3FN), 5 vistas SQL, 1 trigger, 6 `CHECK` constraints e auditoria diária em ficheiro (`logs/YYYY_MM_DD.log`).

Diagrama vetorial pronto para impressão/relatório: [der_argus.svg](./der_argus.svg).

---

## 1. Diagrama Entidade-Relação (Mermaid)

```mermaid
erDiagram
    users ||--o{ datasets : "publica (owner_id)"
    datasets ||--|{ dataset_sensors : "possui (>=1)"
    datasets ||--o{ dataset_tags : "tem"
    tags ||--o{ dataset_tags : "classifica"
    datasets ||--o{ dataset_access : "gera pedido (privado)"
    users ||--o{ dataset_access : "pede (user_id)"
    users |o--o{ dataset_access : "decide (decided_by)"
    datasets ||--o{ downloads : "regista"
    users ||--o{ downloads : "descarrega"
    datasets ||--o{ reviews : "recebe"
    users ||--o{ reviews : "avalia"
    datasets ||--o{ certifications : "solicita"
    users |o--o{ certifications : "valida (decided_by)"
    users ||--o{ reports : "reporta (reporter_id)"
    datasets |o--o{ reports : "alvo opcional (dataset_id)"
    users |o--o{ reports : "alvo opcional (target_user_id)"
    users |o--o{ reports : "resolve (resolved_by)"
    users ||--o{ messages : "envia (sender_id)"
    users ||--o{ messages : "recebe (receiver_id)"
    datasets |o--o{ messages : "contexto opcional (dataset_id)"
    messages |o--o{ messages : "responde (parent_id)"

    users {
        BIGINT user_id PK
        VARCHAR nome
        VARCHAR email UK
        VARCHAR password_hash
        SET role "investigador,contribuidor,moderador,admin"
        SET flags "suspenso,banido,verificado,sinalizado"
        VARCHAR affiliation
        DATETIME created_at
        DATETIME last_login
    }

    datasets {
        BIGINT dataset_id PK
        BIGINT owner_id FK
        VARCHAR name
        TEXT description
        VARCHAR dataset_version
        ENUM visibility "publico,privado"
        ENUM status "publicado,escondido,rascunho"
        DECIMAL price
        DECIMAL sample_rate
        VARCHAR device_model
        ENUM connection "wired,wireless"
        VARCHAR file_path
        JSON preview_json
        DATETIME created_at
        DATETIME updated_at
    }

    dataset_sensors {
        BIGINT sensor_id PK
        BIGINT dataset_id FK
        VARCHAR model
        VARCHAR position
        TEXT details
    }

    tags {
        BIGINT tag_id PK
        VARCHAR name UK
    }

    dataset_tags {
        BIGINT dataset_id PK,FK
        BIGINT tag_id PK,FK
    }

    dataset_access {
        BIGINT access_id PK
        BIGINT dataset_id FK
        BIGINT user_id FK
        ENUM status "pendente,em_validacao,aprovado,rejeitado"
        TEXT justification
        VARCHAR proof_path
        DATETIME requested_at
        BIGINT decided_by FK
        DATETIME decided_at
        TEXT decision_note
    }

    downloads {
        BIGINT download_id PK
        BIGINT dataset_id FK
        BIGINT user_id FK
        DATETIME downloaded_at
    }

    reviews {
        BIGINT review_id PK
        BIGINT dataset_id FK
        BIGINT user_id FK
        TINYINT rating "-1, 0, 1"
        VARCHAR comment
        BOOLEAN hidden
        DATETIME created_at
    }

    reports {
        BIGINT report_id PK
        BIGINT reporter_id FK
        BIGINT dataset_id FK
        BIGINT target_user_id FK
        ENUM category
        TEXT description
        ENUM status "aberto,em_analise,resolvido,rejeitado"
        BIGINT resolved_by FK
        DATETIME resolved_at
        TEXT resolution_note
        DATETIME created_at
    }

    certifications {
        BIGINT cert_id PK
        BIGINT dataset_id FK
        ENUM status "pendente,aprovado,rejeitado"
        TEXT robot_desc
        TEXT env_desc
        VARCHAR evidence_path
        DATETIME requested_at
        BIGINT decided_by FK
        DATETIME decided_at
        TEXT decision_note
        BIGINT pending_dataset_id UK
    }

    messages {
        BIGINT message_id PK
        BIGINT dataset_id FK
        BIGINT sender_id FK
        BIGINT receiver_id FK
        BIGINT parent_id FK
        TEXT body
        DATETIME created_at
        DATETIME read_at
    }
```

---

## 2. Regras de Integridade Implementadas na BD (`db/schema.sql`)

| Mecanismo | Objeto | Regra de Negócio Garantida |
|---|---|---|
| `TRIGGER` | `trg_access_only_private` | Impede `INSERT` em `dataset_access` para datasets com `visibility = 'publico'`. |
| `CHECK` | `chk_datasets_public_price` | Um dataset público tem obrigatoriamente `price = 0.00`. |
| `CHECK` | `chk_access_decision` | Decisões (`aprovado`/`rejeitado`) exigem `decision_note` não vazia. |
| `CHECK` | `chk_cert_decision` | Decisões de certificação exigem `decision_note` não vazia. |
| `CHECK` | `chk_reviews_rating` | Escala qualitativa fechada: `-1` (MAU), `0` (NEUTRO), `+1` (BOM). |
| `CHECK` | `chk_reports_target` | Cada denúncia referencia obrigatoriamente um `dataset_id` ou um `target_user_id`. |
| `CHECK` | `chk_messages_participants` | Um utilizador não pode enviar mensagens a si próprio (`sender_id <> receiver_id`). |
| Coluna Gerada + `UNIQUE` | `pending_dataset_id` (`certifications`) | Garante no máximo **1 pedido de certificação pendente** por dataset, preservando o histórico de pedidos decididos. |
| `UNIQUE` | `(dataset_id, user_id)` | 1 review por utilizador/dataset (`reviews`) e 1 linha de acesso reutilizável (`dataset_access`). |

---

## 3. Vistas Analíticas e Operacionais (`db/views.sql`)

1. **`vw_dataset_catalog`** — Catálogo público com média de reviews visíveis (`-1` a `+1`), etiqueta qualitativa (`mau`/`neutro`/`bom`), contagem de downloads e selo `is_certified`.
2. **`vw_moderation_queue`** — Fila unificada em `UNION ALL` (certificações pendentes + comprovativos em validação + reports abertos/em análise).
3. **`vw_admin_dashboard`** — Resumo global de utilizadores, datasets, downloads e filas pendentes.
4. **`vw_role_distribution`** — Distribuição por role acumulável (`FIND_IN_SET`).
5. **`vw_monthly_downloads`** — Evolução mensal de downloads, utilizadores únicos e datasets ativos.

---

## 4. Decisões de Normalização (1FN–3FN) e Dump Moodle

* **Uso de `SET` em `users.role` e `users.flags`:** Por regra geral de 1FN evita-se guardar listas livres numa coluna; no entanto, o tipo nativo `SET` do MariaDB representa um **bitmask validado de domínio fechado** (apenas os 4 papéis e 4 flags definidos no DDL), evitando duas tabelas associativas extra sem perder integridade de domínio. Para valores abertos/variáveis (`tags`), manteve-se a tabela associativa M:N normalizada (`dataset_tags`).
* **Dump completo (`db/argus_dump.sql`):** Inclui as 11 tabelas de domínio, 5 vistas, trigger e dados de demonstração, bem como as tabelas internas de sessão e autenticação social geridas pelo Django / `django-allauth` (`django_session`, `account_*`, `socialaccount_*`).
