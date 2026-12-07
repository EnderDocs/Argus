-- ==============================================================================
-- Argus — Sistema de Gestão e Certificação de Datasets de Robótica
-- Ficheiro: db/schema.sql
-- Descrição: DDL das 11 tabelas em MariaDB 10.11 (conforme db/requirements.txt)
-- Disciplina: Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27
-- ==============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ------------------------------------------------------------------------------
-- Limpeza (Drop) para garantir recriação limpa e idempotente
-- ------------------------------------------------------------------------------
DROP VIEW IF EXISTS vw_monthly_downloads;
DROP VIEW IF EXISTS vw_moderation_queue;
DROP VIEW IF EXISTS vw_dataset_catalog;

-- Limpeza de eventuais tabelas legadas
DROP TABLE IF EXISTS audit_log;
DROP TABLE IF EXISTS user_flags;
DROP TABLE IF EXISTS dataset_inquiries;
DROP TABLE IF EXISTS access_requests;
DROP TABLE IF EXISTS certification_evidence;
DROP TABLE IF EXISTS certification_requests;
DROP TABLE IF EXISTS dataset_channels;
DROP TABLE IF EXISTS dataset_versions;
DROP TABLE IF EXISTS licenses;
DROP TABLE IF EXISTS units;
DROP TABLE IF EXISTS sensor_types;
DROP TABLE IF EXISTS platform_types;
DROP TABLE IF EXISTS user_roles;
DROP TABLE IF EXISTS roles;

-- Limpeza das 11 tabelas oficiais
DROP TABLE IF EXISTS messages;
DROP TABLE IF EXISTS certifications;
DROP TABLE IF EXISTS reports;
DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS downloads;
DROP TABLE IF EXISTS dataset_access;
DROP TABLE IF EXISTS dataset_tags;
DROP TABLE IF EXISTS tags;
DROP TABLE IF EXISTS dataset_sensors;
DROP TABLE IF EXISTS datasets;
DROP TABLE IF EXISTS users;

-- ------------------------------------------------------------------------------
-- 1. Tabela users
-- ------------------------------------------------------------------------------
CREATE TABLE users (
    user_id          BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome             VARCHAR(150) NOT NULL,
    email            VARCHAR(255) NOT NULL,
    password_hash    VARCHAR(255) NOT NULL,
    role             SET('investigador','contribuidor','moderador','admin') NOT NULL DEFAULT 'investigador',
    flags            ENUM('ativo','desativado','suspenso','banido','verificado','sinalizado') NOT NULL DEFAULT 'ativo',
    affiliation      VARCHAR(200) NULL COMMENT 'Equipa, grupo ou instituição (team/group)',
    last_activity_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT 'Base para varredura anual de inatividade',
    created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    UNIQUE KEY uq_users_email (email),
    INDEX idx_users_flags_activity (flags, last_activity_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 2. Tabela datasets
-- ------------------------------------------------------------------------------
CREATE TABLE datasets (
    dataset_id      BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    owner_id        BIGINT UNSIGNED NOT NULL,
    name            VARCHAR(200) NOT NULL,
    description     TEXT NOT NULL,
    dataset_version VARCHAR(100) NOT NULL DEFAULT 'v1.0',
    license         VARCHAR(100) NOT NULL DEFAULT 'CC-BY-4.0',
    visibility      ENUM('publico','privado') NOT NULL DEFAULT 'publico',
    status          ENUM('publicado','escondido','rascunho') NOT NULL DEFAULT 'publicado',
    price           DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    sample_rate     DECIMAL(10,3) NULL COMMENT 'Taxa de amostragem global do dataset (Hz)',
    device_model    VARCHAR(150) NULL,
    connection      ENUM('wired','wireless') NOT NULL DEFAULT 'wired',
    file_path       VARCHAR(500) NOT NULL COMMENT 'Caminho relativo: data/datasets/{user_id}/{dataset_id}/{filename}.csv',
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_datasets_owner
        FOREIGN KEY (owner_id) REFERENCES users(user_id) ON DELETE RESTRICT,
    CONSTRAINT chk_datasets_price CHECK (price >= 0.00),
    CONSTRAINT chk_datasets_sample_rate CHECK (sample_rate IS NULL OR sample_rate > 0),

    INDEX idx_datasets_catalog (status, visibility, created_at),
    INDEX idx_datasets_owner (owner_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 3. Tabela dataset_sensors (1 dataset -> N sensores)
-- ------------------------------------------------------------------------------
CREATE TABLE dataset_sensors (
    sensor_id  BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    dataset_id BIGINT UNSIGNED NOT NULL,
    model      VARCHAR(120) NOT NULL,
    position   VARCHAR(120) NOT NULL,
    details    TEXT NULL,

    CONSTRAINT fk_sensors_dataset
        FOREIGN KEY (dataset_id) REFERENCES datasets(dataset_id) ON DELETE CASCADE,

    INDEX idx_sensors_dataset (dataset_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 4. Tabela tags (inclui plataformas adicionadas pelo utilizador)
-- ------------------------------------------------------------------------------
CREATE TABLE tags (
    tag_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name   VARCHAR(60) NOT NULL,

    UNIQUE KEY uq_tags_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 5. Tabela dataset_tags (M:N)
-- ------------------------------------------------------------------------------
CREATE TABLE dataset_tags (
    dataset_id BIGINT UNSIGNED NOT NULL,
    tag_id     BIGINT UNSIGNED NOT NULL,

    PRIMARY KEY (dataset_id, tag_id),
    CONSTRAINT fk_dataset_tags_dataset
        FOREIGN KEY (dataset_id) REFERENCES datasets(dataset_id) ON DELETE CASCADE,
    CONSTRAINT fk_dataset_tags_tag
        FOREIGN KEY (tag_id) REFERENCES tags(tag_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 6. Tabela dataset_access (pedido + concessão na mesma linha; sem revogação)
-- ------------------------------------------------------------------------------
CREATE TABLE dataset_access (
    access_id     BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    dataset_id    BIGINT UNSIGNED NOT NULL,
    user_id       BIGINT UNSIGNED NOT NULL,
    status        ENUM('pendente','em_validacao','aprovado','rejeitado') NOT NULL DEFAULT 'pendente',
    justification TEXT NOT NULL,
    proof_path    VARCHAR(500) NULL COMMENT 'Comprovativo em /data/payments quando price > 0',
    requested_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    decided_by    BIGINT UNSIGNED NULL,
    decided_at    DATETIME NULL,
    decision_note TEXT NULL,

    CONSTRAINT fk_access_dataset
        FOREIGN KEY (dataset_id) REFERENCES datasets(dataset_id) ON DELETE CASCADE,
    CONSTRAINT fk_access_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_access_decided_by
        FOREIGN KEY (decided_by) REFERENCES users(user_id) ON DELETE SET NULL,

    UNIQUE KEY uq_access_dataset_user (dataset_id, user_id),
    INDEX idx_access_status (status, requested_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 7. Tabela downloads (suporta métricas mensais e elegibilidade de reviews)
-- ------------------------------------------------------------------------------
CREATE TABLE downloads (
    download_id   BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    dataset_id    BIGINT UNSIGNED NOT NULL,
    user_id       BIGINT UNSIGNED NOT NULL,
    downloaded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_downloads_dataset
        FOREIGN KEY (dataset_id) REFERENCES datasets(dataset_id) ON DELETE CASCADE,
    CONSTRAINT fk_downloads_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,

    INDEX idx_downloads_dataset_date (dataset_id, downloaded_at),
    INDEX idx_downloads_user (user_id, dataset_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 8. Tabela reviews (-1 = Mau, 0 = Neutro, 1 = Bom)
-- ------------------------------------------------------------------------------
CREATE TABLE reviews (
    review_id  BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    dataset_id BIGINT UNSIGNED NOT NULL,
    user_id    BIGINT UNSIGNED NOT NULL,
    rating     TINYINT NOT NULL,
    comment    VARCHAR(500) NULL,
    hidden     BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_reviews_dataset
        FOREIGN KEY (dataset_id) REFERENCES datasets(dataset_id) ON DELETE CASCADE,
    CONSTRAINT fk_reviews_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT chk_reviews_rating CHECK (rating IN (-1, 0, 1)),

    UNIQUE KEY uq_reviews_dataset_user (dataset_id, user_id),
    INDEX idx_reviews_dataset_visible (dataset_id, hidden)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 9. Tabela reports (denúncias de datasets e sinalizações de utilizadores)
-- ------------------------------------------------------------------------------
CREATE TABLE reports (
    report_id       BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    reporter_id     BIGINT UNSIGNED NOT NULL,
    dataset_id      BIGINT UNSIGNED NULL,
    target_user_id  BIGINT UNSIGNED NULL,
    category        ENUM('ficheiro_corrompido','metadados_incorretos','dados_falsos','privacidade','comportamento') NOT NULL,
    description     TEXT NOT NULL,
    status          ENUM('aberto','em_analise','resolvido','rejeitado') NOT NULL DEFAULT 'aberto',
    resolved_by     BIGINT UNSIGNED NULL,
    resolved_at     DATETIME NULL,
    resolution_note TEXT NULL,
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_reports_reporter
        FOREIGN KEY (reporter_id) REFERENCES users(user_id) ON DELETE RESTRICT,
    CONSTRAINT fk_reports_dataset
        FOREIGN KEY (dataset_id) REFERENCES datasets(dataset_id) ON DELETE CASCADE,
    CONSTRAINT fk_reports_target_user
        FOREIGN KEY (target_user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_reports_resolved_by
        FOREIGN KEY (resolved_by) REFERENCES users(user_id) ON DELETE SET NULL,
    CONSTRAINT chk_reports_target CHECK (dataset_id IS NOT NULL OR target_user_id IS NOT NULL),

    INDEX idx_reports_status (status, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 10. Tabela certifications (selo anti-IA / origem física real validado por moderador)
-- ------------------------------------------------------------------------------
CREATE TABLE certifications (
    cert_id           BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    dataset_id        BIGINT UNSIGNED NOT NULL,
    status            ENUM('pendente','aprovado','rejeitado') NOT NULL DEFAULT 'pendente',
    robot_desc        TEXT NOT NULL,
    env_desc          TEXT NOT NULL,
    evidence_path     VARCHAR(500) NULL COMMENT 'Evidências em /data/evidence/',
    requested_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    decided_by        BIGINT UNSIGNED NULL,
    decided_at        DATETIME NULL,
    decision_note     TEXT NULL,
    active_dataset_id BIGINT UNSIGNED GENERATED ALWAYS AS (
        CASE WHEN status = 'pendente' THEN dataset_id ELSE NULL END
    ) STORED,

    CONSTRAINT fk_cert_dataset
        FOREIGN KEY (dataset_id) REFERENCES datasets(dataset_id) ON DELETE CASCADE,
    CONSTRAINT fk_cert_decided_by
        FOREIGN KEY (decided_by) REFERENCES users(user_id) ON DELETE SET NULL,

    UNIQUE KEY uq_cert_pending_dataset (active_dataset_id),
    INDEX idx_cert_dataset_status (dataset_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 11. Tabela messages (I5/C5; thread através de parent_id)
-- ------------------------------------------------------------------------------
CREATE TABLE messages (
    message_id  BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    dataset_id  BIGINT UNSIGNED NOT NULL,
    sender_id   BIGINT UNSIGNED NOT NULL,
    receiver_id BIGINT UNSIGNED NOT NULL,
    parent_id   BIGINT UNSIGNED NULL,
    body        TEXT NOT NULL,
    created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    read_at     DATETIME NULL,

    CONSTRAINT fk_messages_dataset
        FOREIGN KEY (dataset_id) REFERENCES datasets(dataset_id) ON DELETE CASCADE,
    CONSTRAINT fk_messages_sender
        FOREIGN KEY (sender_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_messages_receiver
        FOREIGN KEY (receiver_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_messages_parent
        FOREIGN KEY (parent_id) REFERENCES messages(message_id) ON DELETE CASCADE,
    CONSTRAINT chk_messages_participants CHECK (sender_id <> receiver_id),

    INDEX idx_messages_thread (dataset_id, parent_id, created_at),
    INDEX idx_messages_receiver (receiver_id, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;
