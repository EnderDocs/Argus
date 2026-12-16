# Argus — Ficha de Definição de KPIs e Apoio à Decisão (BI)

> **Referência:** `MODSI_Aula11_BI_Apoio_Decisao.pdf` (Métrica vs. KPI, Ficha de Definição, Regras de Visualização e Validação de Indicadores).

---

## 1. Fichas de Definição de KPIs

| KPI | Fórmula / Fonte SQL | Unidade | Período | Objetivo / Meta | Responsável | Visualização |
|---|---|---|---|---|---|---|
| **KPI-1: Taxa de Downloads Mensais** | `COUNT(download_id)` agrupado por `DATE_FORMAT(downloaded_at, '%Y-%m')` (`vw_monthly_downloads`) | downloads / mês | Mensal (acumulado) | Crescimento contínuo (≥ 10 downloads/mês em fase piloto) | Administrador / Moderador | Gráfico de linha/área temporal + valores por mês (sem dados sintéticos; se vazio → `"Sem dados"`) |
| **KPI-2: Avaliação Média da Comunidade (R)** | `ROUND(AVG(rating), 2)` com `rating ∈ {-1, 0, +1}` e `hidden = FALSE` (`vw_dataset_catalog`) | escala `[-1,00; +1,00]` | Vitalício (por versão atual) | Meta de qualidade comunitária `R ≥ +0,34` (etiqueta **BOM**) | Contribuidor / Investigador | Gauge qualitativa (`MAU / NEUTRA / BOM`) + valor com vírgula decimal; se `n = 0` → `"Sem avaliações"` (nunca `0,00`) |
| **KPI-3: Fila de Curadoria Pendente** | `open_reports + pending_certifications + pending_payments` (`vw_admin_dashboard` / `vw_moderation_queue`) | nº de itens | Tempo real | Manter backlog `< 5` itens abertos para resposta rápida (< 48h) | Moderador | KPI Cards com destaque de alerta (`orange`) |
| **KPI-4: Cobertura de Datasets Certificados** | `(COUNT(DISTINCT cert.dataset_id WHERE status='aprovado') / published_datasets) × 100` (`vw_dataset_catalog`) | `%` (e contagem absoluta) | Tempo real | ≥ 25% dos datasets públicos certificados (dados físicos reais anti-IA) | Moderador / Contribuidor | KPI Card + filtro "Apenas certificados" |
| **KPI-5: Distribuição de Papéis Acumuláveis** | `SUM(FIND_IN_SET(r, role) > 0)` por papel (`vw_role_distribution`) | nº de atribuições | Tempo real | Equilíbrio Investigadores vs. Contribuidores (rácio ≥ 1:4) | Administrador | Gráfico de barras horizontais por papel |
| **KPI-6: Nota de Qualidade Técnica (Q)** | Calculada em memória por `validate_csv()` (desvio de frequência, lacunas, saturação, valores omissos) | `[0,00; 1,00]` | Por upload (não persistida) | `Q ≥ 0,85` recomendado antes de publicação | Contribuidor | Indicador visual no Passo 3 do Wizard `/upload` |

---

## 2. Casos de Validação dos Indicadores (conforme Aula 11)

1. **Ausência de dados ≠ zero:**
   * Dataset sem reviews (`review_count = 0`) devolve `avg_rating = NULL` e mostra `"Sem avaliações"` (nunca `0,00`).
   * Painel sem registos em `vw_monthly_downloads` mostra `"Sem dados de downloads registados."` (sem curvas sintéticas).
2. **Exclusão de reviews ocultadas (RN-15):**
   * Reviews com `hidden = TRUE` são excluídas de `vw_dataset_catalog` (`WHERE hidden = FALSE`), recalculando `avg_rating` e `review_count` automaticamente.
3. **Eliminação de inflação por produto cartesiano:**
   * O endpoint `/api/v1/analytics/contributor` usa `Count(..., distinct=True)`, garantindo contagens exatas de datasets e downloads mesmo com múltiplas reviews/downloads associados (validado em `test_c_contributor_dashboard_has_exact_distinct_counts_and_per_row_metrics`).
4. **Armazenamento real (sem placeholder):**
   * `/api/v1/analytics/admin` mede `storage_bytes` diretamente no filesystem `storage/`, validado em `test_a1_a2_a3_a4_admin_self_suspend_blocked_storage_and_audit_log`.
