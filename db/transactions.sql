-- ==============================================================================
-- Argus — Sistema de Gestão e Certificação de Datasets de Robótica
-- Ficheiro: db/transactions.sql
-- Descrição: Transação Atómica de Decisão de Acesso Privado (dataset_access)
--            + Invalidação de Selo e Reviews ao atualizar Dataset
-- Disciplina: Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27
-- ==============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

-- ------------------------------------------------------------------------------
-- Transação 1: Aprovação atómica de acesso privado com SELECT ... FOR UPDATE
-- Evita aprovações simultâneas concorrentes na mesma linha de dataset_access.
-- Nota: o registo de auditoria correspondente é escrito pelo backend no ficheiro
-- diário de auditoria (logs/audit_YYYY-MM-DD.log).
-- ------------------------------------------------------------------------------
SET @access_id = 2;   -- Pedido #2 em validação com comprovativo (Carlos -> Dataset 4)
SET @actor_id  = 2;   -- Inês Curadora (Moderadora)

START TRANSACTION;

SELECT status
INTO @old_status
FROM dataset_access
WHERE access_id = @access_id
FOR UPDATE;

UPDATE dataset_access
SET
    status        = 'aprovado',
    decided_by    = @actor_id,
    decided_at    = NOW(),
    decision_note = COALESCE(decision_note, 'Comprovativo validado atomicamente.')
WHERE access_id = @access_id
  AND status IN ('pendente', 'em_validacao');

COMMIT;

-- ------------------------------------------------------------------------------
-- Transação 2: Simulação de Falha com ROLLBACK (demonstração de atomicidade)
-- Mostra que se falhar a meio, o pedido mantém-se no estado original.
-- ------------------------------------------------------------------------------
SET @rollback_access_id = 3;  -- Pedido #3 pendente (Mariana -> Dataset 3)
SET @rollback_actor_id  = 3;  -- Rui Contribuidor

START TRANSACTION;

SELECT access_id, status
FROM dataset_access
WHERE access_id = @rollback_access_id
FOR UPDATE;

UPDATE dataset_access
SET
    status     = 'aprovado',
    decided_by = @rollback_actor_id,
    decided_at = NOW()
WHERE access_id = @rollback_access_id
  AND status IN ('pendente', 'em_validacao');

-- Falha provocada antes de confirmar
ROLLBACK;

SELECT access_id, status, decided_by, decided_at
FROM dataset_access
WHERE access_id = @rollback_access_id;
