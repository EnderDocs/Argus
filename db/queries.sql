-- ==============================================================================
-- Argus — Sistema de Gestão e Certificação de Datasets de Robótica
-- Ficheiro: db/queries.sql
-- Descrição: As 8 Pesquisas de Negócio em SQL Exigidas pelo Guião de Avaliação
-- Disciplina: Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27
-- ==============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

-- ------------------------------------------------------------------------------
-- Q1: Datasets publicados (versão mais recente) com giroscópio e acelerómetro >= 100 Hz
-- Técnica SQL: INNER JOINs, subconsulta de versão mais recente, GROUP BY, HAVING COUNT(DISTINCT ...) = 2
-- ------------------------------------------------------------------------------
SELECT 
    d.id, 
    d.title, 
    u.name AS owner_name, 
    pt.name_pt AS platform
FROM datasets d
JOIN users u ON u.id = d.owner_id
JOIN platform_types pt ON pt.id = d.platform_type_id
JOIN dataset_versions dv ON dv.dataset_id = d.id
    AND dv.version_no = (
        SELECT MAX(v_sub.version_no)
        FROM dataset_versions v_sub
        WHERE v_sub.dataset_id = d.id
    )
JOIN dataset_sensors ds ON ds.version_id = dv.id
JOIN sensor_types st ON st.id = ds.sensor_type_id
WHERE d.status = 'published'
  AND st.code IN ('gyroscope', 'accelerometer')
  AND ds.sample_rate_hz >= 100.00
GROUP BY d.id, d.title, u.name, pt.name_pt
HAVING COUNT(DISTINCT st.code) = 2;

-- ------------------------------------------------------------------------------
-- Q2: Dez contribuidores com mais downloads totais recebidos
-- Técnica SQL: JOIN, COUNT(*), GROUP BY, ORDER BY DESC, LIMIT 10
-- ------------------------------------------------------------------------------
SELECT 
    u.id AS user_id, 
    u.name AS contributor_name, 
    u.affiliation, 
    COUNT(dl.id) AS total_downloads_received
FROM users u
JOIN datasets d ON d.owner_id = u.id
JOIN dataset_versions dv ON dv.dataset_id = d.id
JOIN downloads dl ON dl.version_id = dv.id
GROUP BY u.id, u.name, u.affiliation
ORDER BY total_downloads_received DESC
LIMIT 10;

-- ------------------------------------------------------------------------------
-- Q3: Datasets certificados (versão mais recente) agrupados por plataforma robótica
-- Técnica SQL: JOIN, COUNT(DISTINCT ...), GROUP BY
-- ------------------------------------------------------------------------------
SELECT 
    pt.id AS platform_id, 
    pt.name_pt AS platform_name, 
    COUNT(DISTINCT d.id) AS certified_datasets_count
FROM platform_types pt
JOIN datasets d ON d.platform_type_id = pt.id
JOIN dataset_versions dv ON dv.dataset_id = d.id
    AND dv.version_no = (
        SELECT MAX(v_sub.version_no)
        FROM dataset_versions v_sub
        WHERE v_sub.dataset_id = d.id
    )
JOIN certification_requests cr ON cr.version_id = dv.id
WHERE cr.status = 'approved' 
  AND d.status = 'published'
GROUP BY pt.id, pt.name_pt
ORDER BY certified_datasets_count DESC;

-- ------------------------------------------------------------------------------
-- Q4: Fila de moderação ordenada por antiguidade (FIFO)
-- Técnica SQL: Consulta sobre Vista com UNION ALL (certificações, comprovativos, reports, mensagens)
-- ------------------------------------------------------------------------------
SELECT 
    item_type, 
    item_id, 
    dataset_title, 
    requester_name, 
    created_at, 
    status,
    summary
FROM vw_moderation_queue
ORDER BY created_at ASC;

-- ------------------------------------------------------------------------------
-- Q5: Pedidos de acesso pendentes aos datasets de um dado contribuidor (C4)
-- Técnica SQL: JOIN, WHERE com múltiplos filtros por estado e dono
-- ------------------------------------------------------------------------------
SELECT 
    ar.id AS request_id, 
    d.title AS dataset_title, 
    d.price, 
    requester.name AS requester_name, 
    requester.email AS requester_email, 
    ar.status,
    ar.message, 
    ar.created_at
FROM access_requests ar
JOIN datasets d ON d.id = ar.dataset_id
JOIN users requester ON requester.id = ar.requester_id
WHERE d.owner_id = 3 -- Exemplo: ID do Contribuidor Rui
  AND ar.status IN ('pending', 'in_validation')
ORDER BY ar.created_at ASC;

-- ------------------------------------------------------------------------------
-- Q6: Datasets com 5 ou mais reviews visíveis e média de avaliação negativa
-- Técnica SQL: JOIN com HAVING e agregação
-- ------------------------------------------------------------------------------
SELECT 
    d.id, 
    d.title, 
    u.name AS owner_name, 
    COUNT(r.id) AS total_reviews, 
    ROUND(AVG(r.rating), 2) AS average_rating
FROM datasets d
JOIN users u ON u.id = d.owner_id
JOIN reviews r ON r.dataset_id = d.id
WHERE r.hidden = FALSE
GROUP BY d.id, d.title, u.name
HAVING COUNT(r.id) >= 5 
   AND AVG(r.rating) < 0.00;

-- ------------------------------------------------------------------------------
-- Q7: Downloads por mês nos últimos 12 meses
-- Técnica SQL: Consulta sobre a Vista vw_monthly_downloads com filtro temporal
-- ------------------------------------------------------------------------------
SELECT 
    `year_month`, 
    total_downloads, 
    unique_users, 
    active_datasets
FROM vw_monthly_downloads
WHERE `year_month` >= DATE_FORMAT(DATE_SUB(NOW(), INTERVAL 12 MONTH), '%Y-%m')
ORDER BY `year_month` ASC;

-- ------------------------------------------------------------------------------
-- Q8: Utilizadores que descarregaram um dataset e nunca o avaliaram
-- Técnica SQL: NOT EXISTS correlacionado
-- ------------------------------------------------------------------------------
SELECT DISTINCT 
    u.id AS user_id, 
    u.name, 
    u.email, 
    d.id AS dataset_id, 
    d.title AS dataset_title
FROM users u
JOIN downloads dl ON dl.user_id = u.id
JOIN dataset_versions dv ON dv.id = dl.version_id
JOIN datasets d ON d.id = dv.dataset_id
WHERE NOT EXISTS (
    SELECT 1 
    FROM reviews r 
    WHERE r.dataset_id = d.id 
      AND r.user_id = u.id
)
ORDER BY u.name ASC, d.id ASC;
