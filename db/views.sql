-- ==============================================================================
-- Argus — Sistema de Gestão e Certificação de Datasets de Robótica
-- Ficheiro: db/views.sql
-- Descrição: Vistas SQL para Catálogo/Qualidade, Fila de Moderação e Métricas
-- Disciplina: Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27
-- ==============================================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------------------------
-- Vista 1: vw_dataset_catalog
-- Alimenta pesquisa pública, ficha do dataset e barra qualitativa de reviews:
--   - rating das reviews: -1 (MAU), 0 (NEUTRA), 1 (BOM)
--   - avg_rating: média das reviews visíveis na escala -1.00 a +1.00
--     (NULL se ainda não existirem reviews visíveis)
--   - qualitative_label: MAU (<= -0.34), NEUTRA, BOM (>= 0.34) ou 'sem_avaliacoes'
--   - reviews_bom / reviews_neutra / reviews_mau: contagem por classificação
--   - is_certified: 1 se existir certificação 'aprovado' para o dataset
-- ------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_dataset_catalog AS
SELECT
    d.dataset_id,
    d.owner_id,
    u.nome AS owner_name,
    u.affiliation AS owner_affiliation,
    d.name,
    d.description,
    d.dataset_version,
    d.visibility,
    d.price,
    d.sample_rate,
    d.device_model,
    d.connection,
    COALESCE(dl.total_downloads, 0) AS downloads,
    COALESCE(rv.review_count, 0) AS review_count,
    ROUND(rv.avg_rating, 2) AS avg_rating,
    COALESCE(rv.reviews_bom, 0) AS reviews_bom,
    COALESCE(rv.reviews_neutra, 0) AS reviews_neutra,
    COALESCE(rv.reviews_mau, 0) AS reviews_mau,
    CASE
        WHEN COALESCE(rv.review_count, 0) = 0 THEN 'sem_avaliacoes'
        WHEN ROUND(rv.avg_rating, 2) <= -0.34 THEN 'mau'
        WHEN ROUND(rv.avg_rating, 2) >= 0.34 THEN 'bom'
        ELSE 'neutro'
    END AS qualitative_label,
    (cert.dataset_id IS NOT NULL) AS is_certified,
    d.created_at,
    d.updated_at
FROM datasets d
JOIN users u ON u.user_id = d.owner_id
LEFT JOIN (
    SELECT DISTINCT dataset_id
    FROM certifications
    WHERE status = 'aprovado'
) cert ON cert.dataset_id = d.dataset_id
LEFT JOIN (
    SELECT dataset_id, COUNT(*) AS total_downloads
    FROM downloads
    GROUP BY dataset_id
) dl ON dl.dataset_id = d.dataset_id
LEFT JOIN (
    SELECT
        dataset_id,
        COUNT(*) AS review_count,
        AVG(rating) AS avg_rating,
        SUM(rating = 1) AS reviews_bom,
        SUM(rating = 0) AS reviews_neutra,
        SUM(rating = -1) AS reviews_mau
    FROM reviews
    WHERE hidden = FALSE
    GROUP BY dataset_id
) rv ON rv.dataset_id = d.dataset_id
WHERE d.status = 'publicado';

-- ------------------------------------------------------------------------------
-- Vista 2: vw_moderation_queue
-- Fila consolidada do Moderador em UNION ALL (certificações, comprovativos, reports).
-- ------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_moderation_queue AS
-- 1. Pedidos de Certificação pendentes
SELECT
    'certification' AS item_type,
    c.cert_id AS item_id,
    d.dataset_id,
    d.name AS dataset_name,
    u.user_id AS requester_id,
    u.nome AS requester_name,
    c.requested_at AS created_at,
    c.status,
    CONCAT('Versão: ', d.dataset_version, ' | Robô: ', LEFT(c.robot_desc, 50)) AS summary
FROM certifications c
JOIN datasets d ON d.dataset_id = c.dataset_id
JOIN users u ON u.user_id = d.owner_id
WHERE c.status = 'pendente'

UNION ALL

-- 2. Comprovativos de acesso pago em validação
SELECT
    'access_proof' AS item_type,
    da.access_id AS item_id,
    d.dataset_id,
    d.name AS dataset_name,
    u.user_id AS requester_id,
    u.nome AS requester_name,
    da.requested_at AS created_at,
    da.status,
    CONCAT('Preço: ', d.price, ' € | Comprovativo: ', COALESCE(da.proof_path, 'N/A')) AS summary
FROM dataset_access da
JOIN datasets d ON d.dataset_id = da.dataset_id
JOIN users u ON u.user_id = da.user_id
WHERE da.status = 'em_validacao'

UNION ALL

-- 3. Denúncias de datasets e sinalizações de utilizadores
SELECT
    'report' AS item_type,
    rep.report_id AS item_id,
    rep.dataset_id,
    COALESCE(d.name, CONCAT('Utilizador: ', tu.nome)) AS dataset_name,
    u.user_id AS requester_id,
    u.nome AS requester_name,
    rep.created_at,
    rep.status,
    CONCAT('Categoria: ', rep.category, ' | ', LEFT(rep.description, 50)) AS summary
FROM reports rep
JOIN users u ON u.user_id = rep.reporter_id
LEFT JOIN datasets d ON d.dataset_id = rep.dataset_id
LEFT JOIN users tu ON tu.user_id = rep.target_user_id
WHERE rep.status IN ('aberto', 'em_analise');

-- ------------------------------------------------------------------------------
-- Vista 3: vw_monthly_downloads
-- Métricas mensais de downloads calculadas sobre downloads (sem tabela extra).
-- ------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_monthly_downloads AS
SELECT
    DATE_FORMAT(dl.downloaded_at, '%Y-%m') AS `year_month`,
    COUNT(*) AS total_downloads,
    COUNT(DISTINCT dl.user_id) AS unique_users,
    COUNT(DISTINCT dl.dataset_id) AS active_datasets
FROM downloads dl
GROUP BY DATE_FORMAT(dl.downloaded_at, '%Y-%m');

-- ------------------------------------------------------------------------------
-- Vista 4: vw_admin_dashboard
-- Métricas do painel global do Administrador (WF 10): utilizadores, datasets,
-- downloads, reports abertos e certificações pendentes.
-- ------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_admin_dashboard AS
SELECT
    (SELECT COUNT(*) FROM users) AS total_users,
    (SELECT COUNT(*) FROM users WHERE FIND_IN_SET('suspenso', flags)) AS suspended_users,
    (SELECT COUNT(*) FROM users WHERE FIND_IN_SET('sinalizado', flags)) AS flagged_users,
    (SELECT COUNT(*) FROM datasets) AS total_datasets,
    (SELECT COUNT(*) FROM datasets WHERE status = 'publicado') AS published_datasets,
    (SELECT COUNT(*) FROM downloads) AS total_downloads,
    (SELECT COUNT(*) FROM reports WHERE status IN ('aberto','em_analise')) AS open_reports,
    (SELECT COUNT(*) FROM certifications WHERE status = 'pendente') AS pending_certifications,
    (SELECT COUNT(*) FROM dataset_access WHERE status = 'em_validacao') AS pending_payments;

-- ------------------------------------------------------------------------------
-- Vista 5: vw_role_distribution
-- Distribuição por role com o total de ATRIBUIÇÕES (não de contas), pois os
-- roles são acumuláveis (SET).
-- ------------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_role_distribution AS
SELECT 'investigador' AS role, COUNT(*) AS total FROM users WHERE FIND_IN_SET('investigador', role)
UNION ALL
SELECT 'contribuidor', COUNT(*) FROM users WHERE FIND_IN_SET('contribuidor', role)
UNION ALL
SELECT 'moderador', COUNT(*) FROM users WHERE FIND_IN_SET('moderador', role)
UNION ALL
SELECT 'admin', COUNT(*) FROM users WHERE FIND_IN_SET('admin', role);
