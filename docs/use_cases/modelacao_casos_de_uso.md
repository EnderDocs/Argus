# Argus — Modelação de Casos de Uso

> **Disciplina:** Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27
> **Sistema:** Plataforma de Gestão e Certificação de Datasets de Sensores de Robótica

---

## 1. Atores e Hierarquia

### 1.1 Tabela de Atores

| Ator | Quem é | Pré-condição de Acesso |
| :--- | :--- | :--- |
| **Visitante** | Qualquer utilizador não autenticado | Nenhuma — acesso público |
| **Investigador** | Utilizador registado que consome dados | Sessão autenticada com papel `researcher` |
| **Contribuidor** | Investigador que também produz e gere datasets | Papel `contributor` atribuído por administrador |
| **Moderador** | Curador técnico da plataforma | Papel `moderator` atribuído por administrador |
| **Administrador** | Equipa de governação da plataforma | Papel `admin` atribuído |

### 1.2 Hierarquia de Generalização

O **Contribuidor** herda todas as capacidades do **Investigador**.
O **Investigador** acede a todas as funcionalidades públicas do **Visitante** uma vez autenticado.

```
Visitante ◁── Investigador ◁── Contribuidor
```

> No diagrama UML, esta hierarquia é representada por setas de **generalização** (`──▷`) entre os atores.

---

## 2. Casos de Uso por Ator

### 2.1 Visitante

| ID | Caso de Uso | Notas |
| :- | :--- | :--- |
| V1 | Pesquisar datasets | Filtros: plataforma robótica, tipo de sensor, licença, certificação, intervalo de qualidade Q |
| V2 | Consultar ficha técnica do dataset | Metadados completos e mapeamento de sensores/canais da versão mais recente |
| V3 | Pré-visualizar dados do dataset | Renderização gráfica do `preview_json` (amostra da série temporal) |
| V4 | Consultar rankings e estatísticas públicas | Rankings ordenados pelo Índice de Confiança (IC) |
| V5 | Criar conta | Registo local com e-mail e password; atribui papel `researcher` por omissão |

### 2.2 Investigador *(herda V1–V5)*

| ID | Caso de Uso | Notas |
| :- | :--- | :--- |
| I1 | Descarregar dataset | `<<include>>` Verificar Permissão de Acesso |
| I2 | Comprar / pedir acesso a dataset privado | `<<include>>` Verificar Permissão de Acesso; `<<extend>>` Anexar Comprovativo de Pagamento (quando `price > 0 €`) |
| I3 | Avaliar qualidade do dataset (review) | Pré-condição: download registado neste dataset; rating em {-1, 0, 1} |
| I4 | Reportar problema | Categorias: ficheiro corrompido, metadados incorretos, dados falsos, violação de privacidade |
| I5 | Enviar pedido / mensagem ao contribuidor | Contacto direto sobre o dataset específico |

### 2.3 Contribuidor *(herda I1–I5)*

| ID | Caso de Uso | Notas |
| :- | :--- | :--- |
| C1 | Submeter dataset público | `<<include>>` Validar CSV; `<<include>>` Calcular Nota Q |
| C2 | Submeter dataset privado | `<<include>>` Validar CSV; `<<include>>` Calcular Nota Q; define preço ≥ 0 € |
| C3 | Solicitar certificação do dataset | Pré-condição: dataset publicado; sem pedido de certificação aberto para esta versão |
| C4 | Decidir pedido de acesso gratuito | Decide pedidos de acesso a datasets privados com `price = 0 €`; `<<include>>` Conceder Acesso Atómico (RN-12) |
| C5 | Responder a pedido / mensagem | Resposta ao investigador que submeteu I5 |
| C6 | Publicar nova versão do dataset | `<<include>>` Validar CSV; `<<include>>` Calcular Nota Q; versão anterior mantida imutável |

### 2.4 Moderador

| ID | Caso de Uso | Notas |
| :- | :--- | :--- |
| M1 | Validar pedido de certificação | Aprova ou rejeita com nota obrigatória; regista em `audit_log` |
| M2 | Validar comprovativo de pagamento | `<<include>>` Conceder Acesso Atómico (RN-12); regista em `audit_log` |
| M3 | Tratar reports / denúncias | `<<extend>>` Despublicar Dataset (quando infração grave) |
| M4 | Moderar datasets publicados | Pode solicitar correções ao contribuidor ou despublicar |
| M5 | Moderar transações de acesso | Supervisão de pedidos e concessões de acesso |
| M6 | Moderar pedidos / mensagens | Supervisão das comunicações entre utilizadores (I5 / C5) |
| M7 | Consultar métricas da plataforma | Vista de leitura; **sem permissão de alteração de dados** |
| M8 | Sinalizar utilizador infrator | Cria sinalização (`user_flags`) para posterior tratamento administrativo (A3) |

### 2.5 Administrador

| ID | Caso de Uso | Notas |
| :- | :--- | :--- |
| A1 | Gerir utilizadores | Criar, editar, suspender e reativar contas |
| A2 | Gerir papéis e permissões | Atribuir / revogar papéis; regista em `audit_log` |
| A3 | Tratar utilizadores sinalizados | Decisão sobre sinalizações de M8; regista em `audit_log` |
| A4 | Consultar painel global de analytics | Gráficos e métricas agregadas (downloads por mês, utilizadores ativos, etc.) |
| A5 | Gerir catálogos de referência | Sensores, unidades físicas, plataformas robóticas, licenças |

---

## 3. Relações Internas — `<<include>>` e `<<extend>>`

### 3.1 Relações `<<include>>` — comportamentos obrigatórios

| Caso de Uso Base | Comportamento Incluído | Descrição |
| :--- | :--- | :--- |
| I1, I2 | Verificar Permissão de Acesso | Confirma papel e, para datasets privados, registo ativo em `dataset_access` |
| C1, C2, C6 | Validar CSV | Verifica estrutura, encoding, timestamps crescentes |
| Validar CSV | Calcular Nota Q | Executado imediatamente após validação estrutural |
| M2, C4 | Conceder Acesso Atómico (RN-12) | Transação `SELECT FOR UPDATE → UPDATE → INSERT → audit_log` |
| M1, M2, A2, A3 | Registar em Auditoria | `INSERT` imutável em `audit_log` (append-only) |

### 3.2 Relações `<<extend>>` — comportamentos condicionais

| Caso de Uso de Extensão | Caso de Uso Base | Condição de Ativação |
| :--- | :--- | :--- |
| Anexar Comprovativo de Pagamento | I2 Comprar / pedir acesso a dataset privado | `price > 0 €` |
| Despublicar Dataset | M3 Tratar reports / denúncias | Infração classificada como grave |

### 3.3 Comportamentos Partilhados (Casos de Uso Internos)

| ID Interno | Comportamento | Descrição Técnica |
| :--- | :--- | :--- |
| SYS-1 | Validar CSV | Verifica encoding UTF-8, separador vírgula, primeira coluna `timestamp` com valores estritamente crescentes, ausência de valores nulos obrigatórios |
| SYS-2 | Calcular Nota Q | Calcula Q ∈ [0,1] com base em `rate_deviation`, `gaps_detected`, `signal_saturation` e `missing_values` (ver §4.2) |
| SYS-3 | Verificar Permissão de Acesso | Para datasets públicos: verifica autenticação. Para privados: verifica registo ativo em `dataset_access` |
| SYS-4 | Conceder Acesso Atómico | `START TRANSACTION → SELECT … FOR UPDATE → UPDATE access_requests → INSERT dataset_access → INSERT audit_log → COMMIT` |
| SYS-5 | Despublicar Dataset | `UPDATE datasets SET status = 'unpublished'`; dataset nunca é eliminado (preserva integridade histórica) |

---

## 4. Fórmulas e Métricas Nucleares

### 4.1 Índice de Confiança — IC

IC ∈ [0, 100] calculado na vista SQL `vw_dataset_catalog`:

$$IC = 40 \times C + 30 \times R + 30 \times Q$$

Onde:
- **C** = 1 se o dataset tem certificação aprovada (`certification_requests.status = 'approved'` para a versão mais recente), 0 caso contrário;
- **R** = (avg_rating + 1) / 2.0 se ≥ 3 reviews visíveis, 0.5 (neutro) se < 3 reviews;
- **Q** = nota de qualidade técnica da versão mais recente ∈ [0, 1].

> **Nota:** Publicar uma nova versão (C6) repõe `is_certified = false` no catálogo até que M1 aprove uma nova certificação para essa versão.

### 4.2 Nota de Qualidade Técnica — Q

Q ∈ [0.00, 1.00] calculada automaticamente no módulo Python puro `backend/apps/datasets/domain/` aquando de C1, C2 e C6.

| Componente do relatório | Natureza |
| :--- | :--- |
| `rate_deviation` | Desvio relativo entre a taxa de amostragem real e a declarada |
| `gaps_detected` | Número de saltos temporais superiores ao limiar aceitável |
| `signal_saturation` | Percentagem de amostras nos limites máximo/mínimo do sensor |
| `missing_values` | Percentagem de células nulas no CSV |

**Erros bloqueantes** (CSV inválido — submissão rejeitada):
- Ficheiro não codificado em UTF-8;
- Separador diferente de vírgula;
- Coluna `timestamp` ausente ou com nome diferente;
- Timestamps não estritamente crescentes.

**Avisos não bloqueantes** (Q reduzida, submissão prossegue):
- Lacunas temporais (`gaps_detected > 0`);
- Saturação de sinal (`signal_saturation > 0`);
- Valores omissos (`missing_values > 0`).

---

## 5. Cenários dos Fluxos Críticos

### C1 — Submeter Dataset Público

**Ator:** Contribuidor | **Pré-condição:** Sessão com papel `contributor`

1. Contribuidor acede ao assistente de submissão (3 passos: CSV → Metadados → Confirmação).
2. Carrega o ficheiro CSV.
3. Sistema executa **SYS-1 Validar CSV**:
   - Se inválido → rejeita com indicação da linha e coluna do erro; Contribuidor corrige e volta ao passo 2.
4. Sistema executa **SYS-2 Calcular Nota Q** e gera `preview_json` (amostra das primeiras linhas).
5. Contribuidor preenche metadados: título, descrição, plataforma robótica, licença, tags e mapeamento de sensores por canal CSV.
6. Contribuidor declara integridade dos dados e confirma.
7. Sistema grava ficheiro em `storage/datasets/{id}/v1/`, calcula SHA-256, cria registos em `datasets`, `dataset_versions` (versão 1, imutável), `dataset_sensors` e `dataset_channels`.

**Pós-condição:** Dataset em estado `published`, versão 1 imutável, nota Q calculada e armazenada em `dataset_versions.quality_score`.

---

### C2 — Submeter Dataset Privado

Idêntico a C1, exceto:
- Contribuidor define `visibility = 'private'` e `price ≥ 0.00 €`.
- Se `price > 0`, preenche `payment_info` com instruções de pagamento externo.

**Pós-condição:** Dataset em estado `published`, visível apenas para utilizadores com acesso concedido.

---

### C6 — Publicar Nova Versão do Dataset

**Ator:** Contribuidor | **Pré-condição:** Sessão com papel `contributor`; é o dono do dataset.

1. Contribuidor acede à gestão do seu dataset e clica em "Nova Versão".
2. Carrega novo ficheiro CSV e preenche `changelog` obrigatório.
3. Sistema executa SYS-1 e SYS-2.
4. Sistema cria nova entrada em `dataset_versions` com `version_no` incrementado; versão anterior mantida imutável.
5. Certificação de versões anteriores **não é transferida** — o contribuidor terá de solicitar nova certificação (C3).

**Pós-condição:** Nova versão imutável criada; versão anterior preservada; `is_certified = false` até nova aprovação por M1.

---

### I2 — Comprar / Pedir Acesso a Dataset Privado

**Ator:** Investigador | **Pré-condição:** Sessão autenticada; sem pedido ativo para este dataset.

1. Investigador clica "Pedir Acesso" na ficha do dataset privado.
2. Preenche justificação e submete.
3. Sistema executa **SYS-3 Verificar Permissão**:
   - Se já existe pedido ativo (`pending` ou `in_validation`) → rejeita com mensagem informativa.
4. Se `price = 0 €` → pedido criado como `pending`, encaminhado ao Contribuidor para decisão (C4).
5. Se `price > 0 €` → sistema solicita comprovativo de pagamento (PDF / PNG / JPG, máx. 2 MB):
   - **`<<extend>>` Anexar Comprovativo de Pagamento** (condição: `price > 0 €`);
   - Pedido criado como `in_validation`, encaminhado ao Moderador (M2).

**Exceção:** Pedido ativo existente → sistema recusa e informa o investigador.

**Pós-condição:** Registo criado em `access_requests` com estado `pending` ou `in_validation`.

---

### M2 — Validar Comprovativo de Pagamento *(Transação Atómica — RN-12)*

**Ator:** Moderador | **Pré-condição:** Sessão com papel `moderator`; pedido em estado `in_validation`.

1. Moderador abre o pedido na fila de moderação (`vw_moderation_queue`).
2. Consulta detalhes e visualiza o comprovativo de pagamento (`proof_path`).
3. Aprova ou rejeita com nota obrigatória.
4. **Se aprovar** → sistema executa **SYS-4 Conceder Acesso Atómico**:
   - `START TRANSACTION`
   - `SELECT id, status FROM access_requests WHERE id = ? FOR UPDATE` (bloqueia concorrência);
   - `UPDATE access_requests SET status = 'approved', decided_by = ?, decided_at = NOW()`;
   - `INSERT INTO dataset_access (dataset_id, user_id, request_id, granted_at)`;
   - `INSERT INTO audit_log (actor_id, action, entity_type, entity_id, old_state, new_state)`;
   - `COMMIT`.

**Exceção — Aprovação simultânea:** Se dois moderadores aprovarem ao mesmo tempo, apenas um faz `COMMIT`; o segundo recebe um conflito e o pedido já está resolvido.

**Pós-condição:** Investigador tem acesso imediato ao download. Evento auditado.

---

### M3 — Tratar Report / Denúncia

**Ator:** Moderador | **Pré-condição:** Sessão com papel `moderator`; report em estado `open`.

1. Moderador consulta a denúncia e os detalhes do dataset associado.
2. Se infração **ligeira** → notifica contribuidor para correção e resolve o report com nota.
3. Se infração **grave** (dados falsos, violação de privacidade) → **`<<extend>>` Despublicar Dataset**:
   - `UPDATE datasets SET status = 'unpublished', unpublish_reason = ?`;
   - Dataset sai imediatamente do catálogo público;
   - **Nunca apagado** (preserva integridade histórica e auditoria);
   - Ação registada em `audit_log`.

**Pós-condição:** Report resolvido; dataset pode estar despublicado. Evento auditado.

---

### C3 / M1 — Solicitar e Validar Certificação

**C3 — Solicitar Certificação** | **Ator:** Contribuidor

**Pré-condição:** Dataset publicado; sem pedido de certificação aberto para esta versão.

1. Contribuidor acede à gestão do dataset e clica "Solicitar Certificação".
2. Preenche `robot_desc` e `env_desc` com detalhe do robô e ambiente experimental.
3. Faz upload de evidências: fotos do setup, folhas de calibração (`setup_photo`, `calibration_sheet`).
4. Sistema cria registo em `certification_requests` com estado `pending`.

**M1 — Validar Certificação** | **Ator:** Moderador

1. Moderador abre pedido de certificação na fila (`vw_moderation_queue`).
2. Revê descrição, ambiente e evidências fotográficas.
3. Aprova ou rejeita com `decision_note` obrigatória.
4. Sistema atualiza `certification_requests.status` e regista em `audit_log`.

**Pós-condição aprovação:** `is_certified = true` no catálogo (`vw_dataset_catalog`); IC do dataset aumenta até 40 pontos.

---

## 6. Regras de Negócio

| ID | Regra |
| :- | :--- |
| RN-01 | Apenas utilizadores registados e autenticados podem descarregar datasets |
| RN-02 | Após `N` tentativas de login falhadas, a conta é bloqueada temporariamente (`users.locked_until`) |
| RN-03 | Cada dataset pode ter múltiplas versões; versões são **imutáveis** após criação |
| RN-04 | A primeira coluna do CSV tem de se chamar `timestamp` com valores **estritamente crescentes** |
| RN-05 | O ficheiro CSV deve estar codificado em UTF-8 com separador vírgula |
| RN-06 | Cada utilizador pode ter no máximo uma review por dataset (`UNIQUE dataset_id, user_id`) |
| RN-07 | Um investigador só pode submeter review de um dataset que já descarregou |
| RN-08 | Um pedido de certificação só pode ser submetido se o dataset estiver no estado `published` |
| RN-09 | Não pode existir mais do que um pedido de certificação aberto por versão de dataset |
| RN-10 | Não pode existir mais do que um pedido de acesso ativo (estado `pending` ou `in_validation`) por par (dataset, utilizador) |
| RN-11 | O ficheiro de comprovativo de pagamento tem tamanho máximo de 2 MB (formatos aceites: PDF, PNG, JPG) |
| RN-12 | A concessão de acesso a um dataset privado é executada numa **transação atómica** com `SELECT … FOR UPDATE` para prevenir concessões duplicadas concorrentes |
| RN-13 | Um acesso revogado não impede a criação de um novo pedido de acesso no futuro |
| RN-14 | Cada download de um dataset gera um registo em `downloads` |
| RN-15 | Reviews ocultadas por moderação (`hidden = TRUE`) não entram no cálculo de IC |
| RN-16 | A password deve ter no mínimo 8 caracteres e não pode ser uma senha comum |
| RN-17 | Utilizadores em estado `suspended` não podem efetuar login nem interagir com a plataforma |
| RN-18 | Todas as ações sensíveis (aprovações, suspensões, certificações, despublicações) são registadas em `audit_log` de forma **imutável** (append-only; sem `UPDATE` nem `DELETE`) |
| RN-19 | Um dataset despublicado não aparece no catálogo mas os seus registos são **preservados** na base de dados |
| RN-20 | A plataforma suporta os idiomas **Português (pt)** e **Inglês (en)**; a preferência é guardada por utilizador em `users.language` |
