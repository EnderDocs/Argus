-- ==============================================================================
-- Argus — Sistema de Gestão e Certificação de Datasets de Robótica
-- Ficheiro: db/views.sql
-- Descrição: As 3 Vistas SQL Obrigatórias para Catálogo, Moderação e Métricas
-- Disciplina: Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27
-- ==============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

-- ------------------------------------------------------------------------------
-- Vista 1: vw_dataset_catalog
-- Alimenta a pesquisa rápida (V1), a ficha do dataset (V2) e os rankings (V4).
-- Calcula em SQL o Índice de Confiança (IC = 40*C + 30*R + 30*Q) da versão ativa.
-- ------------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_dataset_catalog AS
SELECT 
    d.id AS dataset_id,
    d.title,
    d.description,
    d.environment,
    d.task,
    d.visibility,
    d.price,
    d.status,
    u.id AS owner_id,
    u.name AS owner_name,
    pt.id AS platform_id,
    pt.code AS platform_code,
    pt.name_pt AS platform_name_pt,
    pt.name_en AS platform_name_en,
    lic.id AS license_id,
    lic.code AS license_code,
    lic.name_pt AS license_name_pt,
    lic.name_en AS license_name_en,
    lv.id AS latest_version_id,
    lv.version_no AS latest_version_no,
    lv.duration_s,
    lv.rows_count,
    COALESCE(dl.total_downloads, 0) AS downloads,
    COALESCE(rv.review_count, 0) AS review_count,
    rv.avg_rating,
    lv.quality_score,
    (cert.version_id IS NOT NULL) AS is_certified,
    ROUND(
        (40 * (cert.version_id IS NOT NULL)) +
        (30 * CASE 
            WHEN COALESCE(rv.review_count, 0) >= 3 THEN (rv.avg_rating + 1) / 2.0 
            ELSE 0.5 
         END) +
        (30 * COALESCE(lv.quality_score, 0)),
        1
    ) AS trust_index,
    d.created_at,
    d.updated_at
FROM datasets d
JOIN users u ON u.id = d.owner_id
JOIN platform_types pt ON pt.id = d.platform_type_id
JOIN licenses lic ON lic.id = d.license_id
JOIN dataset_versions lv ON lv.dataset_id = d.id 
    AND lv.version_no = (
        SELECT MAX(v_sub.version_no) 
        FROM dataset_versions v_sub 
        WHERE v_sub.dataset_id = d.id
    )
LEFT JOIN (
    SELECT DISTINCT version_id 
    FROM certification_requests 
    WHERE status = 'approved'
) cert ON cert.version_id = lv.id
LEFT JOIN (
    SELECT v.dataset_id, COUNT(*) AS total_downloads 
    FROM downloads x 
    JOIN dataset_versions v ON v.id = x.version_id 
    GROUP BY v.dataset_id
) dl ON dl.dataset_id = d.id
LEFT JOIN (
    SELECT 
        dataset_id, 
        COUNT(*) AS review_count, 
        AVG(rating) AS avg_rating 
    FROM reviews 
    WHERE hidden = FALSE 
    GROUP BY dataset_id
) rv ON rv.dataset_id = d.id
WHERE d.status = 'published';

-- ------------------------------------------------------------------------------
-- Vista 2: vw_moderation_queue
-- Unifica as filas de trabalho pendente do Moderador num UNION ALL (M1, M2, M3, M6).
-- Ordenação FIFO recomendada via ORDER BY created_at ASC na consulta.
-- ------------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_moderation_queue AS
-- 1. Pedidos de Certificação Pendentes (M1)
SELECT 
    'certification' AS item_type,
    cr.id AS item_id,
    d.id AS dataset_id,
    d.title AS dataset_title,
    u.id AS requester_id,
    u.name AS requester_name,
    cr.created_at,
    cr.status,
    CONCAT('Versão: v', dv.version_no, ' | Robô: ', LEFT(cr.robot_desc, 50)) AS summary
FROM certification_requests cr
JOIN dataset_versions dv ON dv.id = cr.version_id
JOIN datasets d ON d.id = dv.dataset_id
JOIN users u ON u.id = cr.requested_by
WHERE cr.status IN ('pending', 'under_review')

UNION ALL

-- 2. Comprovativos de Pagamento de Acesso Privado em Validação (M2)
SELECT 
    'access_proof' AS item_type,
    ar.id AS item_id,
    d.id AS dataset_id,
    d.title AS dataset_title,
    u.id AS requester_id,
    u.name AS requester_name,
    ar.created_at,
    ar.status,
    CONCAT('Preço: ', d.price, ' € | Ref: ', COALESCE(ar.payment_ref, 'N/A')) AS summary
FROM access_requests ar
JOIN datasets d ON d.id = ar.dataset_id
JOIN users u ON u.id = ar.requester_id
WHERE ar.status = 'in_validation'

UNION ALL

-- 3. Denúncias de Problemas / Reports Abertos (M3)
SELECT 
    'report' AS item_type,
    rep.id AS item_id,
    d.id AS dataset_id,
    d.title AS dataset_title,
    u.id AS requester_id,
    u.name AS requester_name,
    rep.created_at,
    rep.status,
    CONCAT('Categoria: ', rep.category, ' | ', LEFT(rep.description, 50)) AS summary
FROM reports rep
JOIN datasets d ON d.id = rep.dataset_id
JOIN users u ON u.id = rep.reporter_id
WHERE rep.status IN ('open', 'under_review')

UNION ALL

-- 4. Pedidos / Mensagens Sinalizados para Moderação (M6)
SELECT 
    'inquiry' AS item_type,
    inq.id AS item_id,
    d.id AS dataset_id,
    COALESCE(d.title, '(Pedido geral de dataset)') AS dataset_title,
    u.id AS requester_id,
    u.name AS requester_name,
    inq.created_at,
    inq.status,
    CONCAT('Assunto: ', LEFT(inq.subject, 60)) AS summary
FROM dataset_inquiries inq
LEFT JOIN datasets d ON d.id = inq.dataset_id
JOIN users u ON u.id = inq.sender_id
WHERE inq.status = 'flagged';

-- ------------------------------------------------------------------------------
-- Vista 3: vw_monthly_downloads
-- Agrupamento de downloads por mês para gráficos de métricas (M7 / A4).
-- ------------------------------------------------------------------------------

CREATE OR REPLACE VIEW vw_monthly_downloads AS
SELECT 
    DATE_FORMAT(dl.downloaded_at, '%Y-%m') AS `year_month`,
    YEAR(dl.downloaded_at) AS download_year,
    MONTH(dl.downloaded_at) AS download_month,
    COUNT(*) AS total_downloads,
    COUNT(DISTINCT dl.user_id) AS unique_users,
    COUNT(DISTINCT v.dataset_id) AS active_datasets
FROM downloads dl
JOIN dataset_versions v ON v.id = dl.version_id
GROUP BY 
    DATE_FORMAT(dl.downloaded_at, '%Y-%m'), 
    YEAR(dl.downloaded_at), 
    MONTH(dl.downloaded_at)
ORDER BY `year_month` DESC;
