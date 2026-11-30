SET NAMES utf8mb4;

SET CHARACTER SET utf8mb4;

SET FOREIGN_KEY_CHECKS = 0;

-- ------------------------------------------------------------------------------
-- Limpeza (Drop) para garantir recriação limpa e idempotente
-- ------------------------------------------------------------------------------
DROP TABLE IF EXISTS audit_log;

DROP TABLE IF EXISTS user_flags;

DROP TABLE IF EXISTS dataset_inquiries;

DROP TABLE IF EXISTS reports;

DROP TABLE IF EXISTS reviews;

DROP TABLE IF EXISTS downloads;

DROP TABLE IF EXISTS dataset_access;

DROP TABLE IF EXISTS access_requests;

DROP TABLE IF EXISTS certification_evidence;

DROP TABLE IF EXISTS certification_requests;

DROP TABLE IF EXISTS dataset_channels;

DROP TABLE IF EXISTS dataset_sensors;

DROP TABLE IF EXISTS dataset_versions;

DROP TABLE IF EXISTS dataset_tags;

DROP TABLE IF EXISTS tags;

DROP TABLE IF EXISTS datasets;

DROP TABLE IF EXISTS licenses;

DROP TABLE IF EXISTS units;

DROP TABLE IF EXISTS sensor_types;

DROP TABLE IF EXISTS platform_types;

DROP TABLE IF EXISTS user_roles;

DROP TABLE IF EXISTS roles;

DROP TABLE IF EXISTS users;

-- ------------------------------------------------------------------------------
-- 1. Utilizadores, Papéis e Autenticação (RN-01, RN-02, RN-16, RN-17, RN-20)
-- ------------------------------------------------------------------------------

CREATE TABLE users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    affiliation VARCHAR(200) NULL,
    language VARCHAR(5) NOT NULL DEFAULT 'pt' CHECK (language IN ('pt', 'en')),
    status VARCHAR(20) NOT NULL DEFAULT 'active' CHECK (
        status IN (
            'active',
            'suspended',
            'inactive'
        )
    ),
    failed_logins INT NOT NULL DEFAULT 0 CHECK (failed_logins >= 0),
    locked_until DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_users_status (status)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE roles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(30) NOT NULL UNIQUE,
    name_pt VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    description VARCHAR(255) NULL
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE user_roles (
    user_id BIGINT NOT NULL,
    role_id INT NOT NULL,
    assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    assigned_by BIGINT NULL,
    PRIMARY KEY (user_id, role_id),
    CONSTRAINT fk_ur_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_ur_role FOREIGN KEY (role_id) REFERENCES roles (id) ON DELETE RESTRICT,
    CONSTRAINT fk_ur_assigned_by FOREIGN KEY (assigned_by) REFERENCES users (id) ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 2. Catálogos Oficiais de Referência (A5 - Administrador)
-- ------------------------------------------------------------------------------

CREATE TABLE platform_types (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    name_pt VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE sensor_types (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    name_pt VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE units (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(30) NOT NULL UNIQUE,
    name_pt VARCHAR(100) NOT NULL,
    name_en VARCHAR(100) NOT NULL,
    symbol VARCHAR(20) NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE licenses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    name_pt VARCHAR(150) NOT NULL,
    name_en VARCHAR(150) NOT NULL,
    url VARCHAR(255) NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE tags (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    official BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 3. Datasets e Séries Temporais (RN-03 a RN-05, RN-19, C1, C2, C6)
-- ------------------------------------------------------------------------------

CREATE TABLE datasets (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    owner_id BIGINT NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    platform_type_id INT NOT NULL,
    license_id INT NOT NULL,
    environment VARCHAR(100) NULL,
    task VARCHAR(100) NULL,
    visibility VARCHAR(20) NOT NULL DEFAULT 'public' CHECK (
        visibility IN ('public', 'private')
    ),
    price DECIMAL(10, 2) NOT NULL DEFAULT 0.00 CHECK (price >= 0.00),
    payment_info TEXT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'published' CHECK (
        status IN (
            'draft',
            'published',
            'unpublished'
        )
    ),
    unpublish_reason TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_ds_owner FOREIGN KEY (owner_id) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_ds_platform FOREIGN KEY (platform_type_id) REFERENCES platform_types (id) ON DELETE RESTRICT,
    CONSTRAINT fk_ds_license FOREIGN KEY (license_id) REFERENCES licenses (id) ON DELETE RESTRICT,
    INDEX idx_ds_owner (owner_id),
    INDEX idx_ds_status (status),
    INDEX idx_ds_visibility (visibility),
    INDEX idx_ds_created (created_at)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE dataset_tags (
    dataset_id BIGINT NOT NULL,
    tag_id BIGINT NOT NULL,
    PRIMARY KEY (dataset_id, tag_id),
    CONSTRAINT fk_dt_dataset FOREIGN KEY (dataset_id) REFERENCES datasets (id) ON DELETE CASCADE,
    CONSTRAINT fk_dt_tag FOREIGN KEY (tag_id) REFERENCES tags (id) ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE dataset_versions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    dataset_id BIGINT NOT NULL,
    version_no INT NOT NULL CHECK (version_no >= 1),
    changelog TEXT NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    sha256 CHAR(64) NOT NULL,
    file_size_bytes BIGINT NOT NULL DEFAULT 0 CHECK (file_size_bytes >= 0),
    rows_count BIGINT NOT NULL DEFAULT 0 CHECK (rows_count >= 0),
    duration_s DECIMAL(10, 3) NOT NULL DEFAULT 0.000 CHECK (duration_s >= 0.000),
    quality_score DECIMAL(3, 2) NULL CHECK (
        quality_score BETWEEN 0.00 AND 1.00
    ),
    quality_report JSON NULL,
    preview_json JSON NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_dv_dataset_version UNIQUE (dataset_id, version_no),
    CONSTRAINT fk_dv_dataset FOREIGN KEY (dataset_id) REFERENCES datasets (id) ON DELETE RESTRICT,
    INDEX idx_dv_sha256 (sha256)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE dataset_sensors (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    version_id BIGINT NOT NULL,
    sensor_type_id INT NOT NULL,
    sample_rate_hz DECIMAL(10, 2) NOT NULL CHECK (sample_rate_hz > 0),
    unit_id INT NOT NULL,
    mount_position VARCHAR(100) NOT NULL,
    connection VARCHAR(20) NOT NULL CHECK (
        connection IN ('wired', 'wireless')
    ),
    model VARCHAR(100) NULL,
    calib_notes TEXT NULL,
    CONSTRAINT fk_sen_version FOREIGN KEY (version_id) REFERENCES dataset_versions (id) ON DELETE RESTRICT,
    CONSTRAINT fk_sen_type FOREIGN KEY (sensor_type_id) REFERENCES sensor_types (id) ON DELETE RESTRICT,
    CONSTRAINT fk_sen_unit FOREIGN KEY (unit_id) REFERENCES units (id) ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE dataset_channels (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    dataset_sensor_id BIGINT NOT NULL,
    column_name VARCHAR(100) NOT NULL,
    channel_index INT NOT NULL CHECK (channel_index >= 1),
    CONSTRAINT uq_ch_sensor_col UNIQUE (
        dataset_sensor_id,
        column_name
    ),
    CONSTRAINT fk_ch_sensor FOREIGN KEY (dataset_sensor_id) REFERENCES dataset_sensors (id) ON DELETE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 4. Certificação e Evidências Técnicas (RN-08, RN-09, C3, M1)
-- ------------------------------------------------------------------------------

CREATE TABLE certification_requests (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    version_id BIGINT NOT NULL,
    requested_by BIGINT NOT NULL,
    robot_desc TEXT NOT NULL,
    env_desc TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (
        status IN (
            'pending',
            'under_review',
            'approved',
            'rejected'
        )
    ),
    reviewer_id BIGINT NULL,
    decision_note TEXT NULL,
    decided_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    -- Coluna gerada (RN-09): no máximo 1 pedido aberto (pending/under_review) por versão
    active_version_id BIGINT GENERATED ALWAYS AS (
        CASE
            WHEN status IN ('pending', 'under_review') THEN version_id
            ELSE NULL
        END
    ) STORED,
    CONSTRAINT uq_cert_active_version UNIQUE (active_version_id),
    CONSTRAINT fk_cert_version FOREIGN KEY (version_id) REFERENCES dataset_versions (id) ON DELETE RESTRICT,
    CONSTRAINT fk_cert_requester FOREIGN KEY (requested_by) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_cert_reviewer FOREIGN KEY (reviewer_id) REFERENCES users (id) ON DELETE RESTRICT,
    INDEX idx_cert_status (status)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE certification_evidence (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    request_id BIGINT NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    sha256 CHAR(64) NOT NULL,
    evidence_type VARCHAR(50) NOT NULL CHECK (
        evidence_type IN (
            'setup_photo',
            'calibration_sheet',
            'other'
        )
    ),
    description VARCHAR(255) NULL,
    uploaded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_evid_request FOREIGN KEY (request_id) REFERENCES certification_requests (id) ON DELETE CASCADE
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 5. Acesso Privado e Concessões (RN-10 a RN-13, I2, C4, M2, M5)
-- ------------------------------------------------------------------------------

CREATE TABLE access_requests (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    dataset_id BIGINT NOT NULL,
    requester_id BIGINT NOT NULL,
    message TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (
        status IN (
            'pending',
            'in_validation',
            'approved',
            'rejected'
        )
    ),
    payment_ref VARCHAR(100) NULL,
    proof_path VARCHAR(500) NULL,
    proof_sha256 CHAR(64) NULL,
    decided_by BIGINT NULL,
    decision_note TEXT NULL,
    decided_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    -- Coluna gerada (RN-10): apenas 1 pedido ativo (pending/in_validation) por par (dataset, user)
    active_key VARCHAR(100) GENERATED ALWAYS AS (
        CASE
            WHEN status IN ('pending', 'in_validation') THEN CONCAT(dataset_id, '-', requester_id)
            ELSE NULL
        END
    ) STORED,
    CONSTRAINT uq_ar_active UNIQUE (active_key),
    CONSTRAINT fk_ar_dataset FOREIGN KEY (dataset_id) REFERENCES datasets (id) ON DELETE RESTRICT,
    CONSTRAINT fk_ar_requester FOREIGN KEY (requester_id) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_ar_decided_by FOREIGN KEY (decided_by) REFERENCES users (id) ON DELETE RESTRICT,
    INDEX idx_ar_status (status),
    INDEX idx_ar_dataset_status (dataset_id, status)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE dataset_access (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    dataset_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    request_id BIGINT NOT NULL UNIQUE,
    granted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    revoked_at DATETIME NULL,
    revoked_by BIGINT NULL,
    revoke_reason TEXT NULL,
    -- Coluna gerada (RN-13): apenas 1 acesso ATIVO por par (dataset, user). Se revogado, fica NULL permitindo novo acesso futuro.
    active_access_key VARCHAR(100) GENERATED ALWAYS AS (
        CASE
            WHEN revoked_at IS NULL THEN CONCAT(dataset_id, '-', user_id)
            ELSE NULL
        END
    ) STORED,
    CONSTRAINT uq_da_active UNIQUE (active_access_key),
    CONSTRAINT fk_da_dataset FOREIGN KEY (dataset_id) REFERENCES datasets (id) ON DELETE RESTRICT,
    CONSTRAINT fk_da_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_da_request FOREIGN KEY (request_id) REFERENCES access_requests (id) ON DELETE RESTRICT,
    CONSTRAINT fk_da_revoked_by FOREIGN KEY (revoked_by) REFERENCES users (id) ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 6. Comunidade: Downloads, Avaliações, Denúncias, Mensagens e Flags
--    (RN-06, RN-07, RN-14, RN-15, I1, I3, I4, I5, C5, M3, M6, M8, A3)
-- ------------------------------------------------------------------------------

CREATE TABLE downloads (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    version_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    downloaded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_dl_version FOREIGN KEY (version_id) REFERENCES dataset_versions (id) ON DELETE RESTRICT,
    CONSTRAINT fk_dl_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT,
    INDEX idx_dl_version (version_id),
    INDEX idx_dl_user (user_id),
    INDEX idx_dl_date (downloaded_at)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE reviews (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    dataset_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    rating TINYINT NOT NULL CHECK (rating IN (-1, 0, 1)),
    comment VARCHAR(500) NULL,
    hidden BOOLEAN NOT NULL DEFAULT FALSE,
    hidden_by BIGINT NULL,
    hide_reason VARCHAR(255) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT uq_rv_dataset_user UNIQUE (dataset_id, user_id),
    CONSTRAINT fk_rv_dataset FOREIGN KEY (dataset_id) REFERENCES datasets (id) ON DELETE RESTRICT,
    CONSTRAINT fk_rv_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_rv_hidden_by FOREIGN KEY (hidden_by) REFERENCES users (id) ON DELETE RESTRICT,
    INDEX idx_rv_dataset (dataset_id)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE reports (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    dataset_id BIGINT NOT NULL,
    reporter_id BIGINT NOT NULL,
    category VARCHAR(50) NOT NULL CHECK (
        category IN (
            'corrupted_file',
            'incorrect_metadata',
            'fake_data',
            'privacy_rights',
            'other'
        )
    ),
    description TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'open' CHECK (
        status IN (
            'open',
            'under_review',
            'resolved',
            'dismissed'
        )
    ),
    handled_by BIGINT NULL,
    resolution TEXT NULL,
    handled_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_rp_dataset FOREIGN KEY (dataset_id) REFERENCES datasets (id) ON DELETE RESTRICT,
    CONSTRAINT fk_rp_reporter FOREIGN KEY (reporter_id) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_rp_handled_by FOREIGN KEY (handled_by) REFERENCES users (id) ON DELETE RESTRICT,
    INDEX idx_rp_status (status)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

-- Pedidos de dados / Mensagens entre Investigador e Contribuidor (I5, C5, M6)
CREATE TABLE dataset_inquiries (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    dataset_id BIGINT NULL,
    sender_id BIGINT NOT NULL,
    recipient_id BIGINT NOT NULL,
    subject VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    reply_message TEXT NULL,
    replied_at DATETIME NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'open' CHECK (
        status IN (
            'open',
            'answered',
            'flagged',
            'hidden',
            'closed'
        )
    ),
    moderated_by BIGINT NULL,
    moderation_note VARCHAR(255) NULL,
    moderated_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT ck_inq_not_self CHECK (sender_id <> recipient_id),
    CONSTRAINT fk_inq_dataset FOREIGN KEY (dataset_id) REFERENCES datasets (id) ON DELETE RESTRICT,
    CONSTRAINT fk_inq_sender FOREIGN KEY (sender_id) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_inq_recipient FOREIGN KEY (recipient_id) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_inq_moderated_by FOREIGN KEY (moderated_by) REFERENCES users (id) ON DELETE RESTRICT,
    INDEX idx_inq_recipient (recipient_id, status),
    INDEX idx_inq_sender (sender_id),
    INDEX idx_inq_dataset (dataset_id),
    INDEX idx_inq_status (status)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE user_flags (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    flagged_by BIGINT NOT NULL,
    reason TEXT NOT NULL,
    ref_type VARCHAR(30) NULL CHECK (
        ref_type IN (
            'report',
            'review',
            'inquiry',
            'manual'
        )
    ),
    ref_id BIGINT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'pending' CHECK (
        status IN (
            'pending',
            'dismissed',
            'suspended'
        )
    ),
    decided_by BIGINT NULL,
    decision_note TEXT NULL,
    decided_at DATETIME NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT ck_uf_not_self CHECK (user_id <> flagged_by),
    CONSTRAINT fk_uf_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_uf_flagged_by FOREIGN KEY (flagged_by) REFERENCES users (id) ON DELETE RESTRICT,
    CONSTRAINT fk_uf_decided_by FOREIGN KEY (decided_by) REFERENCES users (id) ON DELETE RESTRICT,
    INDEX idx_uf_status (status)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

-- ------------------------------------------------------------------------------
-- 7. Auditoria Imutável (RN-18 - Append-Only)
-- ------------------------------------------------------------------------------

CREATE TABLE audit_log (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    actor_id BIGINT NULL,
    action VARCHAR(50) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    entity_id BIGINT NOT NULL,
    old_state VARCHAR(50) NULL,
    new_state VARCHAR(50) NOT NULL,
    metadata JSON NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_audit_actor FOREIGN KEY (actor_id) REFERENCES users (id) ON DELETE SET NULL,
    INDEX idx_audit_entity (entity_type, entity_id),
    INDEX idx_audit_date (created_at)
) ENGINE = InnoDB DEFAULT CHARSET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

-- Nota RN-18: audit_log é estritamente append-only (sem UPDATE nem DELETE na aplicação
-- e com permissões revogadas em produção: REVOKE UPDATE, DELETE ON audit_log FROM 'argus_user'@'%';).

SET FOREIGN_KEY_CHECKS = 1;