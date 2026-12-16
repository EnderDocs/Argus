# Argus — Modelação de Casos de Uso

> **Disciplina:** Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27
> **Sistema:** Plataforma de Gestão e Certificação de Datasets de Sensores de Robótica

---

## 1. Atores

### 1.1 Tabela de Atores

| Ator | Quem é | Pré-condição de Acesso |
| :--- | :--- | :--- |
| **Visitante** | Qualquer utilizador não autenticado | Nenhuma — acesso público |
| **Investigador** | Utilizador registado que consome dados | Sessão autenticada com papel `investigador` |
| **Contribuidor** | Investigador que também produz e gere datasets | Papel `contribuidor` atribuído por administrador |
| **Moderador** | Curador técnico da plataforma | Papel `moderador` atribuído por administrador |
| **Administrador** | Equipa de governação da plataforma | Papel `admin` atribuído |

### 1.2 Modelação dos Atores

Os atores são modelados de forma **independente**, sem relações de generalização entre eles.
Cada ator é associado apenas aos casos de uso que lhe são próprios, pelo que as capacidades
acumuladas de um perfil superior (por exemplo, um Contribuidor que também investiga) resultam
da atribuição de papéis e não de herança no diagrama.


---

## 2. Casos de Uso por Ator

### 2.1 Visitante

| ID | Caso de Uso | Notas |
| :- | :--- | :--- |
| V1 | Pesquisar datasets | Filtros: plataforma robótica, tipo de sensor, certificação, preço, conexão wired/wireless e sample rate |
| V2 | Consultar ficha técnica do dataset | Metadados completos e mapeamento de sensores |
| V3 | Pré-visualizar dados do dataset | Renderização gráfica do `preview_json` (amostra da série temporal) |
| V4 | Consultar rankings | Rankings ordenados pela avaliação média (escala -1 a +1) e por downloads |
| V5 | Criar conta / entrar | Página única (esquerda = criar conta, direita = entrar); e-mail + password, GitHub ou Google; atribui papel `investigador` por omissão |

### 2.2 Investigador

| ID | Caso de Uso | Notas |
| :- | :--- | :--- |
| I1 | Download dataset | `<<include>>` Verificar Permissão de Acesso |
| I2 | Comprar / pedir acesso a dataset privado | `<<extend>>` Anexar Comprovativo de Pagamento (quando `price > 0 €`) |
| I3 | Avaliar qualidade do dataset (review) | Pré-condição: download registado neste dataset; rating em {-1, 0, 1} |
| I4 | Reportar problema | Categorias: ficheiro corrompido, metadados incorretos, dados falsos, violação de privacidade |
| I5 | Enviar mensagem a outro utilizador | Conversa user-to-user; o dataset é apenas contexto e pode ser trocado na mesma conversa |

### 2.3 Contribuidor

| ID | Caso de Uso | Notas |
| :- | :--- | :--- |
| C1 | Submeter dataset público | Assistente de 4 passos; `<<include>>` Validar CSV |
| C2 | Submeter dataset privado | `<<include>>` Validar CSV; define preço ≥ 0 € |
| C3 | Solicitar certificação do dataset | Pré-condição: dataset publicado; sem pedido de certificação aberto |
| C4 | Decidir pedido de acesso gratuito | Decide pedidos de acesso a datasets privados com `price = 0 €`; `<<include>>` Conceder Acesso Atómico (RN-12) |
| C5 | Responder a mensagem | Resposta ao utilizador que iniciou a conversa (I5) |

### 2.4 Moderador

| ID | Caso de Uso | Notas |
| :- | :--- | :--- |
| M1 | Validar certificação | Aprova ou rejeita com nota obrigatória; regista no ficheiro diário de auditoria |
| M2 | Validar comprovativo de pagamento | `<<include>>` Conceder Acesso Atómico (RN-12); regista no ficheiro diário de auditoria |
| M3 | Atuar reports e denúncias | `<<extend>>` Despublicar Dataset (quando infração grave) |
| M4 | Moderar datasets publicados | Pode pedir correções ao contribuidor por mensagem direta ou despublicar |
| M5 | Moderar transações de acesso | Supervisão de pedidos e concessões de acesso |
| M6 | Moderar mensagens | Supervisão das comunicações entre utilizadores (I5 / C5) |
| M7 | Consultar métricas da plataforma | Vista de leitura; **sem permissão de alteração de dados** |
| M8 | Sinalizar utilizador | Cria sinalização (flag `sinalizado` em `users.flags`) para posterior tratamento administrativo (A3) |

### 2.5 Administrador

| ID | Caso de Uso | Notas |
| :- | :--- | :--- |
| A1 | Gerir utilizadores | Criar, editar, suspender e reativar contas (com bloqueio de auto-suspensão) |
| A2 | Gerir permissões | Atribuir / revogar papéis (acumuláveis por utilizador); único ator autorizado; regista no ficheiro diário de auditoria |
| A3 | Atuar sobre utilizadores sinalizados | Decisão sobre sinalizações de M8; regista no ficheiro diário de auditoria |
| A4 | Consultar painel global de analytics | Gráficos e métricas agregadas (`vw_admin_dashboard`, `vw_role_distribution`, `vw_monthly_downloads`) e armazenamento real |
| A5 | Gerir taxonomia de tags | Criar, renomear e eliminar tags globais (`tags` + `dataset_tags`) com contagem de utilização |
| A6 | Consultar registo de auditoria | Leitura filtrada por data do ficheiro diário append-only `logs/YYYY_MM_DD.log` (RN-18) |

---

## 3. Relações Internas — `<<include>>` e `<<extend>>`

### 3.1 Relações `<<include>>` — comportamentos obrigatórios

| Caso de Uso Base | Comportamento Incluído | Descrição |
| :--- | :--- | :--- |
| I1 | Verificar Permissão de Acesso | Confirma papel e, para datasets privados, registo ativo em `dataset_access` |
| C1, C2 | Validar CSV | Verifica estrutura, encoding, timestamps crescentes |
| M2, C4 | Conceder Acesso Atómico (RN-12) | Transação `SELECT FOR UPDATE → UPDATE → COMMIT` |

### 3.2 Relações `<<extend>>` — comportamentos condicionais

| Caso de Uso de Extensão | Caso de Uso Base | Condição de Ativação |
| :--- | :--- | :--- |
| Anexar Comprovativo de Pagamento | I2 Comprar / pedir acesso a dataset privado | `price > 0 €` |
| Despublicar Dataset | M3 Atuar reports e denúncias | Infração classificada como grave |

### 3.3 Comportamentos Partilhados (Casos de Uso Internos)

| ID Interno | Comportamento | Descrição Técnica |
| :--- | :--- | :--- |
| SYS-1 | Validar CSV | Verifica encoding UTF-8, separador vírgula, primeira coluna `timestamp` com valores estritamente crescentes, ausência de valores nulos obrigatórios |
| SYS-2 | Verificar Permissão de Acesso | Para datasets públicos: verifica autenticação. Para privados: verifica registo ativo em `dataset_access` |
| SYS-3 | Conceder Acesso Atómico | `START TRANSACTION → SELECT … FOR UPDATE → UPDATE dataset_access → COMMIT` |
| SYS-4 | Despublicar Dataset | `UPDATE datasets SET status = 'escondido'`; dataset nunca é eliminado (preserva integridade histórica) |

---

## 4. Fórmulas e Métricas Nucleares

### 4.1 Avaliação Média — R

R ∈ [-1, +1] calculado na vista SQL `vw_dataset_catalog` como a média das reviews visíveis:

$$R = \frac{1}{n} \sum_{i=1}^{n} r_i \quad \text{com } r_i \in \{-1, 0, +1\}$$

Onde:
- **n** = número de reviews com `hidden = FALSE` para o dataset;
- **r_i** = valor da review: -1 (MAU), 0 (NEUTRA) ou +1 (BOM);
- Se `n = 0`, o dataset não mostra avaliação (estado "sem reviews").

A apresentação é qualitativa e quantitativa: etiqueta **MAU** (R ≤ -0,34), **NEUTRA** (-0,34 < R < 0,34) ou **BOM** (R ≥ 0,34), acompanhada do valor com vírgula decimal (ex.: `BOM · 0,67`).

> **Nota:** A certificação é independente das reviews. Uma nova versão do dataset apaga as reviews antigas e repõe a certificação, ficando `is_certified = false` no catálogo até que M1 aprove uma nova certificação. Não existe índice de confiança (IC).

### 4.2 Nota de Qualidade Técnica — Q

Q ∈ [0.00, 1.00] calculada automaticamente no módulo Python puro `backend/apps/datasets/domain/` aquando de C1 e C2.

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

**Ator:** Contribuidor | **Pré-condição:** Sessão com papel `contribuidor`

1. Contribuidor acede ao assistente de submissão (**4 passos: Informação → Sensores → Ficheiro → Publicação**).
2. **Passo 1 — Informação:** preenche nome, versão, descrição, visibilidade, preço, sample rate, dispositivo e conexão (wired/wireless), e associa tags.
   - Se `visibility = 'publico'`, o campo de preço e a opção "aceitar pedidos de acesso" ficam **desativados** (greyed out).
   - Se `visibility = 'privado'`, define `price ≥ 0 €` e decide se aceita pedidos de acesso gratuitos.
3. **Passo 2 — Sensores:** mapeia cada sensor (modelo, posição, detalhes) aos canais do CSV.
4. **Passo 3 — Ficheiro:** carrega o CSV. Sistema executa **SYS-1 Validar CSV**:
   - Se inválido → rejeita com indicação da linha e coluna do erro; Contribuidor corrige e volta ao passo 3.
   - Se válido → calcula a **Nota Q** (ver §4.2) e gera `preview_json` (amostra das primeiras linhas).
5. **Passo 4 — Publicação:** o checklist de publicação tem de estar completo (metadados completos, ≥ 1 sensor, ficheiro validado, ≥ 1 tag, descrição com 100+ caracteres). Contribuidor declara integridade dos dados e confirma.
6. Sistema grava ficheiro em `storage/datasets/{user_id}/{dataset_id}/{filename}.csv` e cria registos em `datasets`, `dataset_sensors` e `dataset_tags`.

**Contrato de upload (passo 3 → passo 4):**

| Passo | Endpoint | Descrição |
| :--- | :--- | :--- |
| Validar | `POST /api/v1/datasets/upload` (`multipart/form-data`, campo `file`) | Valida o CSV em memória (UTF-8, vírgula, `timestamp` crescente). Se válido, guarda o ficheiro em `storage/staging/{user_id}/{token}.csv` e devolve `token`, `preview_json`, `quality` e `metrics`. Se inválido, devolve `valid=false` com `errors[]` (`line`, `column`, `message`) e não guarda nada. |
| Publicar | `POST /api/v1/datasets` (JSON, inclui `upload_token`) | Cria o dataset, move o CSV de staging para `storage/datasets/{user_id}/{dataset_id}/{filename}.csv` e persiste sensores e tags na mesma transação. O token é de uso único. |
| Pré-visualizar | `GET /api/v1/datasets/{dataset_id}/preview` | Devolve o `preview_json` persistido em `datasets.preview_json`; se estiver vazio, regenera-o a partir do CSV em storage. |

**Pós-condição:** Dataset em estado `publicado`, com nota Q calculada em memória e `updated_at` atualizado.

---

### C2 — Submeter Dataset Privado

Idêntico a C1, exceto no **passo 1**:
- Contribuidor define `visibility = 'privado'` e `price ≥ 0.00 €`.
- Se `price > 0`, o investigador anexa o comprovativo de pagamento (`proof_path`).
- O acesso concedido a um dataset pago é **vitalício** (sem data de expiração).

**Pós-condição:** Dataset em estado `publicado`, visível apenas para utilizadores com acesso concedido.

---

### I2 — Comprar / Pedir Acesso a Dataset Privado

**Ator:** Investigador | **Pré-condição:** Sessão autenticada; sem pedido ativo para este dataset.

1. Investigador clica "Pedir Acesso" na ficha do dataset privado.
2. Preenche justificação e submete.
3. Sistema verifica se já existe pedido ativo (`pendente` ou `em_validacao`) para este par (dataset, utilizador):
   - Se existir → rejeita com mensagem informativa.
4. Se `price = 0 €` → pedido criado como `pendente`, encaminhado ao Contribuidor para decisão (C4).
5. Se `price > 0 €` → sistema solicita comprovativo de pagamento (PDF / PNG / JPG, máx. 2 MB):
   - **`<<extend>>` Anexar Comprovativo de Pagamento** (condição: `price > 0 €`);
   - Pedido criado como `em_validacao`, encaminhado ao Moderador (M2).

**Exceção:** Pedido ativo existente → sistema recusa e informa o investigador.

**Pós-condição:** Registo criado em `dataset_access` com estado `pendente` ou `em_validacao`.

---

### M2 — Validar Comprovativo de Pagamento *(Transação Atómica — RN-12)*

**Ator:** Moderador | **Pré-condição:** Sessão com papel `moderador`; pedido em estado `em_validacao`.

1. Moderador abre o pedido na fila de moderação (`vw_moderation_queue`).
2. Consulta detalhes e visualiza o comprovativo de pagamento (`proof_path`).
3. Aprova ou rejeita com nota obrigatória.
4. **Se aprovar** → sistema executa **SYS-3 Conceder Acesso Atómico**:
   - `START TRANSACTION`
   - `SELECT status FROM dataset_access WHERE access_id = ? FOR UPDATE` (bloqueia concorrência);
   - `UPDATE dataset_access SET status = 'aprovado', decided_by = ?, decided_at = NOW(), decision_note = ?`;
   - `COMMIT`.

**Exceção — Aprovação simultânea:** Se dois moderadores aprovarem ao mesmo tempo, apenas um faz `COMMIT`; o segundo recebe um conflito e o pedido já está resolvido.

**Pós-condição:** Investigador tem acesso imediato ao download, de forma **vitalícia** (sem data de expiração). Evento auditado.

---

### M3 — Atuar sobre Report / Denúncia

**Ator:** Moderador | **Pré-condição:** Sessão com papel `moderador`; report em estado `aberto`.

1. Moderador consulta a denúncia e os detalhes do dataset associado.
2. Se infração **ligeira** → notifica contribuidor para correção e resolve o report com nota.
3. Se infração **grave** (dados falsos, violação de privacidade) → **`<<extend>>` Despublicar Dataset**:
   - `UPDATE datasets SET status = 'escondido'`;
   - Dataset sai imediatamente do catálogo público;
   - **Nunca apagado** (preserva integridade histórica e auditoria);
   - Ação registada no ficheiro diário de auditoria.

**Pós-condição:** Report resolvido; dataset pode estar despublicado. Evento auditado.

---

### C3 / M1 — Solicitar e Validar Certificação

**C3 — Solicitar Certificação** | **Ator:** Contribuidor

**Pré-condição:** Dataset publicado; sem pedido de certificação aberto.

1. Contribuidor acede à gestão do dataset e clica "Solicitar Certificação".
2. Preenche `robot_desc` e `env_desc` com detalhe do robô e ambiente experimental.
3. Faz upload de evidências: fotos do setup, folhas de calibração (`evidence_path`).
4. Sistema cria registo em `certifications` com estado `pendente`.

**M1 — Validar Certificação** | **Ator:** Moderador

1. Moderador abre pedido de certificação na fila (`vw_moderation_queue`).
2. Revê descrição, ambiente e evidências fotográficas.
3. Aprova ou rejeita com `decision_note` obrigatória.
4. Sistema atualiza `certifications.status` e regista no ficheiro diário de auditoria.

**Pós-condição aprovação:** `is_certified = true` no catálogo (`vw_dataset_catalog`). A certificação é independente da avaliação média.

---

## 6. Regras de Negócio

| ID | Regra |
| :- | :--- |
| RN-01 | Apenas utilizadores registados e autenticados podem descarregar datasets |
| RN-02 | Após `N` tentativas de login falhadas, a conta é bloqueada temporariamente (validação no backend) |
| RN-03 | O `dataset_version` é um texto informativo indicado pelo utilizador; uma nova versão apaga as reviews antigas, repõe a certificação e atualiza o `updated_at` |
| RN-04 | A primeira coluna do CSV tem de se chamar `timestamp` com valores **estritamente crescentes** |
| RN-05 | O ficheiro CSV deve estar codificado em UTF-8 com separador vírgula |
| RN-06 | Cada utilizador pode ter no máximo uma review por dataset (`UNIQUE dataset_id, user_id`) |
| RN-07 | Um investigador só pode submeter review de um dataset que já descarregou |
| RN-08 | Um pedido de certificação só pode ser submetido se o dataset estiver no estado `publicado` |
| RN-09 | Não pode existir mais do que um pedido de certificação aberto por dataset |
| RN-10 | Não pode existir mais do que um pedido de acesso ativo (estado `pendente` ou `em_validacao`) por par (dataset, utilizador) |
| RN-11 | O ficheiro de comprovativo de pagamento tem tamanho máximo de 2 MB (formatos aceites: PDF, PNG, JPG) |
| RN-12 | A concessão de acesso a um dataset privado é executada numa **transação atómica** com `SELECT … FOR UPDATE` para prevenir concessões duplicadas concorrentes |
| RN-13 | Um acesso revogado não impede a criação de um novo pedido de acesso no futuro |
| RN-14 | Cada download de um dataset gera um registo em `downloads` |
| RN-15 | Reviews ocultadas por moderação (`hidden = TRUE`) não entram no cálculo da avaliação média |
| RN-16 | A password deve ter no mínimo 8 caracteres e não pode ser uma senha comum |
| RN-17 | Utilizadores com a flag `suspenso` não podem efetuar login nem interagir com a plataforma |
| RN-18 | Todas as ações sensíveis (aprovações, suspensões, certificações, despublicações) são registadas no ficheiro diário de auditoria (`logs/YYYY_MM_DD.log`), append-only |
| RN-19 | Um dataset despublicado não aparece no catálogo mas os seus registos são **preservados** na base de dados |
| RN-20 | A plataforma suporta os idiomas **Português (pt)** e **Inglês (en)**; a preferência é guardada no cliente |
| RN-21 | Um dataset pago concede acesso **vitalício**: `dataset_access` não tem data de expiração e não é necessário renovar nem voltar a pagar |
| RN-22 | Os papéis são **acumuláveis**: um utilizador pode ter simultaneamente `investigador` e `contribuidor` (ou outros). Só o Administrador (A2) atribui ou revoga papéis |
| RN-23 | As mensagens são **entre utilizadores** (user-to-user); o dataset é apenas contexto da conversa e pode ser alterado sem criar nova conversa |
| RN-24 | A nota de decisão de quem valida um acesso ou pagamento é **obrigatória** (`decided_by` + `decision_note`) |
| RN-25 | O Moderador não suspende utilizadores: apenas cria uma sinalização (flag `sinalizado` em `users.flags`) para decisão do Administrador (A3) |
| RN-26 | A autenticação suporta e-mail + password, **GitHub** e **Google**; não existe SSO institucional |
