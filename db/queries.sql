-- ==============================================================================
-- Argus — Sistema de Gestão e Certificação de Datasets de Robótica
-- Ficheiro: db/queries.sql
-- Descrição: Pesquisas SQL (Queries) alinhadas com o modelo oficial de 11 tabelas
-- Disciplina: Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27
-- ==============================================================================

SET NAMES utf8mb4;

-- Q1. Catálogo público de datasets com filtros (ex.: tag 'imu', ordenados por sample_rate DESC)
SELECT
    d.dataset_id,
    d.name,
    u.nome AS owner_name,
    d.sample_rate,
    d.connection,
    d.visibility,
    d.price
FROM datasets d
JOIN users u ON u.user_id = d.owner_id
JOIN dataset_tags dt ON dt.dataset_id = d.dataset_id
JOIN tags t ON t.tag_id = dt.tag_id
WHERE d.status = 'publicado'
  AND t.name = 'imu'
ORDER BY d.sample_rate DESC, d.dataset_id ASC;

-- Q2. Top contribuidores por total de downloads recebidos nos seus datasets
SELECT
    u.user_id,
    u.nome AS contributor_name,
    u.affiliation,
    COUNT(dl.download_id) AS total_downloads_received
FROM users u
JOIN datasets d ON d.owner_id = u.user_id
JOIN downloads dl ON dl.dataset_id = d.dataset_id
WHERE FIND_IN_SET('contribuidor', u.role) > 0
GROUP BY u.user_id, u.nome, u.affiliation
ORDER BY total_downloads_received DESC;

-- Q3. Datasets publicados com avaliação qualitativa e selo de certificação (via vw_dataset_catalog)
SELECT
    dataset_id,
    name,
    owner_name,
    downloads,
    review_count,
    avg_rating,
    qualitative_label,
    is_certified
FROM vw_dataset_catalog
ORDER BY is_certified DESC, avg_rating DESC, downloads DESC;

-- Q4. Fila consolidada de moderação (certificações pendentes, comprovativos e reports abertos)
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

-- Q5. Pedidos de acesso pendentes para datasets privados gratuitos (fila do Contribuidor)
SELECT
    da.access_id,
    d.name AS dataset_name,
    u.nome AS requester_name,
    u.email AS requester_email,
    da.status,
    da.justification,
    da.requested_at
FROM dataset_access da
JOIN datasets d ON d.dataset_id = da.dataset_id
JOIN users u ON u.user_id = da.user_id
WHERE da.status = 'pendente'
  AND d.visibility = 'privado'
  AND d.price = 0.00
ORDER BY da.requested_at ASC;

-- Q6. Datasets com pior avaliação média visível (detetar problemas de qualidade)
SELECT
    d.dataset_id,
    d.name,
    u.nome AS owner_name,
    COUNT(r.review_id) AS total_reviews,
    ROUND(AVG(r.rating), 2) AS avg_rating
FROM datasets d
JOIN users u ON u.user_id = d.owner_id
JOIN reviews r ON r.dataset_id = d.dataset_id
WHERE r.hidden = FALSE
GROUP BY d.dataset_id, d.name, u.nome
HAVING AVG(r.rating) < 0
ORDER BY avg_rating ASC;

-- Q7. Evolução mensal de downloads e utilizadores únicos (via vw_monthly_downloads)
SELECT
    `year_month`,
    total_downloads,
    unique_users,
    active_datasets
FROM vw_monthly_downloads
ORDER BY `year_month` ASC;

-- Q8. Distribuição de roles acumuláveis e resumo global da plataforma
SELECT role, total FROM vw_role_distribution;
SELECT * FROM vw_admin_dashboard;
