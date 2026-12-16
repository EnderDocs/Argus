-- ==============================================================================
-- Argus — Sistema de Gestão e Certificação de Datasets de Robótica
-- Ficheiro: db/transactions.sql
-- Descrição: Exemplos de transações ACID (START TRANSACTION / COMMIT / ROLLBACK)
--            alinhados com as regras de negócio do modelo de 11 tabelas
-- Disciplina: Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27
-- ==============================================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------------------------
-- Transação 1: Aprovação de certificação pelo Moderador (com ROLLBACK de teste)
--   Demonstra atomicidade + obrigatoriedade da nota de decisão (chk_cert_decision).
-- ------------------------------------------------------------------------------
SELECT cert_id, dataset_id, status, decided_by, decided_at
FROM certifications
WHERE cert_id = 3;

START TRANSACTION;

UPDATE certifications
SET status = 'aprovado',
    decided_by = 2,
    decided_at = NOW(),
    decision_note = 'Evidência fotográfica e calibração IMU verificadas em laboratório.'
WHERE cert_id = 3
  AND status = 'pendente';

SELECT cert_id, dataset_id, status, decided_by, decision_note
FROM certifications
WHERE cert_id = 3;

-- Reverte no final para não alterar o estado inicial do seed durante demonstrações
ROLLBACK;

SELECT cert_id, status, decided_by, decided_at
FROM certifications
WHERE cert_id = 3;

-- ------------------------------------------------------------------------------
-- Transação 2: Publicação de nova versão de dataset (RN-03)
--   Regra de negócio: ao atualizar a versão de um dataset, as reviews antigas e
--   a certificação anterior são removidas atomicamente na mesma transação.
-- ------------------------------------------------------------------------------
START TRANSACTION;

DELETE FROM reviews WHERE dataset_id = 1;
DELETE FROM certifications WHERE dataset_id = 1;

UPDATE datasets
SET dataset_version = 'v2.0',
    updated_at = NOW()
WHERE dataset_id = 1;

SELECT dataset_id, name, dataset_version,
       (SELECT COUNT(*) FROM reviews WHERE dataset_id = 1) AS reviews_restantes,
       (SELECT COUNT(*) FROM certifications WHERE dataset_id = 1) AS certs_restantes
FROM datasets
WHERE dataset_id = 1;

-- Reverte para manter os dados do seed intactos
ROLLBACK;

-- ------------------------------------------------------------------------------
-- Transação 3: Validação de comprovativo de pagamento pelo Moderador (SYS-3 / RN-12)
--   Bloqueio pessimista SELECT ... FOR UPDATE para evitar aprovações concorrentes.
--   Concede acesso vitalício ao investigador com nota de decisão obrigatória.
-- ------------------------------------------------------------------------------
START TRANSACTION;

SELECT access_id, status
FROM dataset_access
WHERE access_id = 2
FOR UPDATE;

UPDATE dataset_access
SET status = 'aprovado',
    decided_by = 2,
    decided_at = NOW(),
    decision_note = 'Comprovativo bancário validado pelo moderador.'
WHERE access_id = 2
  AND status = 'em_validacao';

SELECT access_id, dataset_id, user_id, status, decided_by, decision_note
FROM dataset_access
WHERE access_id = 2;

ROLLBACK;
