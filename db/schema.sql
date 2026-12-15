-- ==============================================================================
-- Argus — Sistema de Gestão e Certificação de Datasets de Robótica
-- Ficheiro: db/schema.sql
-- Descrição: DDL das 11 tabelas em MariaDB 11.8 (conforme db/requirements.txt)
-- Disciplina: Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27
-- ==============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ------------------------------------------------------------------------------
-- Limpeza das 11 tabelas oficiais (ordem inversa das dependências)
-- ------------------------------------------------------------------------------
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
    user_id          BIGINT AUTO_INCREMENT PRIMARY KEY,
    nome             VARCHAR(150) NOT NULL,
    email            VARCHAR(255) NOT NULL,
    password_hash    VARCHAR(255) NOT NULL,
    role             SET('investigador','contribuidor','moderador','admin') NOT NULL DEFAULT 'investigador',
    flags            SET('suspenso','banido','verificado','sinalizado') NOT NULL DEFAULT '',
    affiliation      VARCHAR(200) NULL COMMENT 'Equipa, grupo ou instituição (team/group)',
    created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_login       DATETIME NULL COMMENT 'Preenchido pelo Django (AbstractBaseUser)',

    UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 2. Tabela datasets
-- ------------------------------------------------------------------------------
CREATE TABLE datasets (
    dataset_id      BIGINT AUTO_INCREMENT PRIMARY KEY,
    owner_id        BIGINT NOT NULL,
    name            VARCHAR(200) NOT NULL,
    description     TEXT NOT NULL,
    dataset_version VARCHAR(100) NOT NULL DEFAULT 'v1.0' COMMENT 'Versão indicada pelo utilizador (informativa)',
    visibility      ENUM('publico','privado') NOT NULL DEFAULT 'publico',
    status          ENUM('publicado','escondido','rascunho') NOT NULL DEFAULT 'publicado',
    price           DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    sample_rate     DECIMAL(10,3) NULL COMMENT 'Taxa de amostragem global do dataset (Hz)',
    device_model    VARCHAR(150) NULL,
    connection      ENUM('wired','wireless') NOT NULL DEFAULT 'wired',
    file_path       VARCHAR(500) NOT NULL COMMENT 'Caminho relativo: storage/datasets/{user_id}/{dataset_id}/{filename}.csv',
    preview_json    JSON NULL COMMENT 'Amostra da série temporal gerada no upload (preview_json)',
    created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_datasets_owner
        FOREIGN KEY (owner_id) REFERENCES users(user_id) ON DELETE RESTRICT,
    CONSTRAINT chk_datasets_price CHECK (price >= 0.00),
    CONSTRAINT chk_datasets_public_price CHECK (visibility = 'privado' OR price = 0.00),
    CONSTRAINT chk_datasets_sample_rate CHECK (sample_rate IS NULL OR sample_rate > 0),

    INDEX idx_datasets_catalog (status, visibility, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 3. Tabela dataset_sensors (1 dataset -> N sensores)
-- ------------------------------------------------------------------------------
CREATE TABLE dataset_sensors (
    sensor_id  BIGINT AUTO_INCREMENT PRIMARY KEY,
    dataset_id BIGINT NOT NULL,
    model      VARCHAR(120) NOT NULL,
    position   VARCHAR(120) NOT NULL,
    details    TEXT NULL,

    CONSTRAINT fk_sensors_dataset
        FOREIGN KEY (dataset_id) REFERENCES datasets(dataset_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 4. Tabela tags (taxonomia aberta; exceção à regra de não usar tabela própria)
-- ------------------------------------------------------------------------------
CREATE TABLE tags (
    tag_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name   VARCHAR(60) NOT NULL,

    UNIQUE KEY uq_tags_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 5. Tabela dataset_tags (M:N)
-- ------------------------------------------------------------------------------
CREATE TABLE dataset_tags (
    dataset_id BIGINT NOT NULL,
    tag_id     BIGINT NOT NULL,

    PRIMARY KEY (dataset_id, tag_id),
    CONSTRAINT fk_dataset_tags_dataset
        FOREIGN KEY (dataset_id) REFERENCES datasets(dataset_id) ON DELETE CASCADE,
    CONSTRAINT fk_dataset_tags_tag
        FOREIGN KEY (tag_id) REFERENCES tags(tag_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 6. Tabela dataset_access (pedido + concessão na mesma linha; o workflow é o status)
--    'pendente' -> decidido pelo contribuidor (price = 0)
--    'em_validacao' -> decidido pelo moderador (price > 0)
--    A nota de decisão é obrigatória quando o pedido é decidido (RN-24).
-- ------------------------------------------------------------------------------
CREATE TABLE dataset_access (
    access_id     BIGINT AUTO_INCREMENT PRIMARY KEY,
    dataset_id    BIGINT NOT NULL,
    user_id       BIGINT NOT NULL,
    status        ENUM('pendente','em_validacao','aprovado','rejeitado') NOT NULL DEFAULT 'pendente',
    justification TEXT NOT NULL,
    proof_path    VARCHAR(500) NULL COMMENT 'Comprovativo em storage/payments quando price > 0',
    requested_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    decided_by    BIGINT NULL,
    decided_at    DATETIME NULL,
    decision_note TEXT NULL,

    CONSTRAINT fk_access_dataset
        FOREIGN KEY (dataset_id) REFERENCES datasets(dataset_id) ON DELETE CASCADE,
    CONSTRAINT fk_access_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_access_decided_by
        FOREIGN KEY (decided_by) REFERENCES users(user_id) ON DELETE SET NULL,
    CONSTRAINT chk_access_decision CHECK (
        status IN ('pendente','em_validacao')
        OR (decision_note IS NOT NULL AND TRIM(decision_note) <> '')
    ),

    UNIQUE KEY uq_access_dataset_user (dataset_id, user_id),
    INDEX idx_access_status (status, requested_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Um dataset público nunca gera pedidos de acesso (RN: acesso só para privados).
DELIMITER $$
CREATE TRIGGER trg_access_only_private
BEFORE INSERT ON dataset_access
FOR EACH ROW
BEGIN
    IF (SELECT visibility FROM datasets WHERE dataset_id = NEW.dataset_id) = 'publico' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Datasets publicos nao geram pedidos de acesso';
    END IF;
END$$
DELIMITER ;

-- ------------------------------------------------------------------------------
-- 7. Tabela downloads (evento; permite métricas mensais)
-- ------------------------------------------------------------------------------
CREATE TABLE downloads (
    download_id   BIGINT AUTO_INCREMENT PRIMARY KEY,
    dataset_id    BIGINT NOT NULL,
    user_id       BIGINT NOT NULL,
    downloaded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_downloads_dataset
        FOREIGN KEY (dataset_id) REFERENCES datasets(dataset_id) ON DELETE CASCADE,
    CONSTRAINT fk_downloads_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,

    INDEX idx_downloads_dataset_date (dataset_id, downloaded_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 8. Tabela reviews (-1 = Mau, 0 = Neutro, 1 = Bom)
-- ------------------------------------------------------------------------------
CREATE TABLE reviews (
    review_id  BIGINT AUTO_INCREMENT PRIMARY KEY,
    dataset_id BIGINT NOT NULL,
    user_id    BIGINT NOT NULL,
    rating     TINYINT NOT NULL COMMENT '-1 = mau, 0 = neutro, 1 = bom',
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
    report_id       BIGINT AUTO_INCREMENT PRIMARY KEY,
    reporter_id     BIGINT NOT NULL,
    dataset_id      BIGINT NULL,
    target_user_id  BIGINT NULL,
    category        ENUM('ficheiro_corrompido','metadados_incorretos','dados_falsos','privacidade','comportamento') NOT NULL,
    description     TEXT NOT NULL,
    status          ENUM('aberto','em_analise','resolvido','rejeitado') NOT NULL DEFAULT 'aberto',
    resolved_by     BIGINT NULL,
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
--     RN-09 (um pedido pendente por dataset) é garantida na BD pela coluna gerada
--     pending_dataset_id + UNIQUE (NULL não colide, logo só restringe os pendentes).
-- ------------------------------------------------------------------------------
CREATE TABLE certifications (
    cert_id       BIGINT AUTO_INCREMENT PRIMARY KEY,
    dataset_id    BIGINT NOT NULL,
    status        ENUM('pendente','aprovado','rejeitado') NOT NULL DEFAULT 'pendente',
    robot_desc    TEXT NOT NULL,
    env_desc      TEXT NOT NULL,
    evidence_path VARCHAR(500) NULL COMMENT 'Evidências em storage/evidence/',
    requested_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    decided_by    BIGINT NULL,
    decided_at    DATETIME NULL,
    decision_note TEXT NULL,
    -- Coluna gerada: garante no máximo 1 pedido pendente por dataset (RN-09).
    pending_dataset_id BIGINT
        AS (CASE WHEN status = 'pendente' THEN dataset_id ELSE NULL END) PERSISTENT,

    CONSTRAINT fk_cert_dataset
        FOREIGN KEY (dataset_id) REFERENCES datasets(dataset_id) ON DELETE CASCADE,
    CONSTRAINT fk_cert_decided_by
        FOREIGN KEY (decided_by) REFERENCES users(user_id) ON DELETE SET NULL,
    CONSTRAINT chk_cert_decision CHECK (
        status = 'pendente'
        OR (decision_note IS NOT NULL AND TRIM(decision_note) <> '')
    ),

    UNIQUE KEY uq_cert_pending_dataset (pending_dataset_id),
    INDEX idx_cert_dataset_status (dataset_id, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 11. Tabela messages (I5/C5; conversa user-to-user, thread via parent_id)
--     O dataset é apenas contexto da mensagem e pode mudar ao longo da conversa.
-- ------------------------------------------------------------------------------
CREATE TABLE messages (
    message_id  BIGINT AUTO_INCREMENT PRIMARY KEY,
    dataset_id  BIGINT NULL COMMENT 'Dataset em contexto (opcional; pode mudar entre mensagens)',
    sender_id   BIGINT NOT NULL,
    receiver_id BIGINT NOT NULL,
    parent_id   BIGINT NULL,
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

    INDEX idx_messages_pair (sender_id, receiver_id, created_at),
    INDEX idx_messages_receiver (receiver_id, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;
