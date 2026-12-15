-- ==============================================================================
-- Argus — Sistema de Gestão e Certificação de Datasets de Robótica
-- Ficheiro: db/transactions.sql
-- Descrição: Transações atómicas:
--            1) Decisão de acesso privado (dataset_access)
--            2) Demonstração de ROLLBACK
--            3) Nova versão de dataset (reset de reviews e certificação)
-- Disciplina: Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27
-- ==============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

-- ------------------------------------------------------------------------------
-- Transação 1: Aprovação atómica de acesso privado com SELECT ... FOR UPDATE
-- Evita aprovações simultâneas concorrentes na mesma linha de dataset_access.
-- A nota de decisão é obrigatória (RN-24): fica sempre registado quem validou.
-- Nota: o registo de auditoria correspondente é escrito pelo backend no ficheiro
-- diário de auditoria (logs/audit_YYYY-MM-DD.log).
-- ------------------------------------------------------------------------------
SET @access_id     = 2;   -- Pedido #2 em validação com comprovativo (Carlos -> Dataset 4)
SET @actor_id      = 2;   -- Inês Curadora (Moderadora)
SET @decision_note = 'Comprovativo de transferência validado. Acesso vitalício concedido.';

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
    decision_note = @decision_note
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
    status        = 'aprovado',
    decided_by    = @rollback_actor_id,
    decided_at    = NOW(),
    decision_note = 'Aprovação de teste (será revertida).'
WHERE access_id = @rollback_access_id
  AND status IN ('pendente', 'em_validacao');

-- Falha provocada antes de confirmar
ROLLBACK;

SELECT access_id, status, decided_by, decided_at
FROM dataset_access
WHERE access_id = @rollback_access_id;

-- ------------------------------------------------------------------------------
-- Transação 3: Nova versão de um dataset
-- Uma nova versão apaga as reviews antigas e repõe a certificação (RN-03),
-- atualizando o updated_at do dataset na mesma transação.
-- ------------------------------------------------------------------------------
SET @dataset_id = 1;
SET @new_version = 'v1.3';

START TRANSACTION;

UPDATE datasets
SET dataset_version = @new_version,
    updated_at      = NOW()
WHERE dataset_id = @dataset_id;

DELETE FROM reviews
WHERE dataset_id = @dataset_id;

DELETE FROM certifications
WHERE dataset_id = @dataset_id;

COMMIT;

SELECT dataset_id, dataset_version, updated_at
FROM datasets
WHERE dataset_id = @dataset_id;
