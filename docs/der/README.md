# Modelo Entidade-Relação — DER (`docs/der/`)

* **[der_argus.md](./der_argus.md)** — Diagrama Mermaid `erDiagram` das **11 tabelas** (`MariaDB 11.8`), regras de integridade na BD (`TRIGGER trg_access_only_private`, 6 `CHECK` constraints, coluna gerada `pending_dataset_id`), 5 vistas SQL e justificação de normalização (1FN–3FN).
* **[der_argus.svg](./der_argus.svg)** — Diagrama vetorial pronto para impressão e inserção no `RelatorioArgus.odt`.
* **Scripts SQL associados:** `db/schema.sql`, `db/views.sql`, `db/seed.sql`, `db/queries.sql`, `db/transactions.sql` e dump completo `db/argus_dump.sql`.
