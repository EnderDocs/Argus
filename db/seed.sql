-- ==============================================================================
-- Argus — Sistema de Gestão e Certificação de Datasets de Robótica
-- Ficheiro: db/seed.sql
-- Descrição: Dados Iniciais de Demonstração para a Defesa de ModSI (10 minutos)
-- Disciplina: Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27
-- ==============================================================================

SET NAMES utf8mb4;
SET CHARACTER SET utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- Limpeza prévia para garantir execução idempotente
TRUNCATE TABLE audit_log;
TRUNCATE TABLE user_flags;
TRUNCATE TABLE dataset_inquiries;
TRUNCATE TABLE reports;
TRUNCATE TABLE reviews;
TRUNCATE TABLE downloads;
TRUNCATE TABLE dataset_access;
TRUNCATE TABLE access_requests;
TRUNCATE TABLE certification_evidence;
TRUNCATE TABLE certification_requests;
TRUNCATE TABLE dataset_channels;
TRUNCATE TABLE dataset_sensors;
TRUNCATE TABLE dataset_versions;
TRUNCATE TABLE dataset_tags;
TRUNCATE TABLE tags;
TRUNCATE TABLE datasets;
TRUNCATE TABLE licenses;
TRUNCATE TABLE units;
TRUNCATE TABLE sensor_types;
TRUNCATE TABLE platform_types;
TRUNCATE TABLE user_roles;
TRUNCATE TABLE roles;
TRUNCATE TABLE users;

-- ------------------------------------------------------------------------------
-- 1. Utilizadores do Sistema (Personas oficiais)
-- Password de teste para todos: 'argus2026!'
-- Hashes PBKDF2-SHA256 reais compatíveis com Django (600000 iterações)
-- ------------------------------------------------------------------------------
INSERT INTO users (id, name, email, password_hash, affiliation, language, status) VALUES
(1, 'Administrador Argus', 'admin@argus.isep.ipp.pt', 'pbkdf2_sha256$600000$A1WhWg5Ikao8THCl$g36M3JiaBKFfsw6EK6Co0li0bsdSdl3xPFr6Z6N0o9c=', 'DEE / ISEP', 'pt', 'active'),
(2, 'Inês Curadora', 'ines.moderadora@argus.isep.ipp.pt', 'pbkdf2_sha256$600000$7oILliwfI1a8Lhzf$Tu64/SYfhkFUATk1WNIGilB3/ZF8qXZ9allvj+EwslQ=', 'Laboratório de Robótica ISEP', 'pt', 'active'),
(3, 'Rui Contribuidor', 'rui.contribuidor@isep.ipp.pt', 'pbkdf2_sha256$600000$5BA6HUhgCUVybyWn$MIt9gtYNaP+yf6DbpKkJuNOKxrt0QMhSGF3yZYUe6X0=', 'Doutorando INESC TEC / ISEP', 'pt', 'active'),
(4, 'Ana Investigadora', 'ana.investigadora@fe.up.pt', 'pbkdf2_sha256$600000$Q2JPPuJ1862I5CP4$MLLcGLWQFOjYqGBESNNzzGbWUw8MlrD4Qq0WLqAr5TI=', 'Mestrado em Engenharia Eletrotécnica', 'pt', 'active'),
(5, 'Carlos Investigador', 'carlos.robotica@ua.pt', 'pbkdf2_sha256$600000$F6lb9hS2A7bZCPwm$7xBqlRIsyNZTjE6ENxMXwlz5fQPStakFUp+1NW0jYag=', 'Universidade de Aveiro', 'en', 'active'),
(6, 'Mariana Silva', 'mariana.silva@robotics.org', 'pbkdf2_sha256$600000$u1L8bkpo8nP8XrBU$3g2QXOwTtuigi118FUp4OVzKu91iGtUdS/OZQcuoE4Q=', 'Open Robotics Foundation', 'en', 'active'),
(7, 'Pedro Suspenso', 'pedro.infrator@spam.pt', 'pbkdf2_sha256$600000$wK7zTgg173LXvdZp$/NUq0l0xDOw3KLEL8mWCGwmfMUYW5LyiI96oAWTLIS4=', 'Conta Experimental', 'pt', 'suspended'),
(8, 'Marta Visitante', 'marta.estudante@isep.ipp.pt', 'pbkdf2_sha256$600000$NYXX39xT7YMO2Xsv$/nfjL5oB71Jw8CqVNMxY9bNaOskDjSumk0r4zZ/BNfI=', 'Estudante Licenciatura ModSI', 'pt', 'active');

-- ------------------------------------------------------------------------------
-- 2. Papéis e Atribuições
-- ------------------------------------------------------------------------------
INSERT INTO roles (id, code, name_pt, name_en, description) VALUES
(1, 'admin', 'Administrador', 'Administrator', 'Governação total da plataforma e utilizadores'),
(2, 'moderator', 'Moderador', 'Moderator', 'Validação de certificações, comprovativos, denúncias e mensagens'),
(3, 'contributor', 'Contribuidor', 'Contributor', 'Publicação, versionamento e gestão de datasets'),
(4, 'researcher', 'Investigador', 'Researcher', 'Consumo, download e avaliação de datasets');

INSERT INTO user_roles (user_id, role_id, assigned_by) VALUES
(1, 1, 1), -- Admin é Administrador
(2, 2, 1), -- Inês é Moderadora
(3, 3, 1), -- Rui é Contribuidor
(3, 4, 1), -- Rui é também Investigador
(4, 4, 1), -- Ana é Investigadora
(5, 4, 1), -- Carlos é Investigador
(6, 3, 1), -- Mariana é Contribuidora
(6, 4, 1), -- Mariana é Investigadora
(7, 4, 1), -- Pedro é Investigador (suspenso)
(8, 4, 1); -- Marta registou conta (researcher por omissão)

-- ------------------------------------------------------------------------------
-- 3. Catálogos Oficiais (A5)
-- ------------------------------------------------------------------------------
INSERT INTO platform_types (id, code, name_pt, name_en, active) VALUES
(1, 'diff_drive', 'Robô Móvel Diferencial', 'Differential Drive Mobile Robot', TRUE),
(2, 'quadruped', 'Robô Quadrúpede', 'Quadruped Robot', TRUE),
(3, 'robotic_arm', 'Braço Manipulador Robótico', 'Robotic Manipulator Arm', TRUE),
(4, 'drone_uav', 'Drone / Voo Autónomo (UAV)', 'Unmanned Aerial Vehicle (UAV)', TRUE),
(5, 'agricultural_ugv', 'Robô Terrestre Agrícola (UGV)', 'Agricultural Ground Vehicle', TRUE);

INSERT INTO sensor_types (id, code, name_pt, name_en, active) VALUES
(1, 'imu', 'Unidade de Medição Inercial (IMU)', 'Inertial Measurement Unit (IMU)', TRUE),
(2, 'accelerometer', 'Acelerómetro Triaxial', 'Triaxial Accelerometer', TRUE),
(3, 'gyroscope', 'Giroscópio Triaxial', 'Triaxial Gyroscope', TRUE),
(4, 'encoder', 'Encoders de Roda / Posição', 'Wheel / Position Encoders', TRUE),
(5, 'gps', 'Receptor GNSS / GPS', 'GNSS / GPS Receiver', TRUE),
(6, 'barometer', 'Sensor de Pressão Barométrica', 'Barometric Pressure Sensor', TRUE),
(7, 'lidar_2d', 'Telémetro Laser 2D (LiDAR)', '2D Laser Rangefinder (LiDAR)', TRUE);

INSERT INTO units (id, code, name_pt, name_en, symbol, active) VALUES
(1, 'hz', 'Hertz (Frequência)', 'Hertz', 'Hz', TRUE),
(2, 'ms2', 'Metros por segundo ao quadrado', 'Meters per second squared', 'm/s²', TRUE),
(3, 'rad_s', 'Radianos por segundo', 'Radians per second', 'rad/s', TRUE),
(4, 'ticks', 'Pulsos de encoder', 'Encoder ticks', 'pulses', TRUE),
(5, 'degrees', 'Graus decimais (Coordenadas)', 'Decimal degrees', '°', TRUE),
(6, 'hpa', 'Hectopascais', 'Hectopascals', 'hPa', TRUE),
(7, 'meters', 'Metros', 'Meters', 'm', TRUE);

INSERT INTO licenses (id, code, name_pt, name_en, url, active) VALUES
(1, 'cc_by_4', 'Creative Commons Attribution 4.0', 'Creative Commons CC-BY 4.0', 'https://creativecommons.org/licenses/by/4.0/', TRUE),
(2, 'mit', 'Licença MIT Open Source', 'MIT License', 'https://opensource.org/licenses/MIT', TRUE),
(3, 'openrail_m', 'Licença Aberta OpenRAIL-M', 'OpenRAIL-M License', 'https://www.licenses.ai/', TRUE),
(4, 'proprietary_research', 'Uso Académico Restrito (Privado)', 'Proprietary Research Only', NULL, TRUE);

INSERT INTO tags (id, name, official) VALUES
(1, 'slam', TRUE),
(2, 'odometria', TRUE),
(3, 'navegacao_autonoma', TRUE),
(4, 'calibracao', TRUE),
(5, 'terreno_irregular', TRUE),
(6, 'vibrometria', TRUE),
(7, 'sensores_inerciais', TRUE),
(8, 'agricola', FALSE),
(9, 'drone', FALSE);

-- ------------------------------------------------------------------------------
-- 4. Datasets de Demonstração (12 datasets)
-- ------------------------------------------------------------------------------
INSERT INTO datasets (id, owner_id, title, description, platform_type_id, license_id, environment, task, visibility, price, payment_info, status) VALUES
(1, 3, 'IMU e Odometria em Corredor Fechado', 'Série temporal de 20 minutos de um robô diferencial navegando em corredor industrial com piso cerâmico liso.', 1, 1, 'Interior - Corredor ISEP', 'Mapeamento 2D', 'public', 0.00, NULL, 'published'),
(2, 3, 'Deslizamento de Rodas em Piso Molhado', 'Medições de alta frequência para deteção e modelação de derrapagem em robôs de armazém com superfície molhada.', 1, 1, 'Piso epóxi molhado', 'Deteção de derrapagem', 'public', 0.00, NULL, 'published'),
(3, 3, 'Subida de Degraus e Obstáculos com Quadrúpede', 'Leituras inerciais e cinemáticas em robô quadrúpede Spot subindo escadas com degraus de 18 cm.', 2, 4, 'Escadas exteriores', 'Locomoção dinâmica', 'private', 0.00, NULL, 'published'),
(4, 3, 'Vibração Espectral de Braço Robótico Industrial', 'Registo de 1 kHz de acelerómetro montado no efetuador de um robô KUKA durante ciclo de soldadura.', 3, 4, 'Célula de fabrico', 'Manutenção preditiva', 'private', 15.00, 'Transferência Bancária IBAN PT50 0000 0000 1234 5678 9012 3 — Indicar nome e e-mail na referência.', 'published'),
(5, 6, 'Navegação Exterior em Robô Agrícola com GPS e IMU', 'Trajetórias RTK-GPS e IMU num robô rover autónomo percorrendo vinhas com declives acentuados.', 5, 2, 'Vinha e socalcos Douro', 'Navegação em linhas', 'public', 0.00, NULL, 'published'),
(6, 6, 'Voo Estacionário de Drone sob Rajadas de Vento', 'Séries temporais inerciais e barométricas de um quadrotor DJI tentando manter posição sob vento forte.', 4, 1, 'Exterior campo aberto', 'Controlo de estabilidade', 'public', 0.00, NULL, 'published'),
(7, 3, 'Trajetórias de Calibração Sensor-to-Sensor', 'Movimentos biaxiais controlados para alinhamento entre acelerómetro triaxial e giroscópio de precisão.', 1, 2, 'Mesa de testes rotativa', 'Calibração extrínseca', 'public', 0.00, NULL, 'published'),
(8, 6, 'Locomoção em Relva Alta e Lama (Quadrúpede)', 'Registo de sensores em patas e IMU ao transitar de asfalto para relva enlameada.', 2, 1, 'Parque florestal', 'Classificação de terreno', 'public', 0.00, NULL, 'published'),
(9, 3, 'Impacto e Choque em Manipulação Robótica', 'Deteção de colisão com superfícies duras através de picos no acelerómetro triaxial.', 3, 3, 'Bancada de testes', 'Deteção de colisão', 'public', 0.00, NULL, 'published'),
(10, 6, 'Navegação em Pomares Sem Cobertura GPS (Dead Reckoning)', 'Odometria visual e inercial num robô agrícola navegando sob copa densa de macieiras.', 5, 1, 'Pomar fechado', 'Dead reckoning autónomo', 'public', 0.00, NULL, 'published'),
(11, 3, 'Manobras Agressivas de Quadrotor em Espaço Confinado', 'Acelerações lineares e angulares extremas em drone de corrida para teste de filtros de atitude (EKF).', 4, 2, 'Pavilhão desportivo', 'Filtro de kalman', 'public', 0.00, NULL, 'published'),
(12, 6, 'Repetibilidade de Trajetória em Robô de Entrega', '30 passagens idênticas pelo mesmo percurso pedonal para análise estatística de desvio de rota.', 1, 1, 'Passeio pedonal', 'Análise de repetibilidade', 'public', 0.00, NULL, 'published');

-- Tags associadas aos datasets
INSERT INTO dataset_tags (dataset_id, tag_id) VALUES
(1, 1), (1, 2), (1, 3),
(2, 2), (2, 7),
(3, 5), (3, 7),
(4, 6), (4, 7),
(5, 3), (5, 8),
(6, 9), (6, 7),
(7, 4), (7, 7),
(8, 5),
(9, 6),
(10, 2), (10, 8),
(11, 9), (11, 7),
(12, 2), (12, 3);

-- ------------------------------------------------------------------------------
-- 5. Versões dos Datasets (RN-03, RN-04 — coluna 'timestamp' no preview_json)
-- ------------------------------------------------------------------------------
INSERT INTO dataset_versions (id, dataset_id, version_no, changelog, file_path, sha256, file_size_bytes, rows_count, duration_s, quality_score, quality_report, preview_json) VALUES
-- Dataset 1 (Certificado, Qualidade Excelente: Q = 0.98)
(1, 1, 1, 'Versão inicial com calibração comprovada.', 'datasets/1/v1/imu_odom_corredor_v1.csv', '8f4c2e6b1a7d9f3e5c8b2a4d6f0e1c3b5a7d9f1e3c5b7a9d1f3e5c7b9a1d3f5e', 2450000, 120000, 1200.000, 0.98, 
 JSON_OBJECT('rate_deviation', 0.01, 'gaps_detected', 0, 'signal_saturation', 0.0, 'missing_values', 0.0, 'status', 'excellent'),
 JSON_ARRAY(
   JSON_OBJECT('timestamp', 0.00, 'imu_acc_x', 0.02, 'imu_acc_y', -0.01, 'imu_acc_z', 9.81, 'imu_gyr_z', 0.001),
   JSON_OBJECT('timestamp', 0.01, 'imu_acc_x', 0.03, 'imu_acc_y', -0.02, 'imu_acc_z', 9.79, 'imu_gyr_z', 0.004),
   JSON_OBJECT('timestamp', 0.02, 'imu_acc_x', 0.01, 'imu_acc_y', -0.01, 'imu_acc_z', 9.80, 'imu_gyr_z', -0.002)
 )),

-- Dataset 2 (Certificado, Q = 0.95)
(2, 2, 1, 'Versão inicial recolhida com pneus de borracha lisa.', 'datasets/2/v1/deslizamento_molhado_v1.csv', '3b5a7d9f1e3c5b7a9d1f3e5c7b9a1d3f5e8f4c2e6b1a7d9f3e5c8b2a4d6f0e1c', 1820000, 85000, 425.000, 0.95,
 JSON_OBJECT('rate_deviation', 0.02, 'gaps_detected', 0, 'signal_saturation', 0.0, 'missing_values', 0.0, 'status', 'good'),
 JSON_ARRAY(
   JSON_OBJECT('timestamp', 0.000, 'wheel_left_speed', 1.20, 'wheel_right_speed', 0.45),
   JSON_OBJECT('timestamp', 0.005, 'wheel_left_speed', 1.24, 'wheel_right_speed', 0.42),
   JSON_OBJECT('timestamp', 0.010, 'wheel_left_speed', 1.28, 'wheel_right_speed', 0.40)
 )),

-- Dataset 3 (Privado 0€, Q = 0.92)
(3, 3, 1, 'Gravações sincronizadas com Spot SDK.', 'datasets/3/v1/degraus_quadrupede_v1.csv', '7a9d1f3e5c7b9a1d3f5e8f4c2e6b1a7d9f1e3c5b7a9d1f3e5c7b9a1d3f5e8f4c', 3120000, 160000, 400.000, 0.92,
 JSON_OBJECT('rate_deviation', 0.03, 'gaps_detected', 0, 'signal_saturation', 0.01, 'missing_values', 0.0, 'status', 'good'),
 JSON_ARRAY(
   JSON_OBJECT('timestamp', 0.0000, 'spot_acc_z', 9.82, 'spot_gyr_y', 0.12),
   JSON_OBJECT('timestamp', 0.0025, 'spot_acc_z', 11.40, 'spot_gyr_y', 0.25)
 )),

-- Dataset 4 (Privado 15€, Q = 0.96)
(4, 4, 1, 'Taxa industrial estável a 1000 Hz.', 'datasets/4/v1/vibracao_kuka_v1.csv', '9f1e3c5b7a9d1f3e5c7b9a1d3f5e8f4c2e6b1a7d9f3e5c8b2a4d6f0e1c3b5a7d', 11500000, 600000, 600.000, 0.96,
 JSON_OBJECT('rate_deviation', 0.005, 'gaps_detected', 0, 'signal_saturation', 0.0, 'missing_values', 0.0, 'status', 'excellent'),
 JSON_ARRAY(
   JSON_OBJECT('timestamp', 0.000, 'vib_x', 0.14, 'vib_y', -0.08, 'vib_z', 0.31),
   JSON_OBJECT('timestamp', 0.001, 'vib_x', -0.19, 'vib_y', 0.11, 'vib_z', 0.29)
 )),

-- Dataset 5 (Público, Sem Selo, Q = 0.88)
(5, 5, 1, 'Dados agrícolas brutos com pequenas flutuações GPS.', 'datasets/5/v1/vinha_douro_v1.csv', '1e3c5b7a9d1f3e5c7b9a1d3f5e8f4c2e6b1a7d9f3e5c8b2a4d6f0e1c3b5a7d9f', 1450000, 72000, 720.000, 0.88,
 JSON_OBJECT('rate_deviation', 0.06, 'gaps_detected', 2, 'signal_saturation', 0.0, 'missing_values', 0.01, 'status', 'acceptable'),
 JSON_ARRAY(
   JSON_OBJECT('timestamp', 0.00, 'gps_lat', 41.1632, 'gps_lon', -7.7854, 'imu_gyr_z', 0.03),
   JSON_OBJECT('timestamp', 0.10, 'gps_lat', 41.1633, 'gps_lon', -7.7855, 'imu_gyr_z', 0.04)
 )),

-- Dataset 6 (Público, Com Lacunas - Nota Q Baixa: Q = 0.65)
(6, 6, 1, 'Teste com perda intermitente de telemetria.', 'datasets/6/v1/drone_rajadas_v1.csv', '5c7b9a1d3f5e8f4c2e6b1a7d9f1e3c5b7a9d1f3e5c7b9a1d3f5e8f4c2e6b1a7d', 980000, 45000, 300.000, 0.65,
 JSON_OBJECT('rate_deviation', 0.18, 'gaps_detected', 8, 'signal_saturation', 0.04, 'missing_values', 0.08, 'status', 'warning_gaps'),
 JSON_ARRAY(
   JSON_OBJECT('timestamp', 0.000, 'baro_hpa', 1013.2, 'imu_acc_z', 9.85),
   JSON_OBJECT('timestamp', 0.020, 'baro_hpa', 1013.1, 'imu_acc_z', 10.42)
 )),

-- Datasets 7 a 12 (+ v2 no Dataset 7 para demonstrar C6 / versionamento imutável)
(7, 7, 1, 'Primeira recolha em mesa rotativa (taxa de 100 Hz).', 'datasets/7/v1/calib_rotativa_v1.csv', 'a1d3f5e8f4c2e6b1a7d9f1e3c5b7a9d1f3e5c7b9a1d3f5e8f4c2e6b1a7d9f3e5', 900000, 45000, 450.000, 0.91,
 JSON_OBJECT('rate_deviation', 0.03, 'gaps_detected', 0, 'signal_saturation', 0.0, 'missing_values', 0.0, 'status', 'good'), NULL),
(8, 8, 1, 'Classificação de transição de piso.', 'datasets/8/v1/relva_lama.csv', 'b7a9d1f3e5c7b9a1d3f5e8f4c2e6b1a7d9f1e3c5b7a9d1f3e5c7b9a1d3f5e8f4', 1230000, 60000, 300.000, 0.90,
 JSON_OBJECT('rate_deviation', 0.04, 'gaps_detected', 1, 'signal_saturation', 0.0, 'missing_values', 0.0, 'status', 'good'), NULL),
(9, 9, 1, 'Picos de impacto mecânico.', 'datasets/9/v1/impacto_soldadura.csv', 'c5b7a9d1f3e5c7b9a1d3f5e8f4c2e6b1a7d9f1e3c5b7a9d1f3e5c7b9a1d3f5e8', 840000, 40000, 80.000, 0.94,
 JSON_OBJECT('rate_deviation', 0.01, 'gaps_detected', 0, 'signal_saturation', 0.02, 'missing_values', 0.0, 'status', 'good'), NULL),
(10, 10, 1, 'Navegação sob copa densa.', 'datasets/10/v1/pomar_sem_gps.csv', 'd9f1e3c5b7a9d1f3e5c7b9a1d3f5e8f4c2e6b1a7d9f3e5c8b2a4d6f0e1c3b5a7', 1870000, 90000, 900.000, 0.89,
 JSON_OBJECT('rate_deviation', 0.05, 'gaps_detected', 1, 'signal_saturation', 0.0, 'missing_values', 0.01, 'status', 'acceptable'), NULL),
(11, 11, 1, 'Manobras extremas com filtros EKF a 500 Hz.', 'datasets/11/v1/drone_acrobatico.csv', 'e5c7b9a1d3f5e8f4c2e6b1a7d9f1e3c5b7a9d1f3e5c7b9a1d3f5e8f4c2e6b1a7', 2200000, 110000, 220.000, 0.93,
 JSON_OBJECT('rate_deviation', 0.02, 'gaps_detected', 0, 'signal_saturation', 0.01, 'missing_values', 0.0, 'status', 'good'),
 JSON_ARRAY(
   JSON_OBJECT('timestamp', 0.000, 'acc_x', 1.42, 'acc_y', -0.88, 'acc_z', 14.20, 'gyr_x', 2.35, 'gyr_y', -1.10, 'gyr_z', 0.95),
   JSON_OBJECT('timestamp', 0.002, 'acc_x', 1.50, 'acc_y', -0.92, 'acc_z', 14.35, 'gyr_x', 2.41, 'gyr_y', -1.05, 'gyr_z', 0.98)
 )),
(12, 12, 1, 'Teste de repetibilidade 30 passagens.', 'datasets/12/v1/repetibilidade_passeio.csv', 'f3e5c7b9a1d3f5e8f4c2e6b1a7d9f1e3c5b7a9d1f3e5c7b9a1d3f5e8f4c2e6b1', 3100000, 150000, 1500.000, 0.96,
 JSON_OBJECT('rate_deviation', 0.01, 'gaps_detected', 0, 'signal_saturation', 0.0, 'missing_values', 0.0, 'status', 'excellent'), NULL),
(13, 7, 2, 'Versão 2: recalibrada a 200 Hz com sincronização por hardware.', 'datasets/7/v2/calib_rotativa_v2.csv', 'b2c4d6e8f0a1b3c5d7e9f1a3b5c7d9e1f3a5b7c9d1e3f5a7b9c1d3e5f7a9b1c3', 1850000, 100000, 500.000, 0.97,
 JSON_OBJECT('rate_deviation', 0.008, 'gaps_detected', 0, 'signal_saturation', 0.0, 'missing_values', 0.0, 'status', 'excellent'),
 JSON_ARRAY(
   JSON_OBJECT('timestamp', 0.000, 'acc_x', 0.01, 'acc_y', 0.00, 'acc_z', 9.81, 'gyr_x', 0.50, 'gyr_y', 0.00, 'gyr_z', 0.00),
   JSON_OBJECT('timestamp', 0.005, 'acc_x', 0.02, 'acc_y', 0.01, 'acc_z', 9.81, 'gyr_x', 0.52, 'gyr_y', 0.01, 'gyr_z', 0.00)
 ));

-- ------------------------------------------------------------------------------
-- 6. Sensores e Canais Associados aos Datasets
-- ------------------------------------------------------------------------------
INSERT INTO dataset_sensors (id, version_id, sensor_type_id, sample_rate_hz, unit_id, mount_position, connection, model) VALUES
-- Dataset 1 v1: IMU 100 Hz e Encoders 50 Hz
(1, 1, 1, 100.00, 2, 'Centro de massa da base móvel', 'wired', 'Bosch BNO055'),
(2, 1, 4, 50.00, 4, 'Rodas motrizes esquerda e direita', 'wired', 'Optical Quad 1024 CPR'),
-- Dataset 2 v1: Encoders 200 Hz
(3, 2, 4, 200.00, 4, 'Eixos esquerdo e direito', 'wired', 'Kubler 2400'),
-- Dataset 4 v1: Acelerómetro Triaxial 1000 Hz
(4, 4, 2, 1000.00, 2, 'Flange do pulso robótico', 'wired', 'PCB Piezotronics 356A15'),
-- Dataset 5 v1: GPS 10 Hz + IMU 100 Hz
(5, 5, 5, 10.00, 5, 'Mastro superior do rover', 'wired', 'u-blox ZED-F9P RTK'),
(6, 5, 1, 100.00, 2, 'Chassis central', 'wired', 'Xsens MTi-630'),
-- Dataset 6 v1: Barómetro 50 Hz + IMU 150 Hz
(7, 6, 6, 50.00, 6, 'Compartimento de controlo de voo', 'wired', 'Bosch BMP388'),
(8, 6, 1, 150.00, 2, 'Placa de voo central', 'wired', 'ICM-42688-P'),
-- Dataset 7 v2 (version_id=13): Acelerómetro 200 Hz + Giroscópio 200 Hz (Q1)
(9, 13, 2, 200.00, 2, 'Plataforma rotativa biaxial', 'wired', 'Analog Devices ADXL355'),
(10, 13, 3, 200.00, 3, 'Plataforma rotativa biaxial', 'wired', 'Analog Devices ADXRS290'),
-- Dataset 11 v1 (version_id=11): Acelerómetro 500 Hz + Giroscópio 500 Hz (Q1)
(11, 11, 2, 500.00, 2, 'Centro geométrico do frame FPV', 'wired', 'ICM-42688-P Accel'),
(12, 11, 3, 500.00, 3, 'Centro geométrico do frame FPV', 'wired', 'ICM-42688-P Gyro');

INSERT INTO dataset_channels (id, dataset_sensor_id, column_name, channel_index) VALUES
(1, 1, 'imu_acc_x', 1),
(2, 1, 'imu_acc_y', 2),
(3, 1, 'imu_acc_z', 3),
(4, 1, 'imu_gyr_z', 4),
(5, 2, 'wheel_left_ticks', 5),
(6, 2, 'wheel_right_ticks', 6),
(7, 3, 'wheel_left_speed', 1),
(8, 3, 'wheel_right_speed', 2),
(9, 4, 'vib_x', 1),
(10, 4, 'vib_y', 2),
(11, 4, 'vib_z', 3),
(12, 9, 'acc_x', 1),
(13, 9, 'acc_y', 2),
(14, 9, 'acc_z', 3),
(15, 10, 'gyr_x', 4),
(16, 10, 'gyr_y', 5),
(17, 10, 'gyr_z', 6),
(18, 11, 'acc_x', 1),
(19, 11, 'acc_y', 2),
(20, 11, 'acc_z', 3),
(21, 12, 'gyr_x', 4),
(22, 12, 'gyr_y', 5),
(23, 12, 'gyr_z', 6);

-- ------------------------------------------------------------------------------
-- 7. Certificações com Evidências (RN-08, RN-09, C3, M1)
-- ------------------------------------------------------------------------------
INSERT INTO certification_requests (id, version_id, requested_by, robot_desc, env_desc, status, reviewer_id, decision_note, decided_at) VALUES
(1, 1, 3, 'Robô TurtleBot3 Burger equipado com BNO055 ligado por I2C a Raspberry Pi 4.', 'Corredor do piso 2 do edifício F do ISEP com piso cerâmico.', 'approved', 2, 'Fotografia do setup legível, calibração consistente e nota Q excelente.', NOW()),
(2, 2, 3, 'Plataforma industrial robótica com rodas Mecanum.', 'Armazém logístico de testes com piso epóxi tratado.', 'approved', 2, 'Selo atribuído com base em ficha técnica do fabricante.', NOW()),
(3, 3, 3, 'Boston Dynamics Spot com payload de sensores inerciais na calha dorsal.', 'Escadaria exterior do pavilhão de engenharia.', 'pending', NULL, NULL, NULL),
-- Exemplo de certificação anterior na v1 do Dataset 7 (antes da v2 que ainda não pediu certificação)
(4, 7, 3, 'Mesa rotativa biaxial com driver stepper de micropasso.', 'Laboratório de Metrologia ISEP.', 'approved', 2, 'Certificação aprovada para v1.', DATE_SUB(NOW(), INTERVAL 20 DAY));

INSERT INTO certification_evidence (id, request_id, file_path, sha256, evidence_type, description) VALUES
(1, 1, 'evidence/1/setup_turtlebot_isep.jpg', 'd4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5', 'setup_photo', 'Fotografia da montagem da placa IMU no centro de rotação.'),
(2, 3, 'evidence/3/spot_calha_dorsal.png', 'a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4e5f6a1b2', 'setup_photo', 'Foto do robô Spot com a IMU calibrada.');

-- ------------------------------------------------------------------------------
-- 8. Pedidos de Acesso e Concessões (RN-10 a RN-13, I2, C4, M2)
-- ------------------------------------------------------------------------------
-- Pedido 1: Gratuito, Aprovado (Ana acedeu ao Dataset 3)
INSERT INTO access_requests (id, dataset_id, requester_id, message, status, decided_by, decision_note, decided_at) VALUES
(1, 3, 4, 'Gostaria de usar os dados para testar uma rede neuronal LSTM para deteção de degraus.', 'approved', 3, 'Concedido com votos de bom trabalho.', NOW());

INSERT INTO dataset_access (id, dataset_id, user_id, request_id, granted_at) VALUES
(1, 3, 4, 1, NOW());

-- Pedido 2: Privado Pago (15€), Em Validação com Comprovativo (Carlos pediu o Dataset 4)
INSERT INTO access_requests (id, dataset_id, requester_id, message, status, payment_ref, proof_path, proof_sha256) VALUES
(2, 4, 5, 'Necessito dos dados de vibração industrial para comparação com modelo de elementos finitos.', 'in_validation', 'TRX-2026-98124', 'proofs/2/comprovativo_transferencia_carlos.pdf', 'c1d2e3f4a5b6c7d8e9f0a1b2c3d4e5f6a7b8c9d0e1f2a3b4c5d6e7f8a9b0c1d2');

-- Pedido 3: Gratuito, Pendente de Decisão pelo Dono (Mariana pediu o Dataset 3)
INSERT INTO access_requests (id, dataset_id, requester_id, message, status) VALUES
(3, 3, 6, 'Pretendo validar controlo de equilíbrio em patas articuladas.', 'pending');

-- ------------------------------------------------------------------------------
-- 9. Histórico de Downloads e Avaliações (RN-06, RN-07, RN-14, RN-15)
-- Todos os autores de reviews têm download prévio correspondente!
-- Alguns downloads não têm review para demonstrar a query Q8.
-- ------------------------------------------------------------------------------
INSERT INTO downloads (version_id, user_id, downloaded_at) VALUES
-- Dataset 1 (v1)
(1, 4, DATE_SUB(NOW(), INTERVAL 45 DAY)),
(1, 5, DATE_SUB(NOW(), INTERVAL 38 DAY)),
(1, 6, DATE_SUB(NOW(), INTERVAL 20 DAY)),
(1, 8, DATE_SUB(NOW(), INTERVAL 3 DAY)),   -- Marta descarregou e não avaliou (Q8)
-- Dataset 2 (v1)
(2, 4, DATE_SUB(NOW(), INTERVAL 32 DAY)),
(2, 5, DATE_SUB(NOW(), INTERVAL 15 DAY)),
(2, 3, DATE_SUB(NOW(), INTERVAL 10 DAY)),  -- Rui descarregou e não avaliou (Q8)
-- Dataset 3 (v1)
(3, 4, DATE_SUB(NOW(), INTERVAL 1 HOUR)),  -- Ana descarregou após concessão e não avaliou (Q8)
-- Dataset 5 (v1)
(5, 4, DATE_SUB(NOW(), INTERVAL 25 DAY)),
-- Dataset 6 (v1 - 5 downloads que precedem 5 reviews negativas para Q6)
(6, 4, DATE_SUB(NOW(), INTERVAL 60 DAY)),
(6, 5, DATE_SUB(NOW(), INTERVAL 55 DAY)),
(6, 6, DATE_SUB(NOW(), INTERVAL 12 DAY)),
(6, 3, DATE_SUB(NOW(), INTERVAL 8 DAY)),
(6, 8, DATE_SUB(NOW(), INTERVAL 2 DAY)),
-- Dataset 7 (v2) e Dataset 11 (v1)
(13, 5, DATE_SUB(NOW(), INTERVAL 4 DAY)),  -- Carlos descarregou v2 e não avaliou (Q8)
(11, 8, DATE_SUB(NOW(), INTERVAL 1 DAY));  -- Marta descarregou e não avaliou (Q8)

INSERT INTO reviews (dataset_id, user_id, rating, comment) VALUES
-- Dataset 1: 3 reviews positivas (cumpre mínimo >= 3 para IC)
(1, 4, 1, 'Excelente qualidade e sincronização perfeita entre aceleração e velocidade angular.'),
(1, 5, 1, 'Dataset muito limpo, ajudou imenso a fechar o modelo de odometria.'),
(1, 6, 1, 'Documentação exemplar dos sensores e unidades.'),
-- Dataset 2: 2 reviews (< 3 -> IC usa R neutro 0.5)
(2, 4, 1, 'Muito realista. Vê-se perfeitamente o instante em que as rodas perdem tração.'),
(2, 5, 0, 'Bom dataset, mas podia ter mais 10 minutos de gravação.'),
-- Dataset 5: 1 review negativa
(5, 4, -1, 'Demasiadas quebras de GPS nas primeiras linhas, esperava melhor cobertura RTK.'),
-- Dataset 6: 5 reviews com média negativa (-0.80) para demonstrar Q6
(6, 4, -1, 'Muitas lacunas temporais nos momentos de vento forte.'),
(6, 5, -1, 'Falhas frequentes de telemetria inviabilizam treino direto de EKF.'),
(6, 6, 0,  'Útil apenas para testes de tolerância a falhas de comunicação.'),
(6, 3, -1, 'Valores em falta nos canais barométricos durante 15 segundos.'),
(6, 8, -1, 'Desvio de taxa de amostragem demasiado elevado face aos 150 Hz declarados.');

-- ------------------------------------------------------------------------------
-- 10. Denúncias, Mensagens/Pedidos, Flags e Auditoria (M3, I5/C5/M6, M8/A3, RN-18)
-- ------------------------------------------------------------------------------
-- Report aberto para a fila do moderador (M3)
INSERT INTO reports (id, dataset_id, reporter_id, category, description, status) VALUES
(1, 5, 4, 'incorrect_metadata', 'A frequência indicada na ficha técnica do GPS é 10 Hz mas no CSV a média dos intervalos ronda os 5 Hz.', 'open');

-- Pedidos / Mensagens entre Investigador e Contribuidor (I5, C5, M6)
INSERT INTO dataset_inquiries (id, dataset_id, sender_id, recipient_id, subject, message, reply_message, replied_at, status) VALUES
(1, 1, 5, 3, 'Orientação dos eixos do BNO055', 'Boa tarde Rui, o eixo X do acelerómetro está alinhado com a frente do robô?', NULL, NULL, 'open'),
(2, 3, 4, 3, 'Frequência de publicação do Spot SDK', 'Os pacotes da IMU vêm sincronizados por hardware com as juntas das patas?', 'Sim, o timestamp é gerado pelo relógio interno do Spot Core antes da gravação em CSV.', DATE_SUB(NOW(), INTERVAL 2 DAY), 'answered'),
(3, NULL, 7, 6, 'Oferta comercial externa suspeita', 'Compro todos os teus dados fora da plataforma por transferência direta sem registo.', NULL, NULL, 'flagged');

-- Sinalizações de utilizadores (M8 -> A3)
INSERT INTO user_flags (id, user_id, flagged_by, reason, ref_type, ref_id, status, decided_by, decision_note, decided_at) VALUES
(1, 7, 2, 'Tentativa de bypass às regras de acesso privado e envio de spam.', 'manual', NULL, 'suspended', 1, 'Conta suspensa por violação reiterada dos termos (RN-17).', DATE_SUB(NOW(), INTERVAL 5 DAY)),
(2, 7, 2, 'Nova mensagem comercial não solicitada sinalizada na fila de mensagens.', 'inquiry', 3, 'pending', NULL, NULL, NULL);

-- Registos de Auditoria Inicial (RN-18)
INSERT INTO audit_log (actor_id, action, entity_type, entity_id, old_state, new_state, created_at) VALUES
(1, 'system.init', 'database', 1, NULL, 'initialized', DATE_SUB(NOW(), INTERVAL 30 DAY)),
(2, 'certification.approve', 'certification_request', 1, 'pending', 'approved', DATE_SUB(NOW(), INTERVAL 25 DAY)),
(2, 'certification.approve', 'certification_request', 2, 'pending', 'approved', DATE_SUB(NOW(), INTERVAL 22 DAY)),
(2, 'certification.approve', 'certification_request', 4, 'pending', 'approved', DATE_SUB(NOW(), INTERVAL 20 DAY)),
(1, 'user.suspend', 'user', 7, 'active', 'suspended', DATE_SUB(NOW(), INTERVAL 5 DAY)),
(3, 'access.approve', 'access_request', 1, 'pending', 'approved', NOW());

SET FOREIGN_KEY_CHECKS = 1;
