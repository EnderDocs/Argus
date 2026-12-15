-- ==============================================================================
-- Argus — Sistema de Gestão e Certificação de Datasets de Robótica
-- Ficheiro: db/queries.sql
-- Descrição: Pesquisas de Negócio SQL adaptadas ao modelo de 11 tabelas
-- Disciplina: Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27
-- ==============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;

-- ------------------------------------------------------------------------------
-- Q1: Datasets publicados com tag 'imu' e sample_rate >= 100 Hz
-- ------------------------------------------------------------------------------
SELECT
    d.dataset_id,
    d.name,
    u.nome AS owner_name,
    d.sample_rate,
    d.connection
FROM datasets d
JOIN users u ON u.user_id = d.owner_id
JOIN dataset_tags dt ON dt.dataset_id = d.dataset_id
JOIN tags t ON t.tag_id = dt.tag_id
WHERE d.status = 'publicado'
  AND t.name = 'imu'
  AND d.sample_rate >= 100.000
ORDER BY d.sample_rate DESC;

-- ------------------------------------------------------------------------------
-- Q2: Top 10 contribuidores com mais downloads recebidos
-- ------------------------------------------------------------------------------
SELECT
    u.user_id,
    u.nome AS contributor_name,
    u.affiliation,
    COUNT(dl.download_id) AS total_downloads_received
FROM users u
JOIN datasets d ON d.owner_id = u.user_id
JOIN downloads dl ON dl.dataset_id = d.dataset_id
GROUP BY u.user_id, u.nome, u.affiliation
ORDER BY total_downloads_received DESC
LIMIT 10;

-- ------------------------------------------------------------------------------
-- Q3: Datasets certificados agrupados por tipo de conexão (wired/wireless)
-- ------------------------------------------------------------------------------
SELECT
    d.connection,
    COUNT(DISTINCT d.dataset_id) AS certified_datasets_count
FROM datasets d
JOIN certifications c ON c.dataset_id = d.dataset_id
WHERE c.status = 'aprovado'
  AND d.status = 'publicado'
GROUP BY d.connection
ORDER BY certified_datasets_count DESC;

-- ------------------------------------------------------------------------------
-- Q4: Fila consolidada de moderação ordenada por antiguidade (FIFO)
-- ------------------------------------------------------------------------------
SELECT
    item_type,
    item_id,
    dataset_name,
    requester_name,
    created_at,
    status,
    summary
FROM vw_moderation_queue
ORDER BY created_at ASC;

-- ------------------------------------------------------------------------------
-- Q5: Pedidos de acesso pendentes nos datasets de um contribuidor
--     @owner_id = id do contribuidor autenticado (substituir pelo valor real)
-- ------------------------------------------------------------------------------
SET @owner_id = 3;

SELECT
    da.access_id,
    d.name AS dataset_name,
    d.price,
    req.nome AS requester_name,
    req.email AS requester_email,
    da.status,
    da.justification,
    da.requested_at
FROM dataset_access da
JOIN datasets d ON d.dataset_id = da.dataset_id
JOIN users req ON req.user_id = da.user_id
WHERE d.owner_id = @owner_id
  AND da.status IN ('pendente', 'em_validacao')
ORDER BY da.requested_at ASC;

-- ------------------------------------------------------------------------------
-- Q6: Datasets com 3+ reviews visíveis e média qualitativa baixa (MAU <= -0.34)
-- ------------------------------------------------------------------------------
SELECT
    d.dataset_id,
    d.name,
    u.nome AS owner_name,
    COUNT(r.review_id) AS total_reviews,
    ROUND(AVG(r.rating), 2) AS avg_rating,
    CASE
        WHEN ROUND(AVG(r.rating), 2) <= -0.34 THEN 'mau'
        WHEN ROUND(AVG(r.rating), 2) >= 0.34 THEN 'bom'
        ELSE 'neutro'
    END AS qualitative_label
FROM datasets d
JOIN users u ON u.user_id = d.owner_id
JOIN reviews r ON r.dataset_id = d.dataset_id
WHERE r.hidden = FALSE
GROUP BY d.dataset_id, d.name, u.nome
HAVING COUNT(r.review_id) >= 3
   AND ROUND(AVG(r.rating), 2) <= -0.34;

-- ------------------------------------------------------------------------------
-- Q7: Downloads mensais nos últimos 12 meses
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
-- Q8: Utilizadores sinalizados pelo moderador à espera de decisão do admin
--     (flag 'sinalizado'; a suspensão é competência exclusiva do admin — RN-25)
-- ------------------------------------------------------------------------------
SELECT
    u.user_id,
    u.nome,
    u.email,
    u.role,
    u.flags,
    COUNT(rep.report_id) AS reports_abertos
FROM users u
LEFT JOIN reports rep
       ON rep.target_user_id = u.user_id
      AND rep.status IN ('aberto', 'em_analise')
WHERE FIND_IN_SET('sinalizado', u.flags) > 0
GROUP BY u.user_id, u.nome, u.email, u.role, u.flags
ORDER BY reports_abertos DESC, u.nome ASC;
