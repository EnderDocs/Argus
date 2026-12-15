-- ==============================================================================
-- Argus — Sistema de Gestão e Certificação de Datasets de Robótica
-- Ficheiro: db/seed.sql
-- Descrição: Dados iniciais realistas para demonstração do modelo de 11 tabelas
-- Password de teste para todos os utilizadores: 'argus2026!'
-- Disciplina: Modelação de Sistemas de Informação (ModSI) — ISEP 2026/27
-- ==============================================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

TRUNCATE TABLE messages;
TRUNCATE TABLE certifications;
TRUNCATE TABLE reports;
TRUNCATE TABLE reviews;
TRUNCATE TABLE downloads;
TRUNCATE TABLE dataset_access;
TRUNCATE TABLE dataset_tags;
TRUNCATE TABLE tags;
TRUNCATE TABLE dataset_sensors;
TRUNCATE TABLE datasets;
TRUNCATE TABLE users;

-- ------------------------------------------------------------------------------
-- 1. Utilizadores (users)
--    flags é SET: '' = sem flags; pode acumular ex.: 'verificado,sinalizado'
-- ------------------------------------------------------------------------------
INSERT INTO users (user_id, nome, email, password_hash, role, flags, affiliation, created_at) VALUES
(1, 'Administrador Argus', 'admin@argus.isep.ipp.pt', 'pbkdf2_sha256$600000$A1WhWg5Ikao8THCl$g36M3JiaBKFfsw6EK6Co0li0bsdSdl3xPFr6Z6N0o9c=', 'admin', 'verificado', 'DEE / ISEP', NOW()),
(2, 'Inês Curadora', 'ines.moderadora@argus.isep.ipp.pt', 'pbkdf2_sha256$600000$7oILliwfI1a8Lhzf$Tu64/SYfhkFUATk1WNIGilB3/ZF8qXZ9allvj+EwslQ=', 'moderador', 'verificado', 'Laboratório de Robótica ISEP', NOW()),
(3, 'Rui Contribuidor', 'rui.contribuidor@isep.ipp.pt', 'pbkdf2_sha256$600000$5BA6HUhgCUVybyWn$MIt9gtYNaP+yf6DbpKkJuNOKxrt0QMhSGF3yZYUe6X0=', 'investigador,contribuidor', 'verificado', 'Doutorando INESC TEC / ISEP', NOW()),
(4, 'Ana Investigadora', 'ana.investigadora@fe.up.pt', 'pbkdf2_sha256$600000$Q2JPPuJ1862I5CP4$MLLcGLWQFOjYqGBESNNzzGbWUw8MlrD4Qq0WLqAr5TI=', 'investigador', '', 'FEUP — Engenharia Eletrotécnica', NOW()),
(5, 'Carlos Investigador', 'carlos.robotica@ua.pt', 'pbkdf2_sha256$600000$F6lb9hS2A7bZCPwm$7xBqlRIsyNZTjE6ENxMXwlz5fQPStakFUp+1NW0jYag=', 'investigador', '', 'Universidade de Aveiro', NOW()),
(6, 'Mariana Silva', 'mariana.silva@robotics.org', 'pbkdf2_sha256$600000$u1L8bkpo8nP8XrBU$3g2QXOwTtuigi118FUp4OVzKu91iGtUdS/OZQcuoE4Q=', 'investigador,contribuidor', '', 'Open Robotics Foundation', NOW()),
(7, 'Pedro Suspenso', 'pedro.infrator@spam.pt', 'pbkdf2_sha256$600000$wK7zTgg173LXvdZp$/NUq0l0xDOw3KLEL8mWCGwmfMUYW5LyiI96oAWTLIS4=', 'investigador', 'suspenso', 'Conta Experimental', DATE_SUB(NOW(), INTERVAL 60 DAY)),
(8, 'Carla Banida', 'carla.banida@spam.pt', 'pbkdf2_sha256$600000$NYXX39xT7YMO2Xsv$/nfjL5oB71Jw8CqVNMxY9bNaOskDjSumk0r4zZ/BNfI=', 'investigador', 'banido', 'Conta Experimental', DATE_SUB(NOW(), INTERVAL 90 DAY)),
(9, 'Tiago Sinalizado', 'tiago.sinalizado@isep.ipp.pt', 'pbkdf2_sha256$600000$NYXX39xT7YMO2Xsv$/nfjL5oB71Jw8CqVNMxY9bNaOskDjSumk0r4zZ/BNfI=', 'investigador', 'sinalizado', 'Ex-Estudante ISEP', DATE_SUB(NOW(), INTERVAL 18 MONTH));

-- ------------------------------------------------------------------------------
-- 2. Datasets (12 registos com pathing storage/datasets/{user_id}/{dataset_id}/...)
-- ------------------------------------------------------------------------------
INSERT INTO datasets (dataset_id, owner_id, name, description, dataset_version, visibility, status, price, sample_rate, device_model, connection, file_path, preview_json) VALUES
(1, 3, 'IMU e Odometria em Corredor Fechado', 'Série temporal de navegação indoor com robô móvel diferencial em piso cerâmico.', 'v1.2', 'publico', 'publicado', 0.00, 100.000, 'TurtleBot4 / Xsens MTi-3', 'wired', 'storage/datasets/3/1/imu_odometria_corredor.csv',
 JSON_OBJECT('columns', JSON_ARRAY('timestamp','ax','ay','az'), 'rows', JSON_ARRAY(JSON_ARRAY('0.00','0.1','0.2','9.8'),JSON_ARRAY('0.01','0.1','0.2','9.8')), 'total_rows', 2, 'truncated', false)),
(2, 6, 'Deslizamento de Rodas em Piso Molhado', 'Testes controlados de derrapagem com robô omnidirecional em ambiente industrial.', 'v2.0', 'publico', 'publicado', 0.00, 200.000, 'Robotino Festo + Bosch BNO055', 'wired', 'storage/datasets/6/2/deslizamento_piso_molhado.csv', NULL),
(3, 3, 'Subida de Degraus e Obstáculos com Quadrúpede', 'Força de contacto e IMU durante subida de escadas de 18 cm.', 'v1.0', 'privado', 'publicado', 0.00, 400.000, 'Boston Dynamics Spot', 'wireless', 'storage/datasets/3/3/quadrupede_degraus.csv', NULL),
(4, 6, 'Vibração Espectral de Braço Robótico Industrial', 'Sinais de vibração em 6-DOF durante operações de fresagem leve.', 'v1.0', 'privado', 'publicado', 15.00, 1000.000, 'UR5e + PCB Piezotronics', 'wired', 'storage/datasets/6/4/vibracao_ur5e.csv', NULL),
(5, 3, 'Navegação Exterior em Robô Agrícola com GPS e IMU', 'Recolha em vinha com declive entre 5% e 15%.', 'v1.1', 'publico', 'publicado', 0.00, 50.000, 'Husky A200 + u-blox ZED-F9P', 'wireless', 'storage/datasets/3/5/agro_gps_imu.csv', NULL),
(6, 6, 'Voo Estacionário de Drone sob Rajadas de Vento', 'Telemetria de quadrotor sujeito a perturbações laterais em túnel de vento.', 'v1.0', 'publico', 'publicado', 0.00, 250.000, 'PX4 Holybro S500', 'wireless', 'storage/datasets/6/6/drone_vento.csv', NULL),
(7, 3, 'Trajetórias de Calibração Sensor-to-Sensor', 'Movimentos em 8 para calibração extrínseca IMU-Odometria.', 'v1.0', 'publico', 'publicado', 0.00, 200.000, 'Clearpath Jackal', 'wired', 'storage/datasets/3/7/calibracao_sensor_to_sensor.csv', NULL),
(8, 6, 'Locomoção em Relva Alta e Lama (Quadrúpede)', 'Marcha trote e crawl em terreno deformável exterior.', 'v1.0', 'privado', 'publicado', 20.00, 300.000, 'Unitree Go1 Edu', 'wireless', 'storage/datasets/6/8/relva_lama_go1.csv', NULL),
(9, 3, 'Impacto e Choque em Manipulação Robótica', 'Picos de força e torque durante contacto rígido de garra paralela.', 'v1.0', 'publico', 'publicado', 0.00, 500.000, 'Franka Emika Panda', 'wired', 'storage/datasets/3/9/impacto_manipulador.csv', NULL),
(10, 6, 'Navegação em Pomares Sem Cobertura GPS', 'Dead-reckoning puro por encoders e giroscópio sob copa densa.', 'v1.0', 'publico', 'publicado', 0.00, 100.000, 'AgriBot Custom V2', 'wired', 'storage/datasets/6/10/pomar_dead_reckoning.csv', NULL),
(11, 3, 'Manobras Agressivas de Quadrotor em Espaço Confinado', 'Acelerações até 3G e inversões rápidas em arena indoor.', 'v1.0', 'publico', 'publicado', 0.00, 500.000, 'Crazyflie 2.1 + Optitrack', 'wireless', 'storage/datasets/3/11/quadrotor_confinado.csv', NULL),
(12, 6, 'Repetibilidade de Trajetória em Robô de Entrega', '10 voltas idênticas em corredor hospitalar para estudo de deriva.', 'v1.0', 'privado', 'rascunho', 0.00, 100.000, 'MiR100 Autonomous', 'wired', 'storage/datasets/6/12/entrega_repetibilidade.csv', NULL);

-- ------------------------------------------------------------------------------
-- 3. Sensores dos Datasets (dataset_sensors)
-- ------------------------------------------------------------------------------
INSERT INTO dataset_sensors (sensor_id, dataset_id, model, position, details) VALUES
(1, 1, 'Xsens MTi-3 IMU', 'Centro do Chassi', 'Acelerómetro 3 eixos + Giroscópio 3 eixos calibrados'),
(2, 1, 'Encoders Óticos HEDS-5540', 'Eixo das Rodas', 'Odometria diferencial esquerda/direita (2048 CPR)'),
(3, 2, 'Bosch BNO055', 'Base Central', 'IMU 9-DOF em modo NDOF'),
(4, 3, 'Spot Internal IMU + Joint Encoders', 'Corpo Principal e Patas', 'Telemetria interna a 400 Hz'),
(5, 4, 'PCB Piezotronics 352C33', 'Flange do Efetuador', 'Acelerómetro piezoelétrico triaxial de alta frequência'),
(6, 5, 'u-blox ZED-F9P RTK', 'Mastro Superior (+65 cm)', 'GNSS RTK precisão centimétrica + NMEA'),
(7, 5, 'VectorNav VN-100', 'Caixa de Eletrónica', 'IMU tática com compensação térmica'),
(8, 6, 'Pixhawk 6X Dual IMU', 'Centro de Massa', 'ICM-42688-P + Barómetro MS5611'),
(9, 7, 'MicroStrain 3DM-GX5-25', 'Plataforma Superior', 'AHRS + encoders das 4 rodas'),
(10, 9, 'ATI Mini45 F/T', 'Pulso do Manipulador', 'Força Fx, Fy, Fz e Torque Tx, Ty, Tz'),
(11, 11, 'BMI088 Onboard IMU', 'PCB Central', 'Sincronizado com Optitrack');

-- ------------------------------------------------------------------------------
-- 4. Tags (incluindo plataformas robóticas como tags)
-- ------------------------------------------------------------------------------
INSERT INTO tags (tag_id, name) VALUES
(1, 'robo-diferencial'),
(2, 'robo-omnidirecional'),
(3, 'quadrupede'),
(4, 'manipulador-6dof'),
(5, 'robo-agricola'),
(6, 'drone-uav'),
(7, 'imu'),
(8, 'odometria'),
(9, 'gps-rtk'),
(10, 'vibracao'),
(11, 'forca-torque'),
(12, 'indoor'),
(13, 'outdoor');

INSERT INTO dataset_tags (dataset_id, tag_id) VALUES
(1, 1), (1, 7), (1, 8), (1, 12),
(2, 2), (2, 7), (2, 8), (2, 12),
(3, 3), (3, 7), (3, 11), (3, 12),
(4, 4), (4, 10), (4, 12),
(5, 5), (5, 7), (5, 9), (5, 13),
(6, 6), (6, 7), (6, 13),
(7, 1), (7, 7), (7, 8),
(8, 3), (8, 7), (8, 13),
(9, 4), (9, 11), (9, 12),
(10, 5), (10, 7), (10, 8), (10, 13),
(11, 6), (11, 7), (11, 12);

-- ------------------------------------------------------------------------------
-- 5. Pedidos e Concessões de Acesso (dataset_access)
-- ------------------------------------------------------------------------------
INSERT INTO dataset_access (access_id, dataset_id, user_id, status, justification, proof_path, requested_at, decided_by, decided_at, decision_note) VALUES
(1, 3, 4, 'aprovado', 'Validação de algoritmo de locomoção em escadas no mestrado FEUP.', NULL, DATE_SUB(NOW(), INTERVAL 10 DAY), 3, DATE_SUB(NOW(), INTERVAL 9 DAY), 'Acesso académico aprovado pelo autor.'),
(2, 4, 5, 'em_validacao', 'Análise espectral de vibração em robôs industriais (UA).', 'storage/payments/req_2_carlos_ur5e.pdf', DATE_SUB(NOW(), INTERVAL 2 DAY), NULL, NULL, NULL),
(3, 3, 6, 'pendente', 'Benchmark comparativo entre quadrúpedes em ambiente indoor.', NULL, DATE_SUB(NOW(), INTERVAL 1 DAY), NULL, NULL, NULL),
(4, 8, 4, 'rejeitado', 'Teste exploratório de terreno deformável.', 'storage/payments/req_4_ana_ilegivel.png', DATE_SUB(NOW(), INTERVAL 6 DAY), 2, DATE_SUB(NOW(), INTERVAL 5 DAY), 'Comprovativo cortado e ilegível.');

-- ------------------------------------------------------------------------------
-- 6. Downloads (múltiplos meses para vw_monthly_downloads)
-- ------------------------------------------------------------------------------
INSERT INTO downloads (dataset_id, user_id, downloaded_at) VALUES
(1, 4, DATE_SUB(NOW(), INTERVAL 2 MONTH)),
(1, 5, DATE_SUB(NOW(), INTERVAL 2 MONTH)),
(1, 6, DATE_SUB(NOW(), INTERVAL 1 MONTH)),
(1, 7, DATE_SUB(NOW(), INTERVAL 15 DAY)),
(1, 2, DATE_SUB(NOW(), INTERVAL 5 DAY)),
(2, 4, DATE_SUB(NOW(), INTERVAL 1 MONTH)),
(2, 5, DATE_SUB(NOW(), INTERVAL 20 DAY)),
(2, 3, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(3, 4, DATE_SUB(NOW(), INTERVAL 8 DAY)),
(5, 4, DATE_SUB(NOW(), INTERVAL 12 DAY)),
(5, 5, DATE_SUB(NOW(), INTERVAL 9 DAY)),
(6, 4, DATE_SUB(NOW(), INTERVAL 6 DAY)),
(6, 5, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(6, 3, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(9, 5, DATE_SUB(NOW(), INTERVAL 1 DAY));

-- ------------------------------------------------------------------------------
-- 7. Avaliações Qualitativas (reviews: -1 Mau, 0 Neutro, 1 Bom)
--    - Dataset 1: 3x Bom -> média 1.00 ('bom')
--    - Dataset 2: 2x Bom + 1x Neutro -> média 0.67 ('bom')
--    - Dataset 5: 1x Bom + 2x Neutro -> média 0.33 ('neutro')
--    - Dataset 6: 3x Mau -> média -1.00 ('mau') para testar Q6
-- ------------------------------------------------------------------------------
INSERT INTO reviews (review_id, dataset_id, user_id, rating, comment, hidden, created_at) VALUES
(1, 1, 4, 1, 'Dados perfeitos, sincronização IMU/encoders impecável para ROS 2.', FALSE, DATE_SUB(NOW(), INTERVAL 12 DAY)),
(2, 1, 5, 1, 'Sem ruído espúrio e metadados muito claros.', FALSE, DATE_SUB(NOW(), INTERVAL 10 DAY)),
(3, 1, 6, 1, 'Referência sólida para SLAM indoor.', FALSE, DATE_SUB(NOW(), INTERVAL 8 DAY)),
(4, 2, 4, 1, 'Excelente captura de deslizamento em piso molhado.', FALSE, DATE_SUB(NOW(), INTERVAL 7 DAY)),
(5, 2, 5, 0, 'Bom dataset, mas faltam notas sobre coeficiente de atrito.', FALSE, DATE_SUB(NOW(), INTERVAL 6 DAY)),
(6, 2, 3, 1, 'Muito útil para estimação de escorregamento.', FALSE, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(7, 5, 4, 1, 'Sinal RTK muito estável em zona aberta.', FALSE, DATE_SUB(NOW(), INTERVAL 9 DAY)),
(8, 5, 5, 0, 'Taxa de 50 Hz suficiente, mas com alguma vibração na caixa.', FALSE, DATE_SUB(NOW(), INTERVAL 6 DAY)),
(9, 5, 6, 0, 'Metadados corretos, útil para testes básicos.', FALSE, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(10, 6, 4, -1, 'Saturação frequente nos eixos durante rajadas fortes.', FALSE, DATE_SUB(NOW(), INTERVAL 5 DAY)),
(11, 6, 5, -1, 'Timestamps com saltos irregulares sem explicação.', FALSE, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(12, 6, 3, -1, 'Difícil de alinhar sem calibração descrita.', FALSE, DATE_SUB(NOW(), INTERVAL 1 DAY));

-- ------------------------------------------------------------------------------
-- 8. Reports (denúncias de datasets + sinalização de utilizador)
-- ------------------------------------------------------------------------------
INSERT INTO reports (report_id, reporter_id, dataset_id, target_user_id, category, description, status, resolved_by, resolved_at, resolution_note, created_at) VALUES
(1, 4, 5, NULL, 'metadados_incorretos', 'A frequência indicada na ficha do GPS aparece a 50 Hz mas os pacotes NMEA estão a 10 Hz.', 'aberto', NULL, NULL, NULL, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(2, 2, NULL, 7, 'comportamento', 'Envio repetido de mensagens comerciais externas não solicitadas.', 'em_analise', NULL, NULL, NULL, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(3, 5, 6, NULL, 'ficheiro_corrompido', 'Suspeita de valores saturados na coluna az.', 'resolvido', 2, DATE_SUB(NOW(), INTERVAL 2 DAY), 'Contribuidor notificado para rever calibração.', DATE_SUB(NOW(), INTERVAL 7 DAY)),
(4, 4, NULL, 9, 'comportamento', 'Utilizador reincidente em comentários ofensivos nas reviews.', 'aberto', NULL, NULL, NULL, DATE_SUB(NOW(), INTERVAL 1 DAY));

-- ------------------------------------------------------------------------------
-- 9. Certificações (certifications)
-- ------------------------------------------------------------------------------
INSERT INTO certifications (cert_id, dataset_id, status, robot_desc, env_desc, evidence_path, requested_at, decided_by, decided_at, decision_note) VALUES
(1, 1, 'aprovado', 'TurtleBot4 com Xsens MTi-3 montada no centro geométrico.', 'Corredor do piso 2 do ISEP, temperatura controlada a 21 C.', 'storage/evidence/cert_1_turtlebot_setup.jpg', DATE_SUB(NOW(), INTERVAL 20 DAY), 2, DATE_SUB(NOW(), INTERVAL 18 DAY), 'Evidências fotográficas e folha de calibração verificadas.'),
(2, 2, 'aprovado', 'Robotino Festo omnidirecional com Bosch BNO055 e proteção IP.', 'Pavilhão de ensaios industriais com película de água controlada.', 'storage/evidence/cert_2_robotino_piso.pdf', DATE_SUB(NOW(), INTERVAL 15 DAY), 2, DATE_SUB(NOW(), INTERVAL 14 DAY), 'Setup real validado sem indícios de geração sintética.'),
(3, 3, 'pendente', 'Boston Dynamics Spot com payload IMU adicional no dorso.', 'Escadaria de betão interior de 12 degraus.', 'storage/evidence/cert_3_spot_degraus.jpg', DATE_SUB(NOW(), INTERVAL 1 DAY), NULL, NULL, NULL);

-- ------------------------------------------------------------------------------
-- 10. Mensagens (messages — thread via parent_id)
-- ------------------------------------------------------------------------------
INSERT INTO messages (message_id, dataset_id, sender_id, receiver_id, parent_id, body, created_at, read_at) VALUES
(1, 1, 4, 3, NULL, 'Olá Rui, os valores do eixo Z da IMU já descontam a gravidade (+9.81 m/s^2)?', DATE_SUB(NOW(), INTERVAL 4 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY)),
(2, 1, 3, 4, 1, 'Olá Ana! Não, estão em bruto com a gravidade incluída no eixo Z positivo.', DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY)),
(3, 4, 5, 6, NULL, 'Boa tarde Mariana, é possível partilhar a frequência de corte do filtro anti-aliasing?', DATE_SUB(NOW(), INTERVAL 1 DAY), NULL);

SET FOREIGN_KEY_CHECKS = 1;
