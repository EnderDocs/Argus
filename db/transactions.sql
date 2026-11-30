-- ==============================================================================
-- Argus — Sistema de Gestão e Certificação de Datasets de Robótica
-- Ficheiro: db/transactions.sql
-- Descrição: Transação Atómica de Concessão de Acesso Privado (Regra RN-12)
-- Disciplina: Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27
-- ==============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

-- ------------------------------------------------------------------------------
-- Transação 1: Caminho de Sucesso (COMMIT) com Guarda de Estado e Concorrência
-- Fluxo:
--   1. Bloqueia a linha do pedido com SELECT ... FOR UPDATE (previne concorrência).
--   2. Atualiza o pedido apenas se ainda estiver em 'pending' ou 'in_validation'.
--   3. Verifica ROW_COUNT() para garantir que só cria acesso e auditoria se o
--      UPDATE tiver alterado exatamente 1 linha (impede aprovação repetida ou
--      de pedidos já rejeitados).
--   4. Confirma todas as alterações atomicamente (COMMIT).
-- ------------------------------------------------------------------------------

SET @request_id = 2;      -- Pedido #2 em validação com comprovativo (Carlos -> Dataset 4)
SET @actor_id   = 2;      -- Utilizador que aprova (Inês Moderadora - M2)

START TRANSACTION;

-- Passo A: Bloquear a linha do pedido e capturar estado anterior
SELECT status
INTO @old_status
FROM access_requests
WHERE id = @request_id
FOR UPDATE;

-- Passo B: Atualizar o estado para aprovado apenas se elegível
UPDATE access_requests
SET
    status        = 'approved',
    decided_by    = @actor_id,
    decision_note = COALESCE(decision_note, 'Comprovativo validado na transação atómica RN-12.'),
    decided_at    = NOW()
WHERE id = @request_id
  AND status IN ('pending', 'in_validation');

-- Capturar número de linhas alteradas: 1 se aprovado agora; 0 se já decidido/inexistente
SET @updated_rows = ROW_COUNT();

-- Passo C: Inserir concessão de acesso apenas se o Passo B aprovou o pedido
INSERT INTO dataset_access (dataset_id, user_id, request_id, granted_at)
SELECT
    dataset_id,
    requester_id,
    id,
    NOW()
FROM access_requests
WHERE id = @request_id
  AND @updated_rows = 1;

-- Passo D: Registar operação na tabela imutável de auditoria (RN-18)
INSERT INTO audit_log (actor_id, action, entity_type, entity_id, old_state, new_state, created_at)
SELECT
    @actor_id,
    'access.approve',
    'access_request',
    id,
    @old_status,
    'approved',
    NOW()
FROM access_requests
WHERE id = @request_id
  AND @updated_rows = 1;

COMMIT;

-- ------------------------------------------------------------------------------
-- Transação 2: Simulação de Falha Provocada para a Demonstração (ROLLBACK)
-- Na defesa, prova que um erro a meio da operação (ou estado inválido) seguido de
-- ROLLBACK mantém a base de dados exatamente como estava antes da transação.
-- ------------------------------------------------------------------------------

SET @rollback_request_id = 3;  -- Pedido #3 (Mariana -> Dataset 3, estado 'pending')
SET @rollback_actor_id   = 3;  -- Rui Contribuidor (C4)

START TRANSACTION;

-- Bloquear e tentar aprovar
SELECT id, status
FROM access_requests
WHERE id = @rollback_request_id
FOR UPDATE;

UPDATE access_requests
SET
    status     = 'approved',
    decided_by = @rollback_actor_id,
    decided_at = NOW()
WHERE id = @rollback_request_id
  AND status IN ('pending', 'in_validation');

-- Falha simulada antes de conceder acesso e auditar (ex.: erro de integridade ou validação):
ROLLBACK;

-- Verificação pós-ROLLBACK: o pedido #3 mantém-se 'pending' e sem entrada em dataset_access
SELECT id, status, decided_by, decided_at
FROM access_requests
WHERE id = @rollback_request_id;
