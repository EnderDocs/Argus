/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.20-11.8.10-MariaDB, for debian-linux-gnu (x86_64)
--
-- Host: localhost    Database: argus_db
-- ------------------------------------------------------
-- Server version	11.8.10-MariaDB-ubu2404

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*M!100616 SET @OLD_NOTE_VERBOSITY=@@NOTE_VERBOSITY, NOTE_VERBOSITY=0 */;

--
-- Table structure for table `account_emailaddress`
--

DROP TABLE IF EXISTS `account_emailaddress`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `account_emailaddress` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `email` varchar(254) NOT NULL,
  `verified` tinyint(1) NOT NULL,
  `primary` tinyint(1) NOT NULL,
  `user_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `account_emailaddress_user_id_email_987c8728_uniq` (`user_id`,`email`),
  KEY `account_emailaddress_email_03be32b2` (`email`),
  CONSTRAINT `account_emailaddress_user_id_2c513194_fk_users_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `account_emailaddress`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `account_emailaddress` WRITE;
/*!40000 ALTER TABLE `account_emailaddress` DISABLE KEYS */;
/*!40000 ALTER TABLE `account_emailaddress` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `account_emailconfirmation`
--

DROP TABLE IF EXISTS `account_emailconfirmation`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `account_emailconfirmation` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `created` datetime(6) NOT NULL,
  `sent` datetime(6) DEFAULT NULL,
  `key` varchar(64) NOT NULL,
  `email_address_id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `key` (`key`),
  KEY `account_emailconfirm_email_address_id_5b7f8c58_fk_account_e` (`email_address_id`),
  CONSTRAINT `account_emailconfirm_email_address_id_5b7f8c58_fk_account_e` FOREIGN KEY (`email_address_id`) REFERENCES `account_emailaddress` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `account_emailconfirmation`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `account_emailconfirmation` WRITE;
/*!40000 ALTER TABLE `account_emailconfirmation` DISABLE KEYS */;
/*!40000 ALTER TABLE `account_emailconfirmation` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `auth_group`
--

DROP TABLE IF EXISTS `auth_group`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_group` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_group`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `auth_group` WRITE;
/*!40000 ALTER TABLE `auth_group` DISABLE KEYS */;
/*!40000 ALTER TABLE `auth_group` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `auth_group_permissions`
--

DROP TABLE IF EXISTS `auth_group_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_group_permissions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `group_id` int(11) NOT NULL,
  `permission_id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_group_permissions_group_id_permission_id_0cd325b0_uniq` (`group_id`,`permission_id`),
  KEY `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` (`permission_id`),
  CONSTRAINT `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  CONSTRAINT `auth_group_permissions_group_id_b120cbf9_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_group_permissions`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `auth_group_permissions` WRITE;
/*!40000 ALTER TABLE `auth_group_permissions` DISABLE KEYS */;
/*!40000 ALTER TABLE `auth_group_permissions` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `auth_permission`
--

DROP TABLE IF EXISTS `auth_permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `auth_permission` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `content_type_id` int(11) NOT NULL,
  `codename` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_permission_content_type_id_codename_01ab375a_uniq` (`content_type_id`,`codename`),
  CONSTRAINT `auth_permission_content_type_id_2f476e4b_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=105 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `auth_permission`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `auth_permission` WRITE;
/*!40000 ALTER TABLE `auth_permission` DISABLE KEYS */;
INSERT INTO `auth_permission` VALUES
(1,'Can add log entry',1,'add_logentry'),
(2,'Can change log entry',1,'change_logentry'),
(3,'Can delete log entry',1,'delete_logentry'),
(4,'Can view log entry',1,'view_logentry'),
(5,'Can add permission',2,'add_permission'),
(6,'Can change permission',2,'change_permission'),
(7,'Can delete permission',2,'delete_permission'),
(8,'Can view permission',2,'view_permission'),
(9,'Can add group',3,'add_group'),
(10,'Can change group',3,'change_group'),
(11,'Can delete group',3,'delete_group'),
(12,'Can view group',3,'view_group'),
(13,'Can add content type',4,'add_contenttype'),
(14,'Can change content type',4,'change_contenttype'),
(15,'Can delete content type',4,'delete_contenttype'),
(16,'Can view content type',4,'view_contenttype'),
(17,'Can add session',5,'add_session'),
(18,'Can change session',5,'change_session'),
(19,'Can delete session',5,'delete_session'),
(20,'Can view session',5,'view_session'),
(21,'Can add site',6,'add_site'),
(22,'Can change site',6,'change_site'),
(23,'Can delete site',6,'delete_site'),
(24,'Can view site',6,'view_site'),
(25,'Can add email address',7,'add_emailaddress'),
(26,'Can change email address',7,'change_emailaddress'),
(27,'Can delete email address',7,'delete_emailaddress'),
(28,'Can view email address',7,'view_emailaddress'),
(29,'Can add email confirmation',8,'add_emailconfirmation'),
(30,'Can change email confirmation',8,'change_emailconfirmation'),
(31,'Can delete email confirmation',8,'delete_emailconfirmation'),
(32,'Can view email confirmation',8,'view_emailconfirmation'),
(33,'Can add social account',9,'add_socialaccount'),
(34,'Can change social account',9,'change_socialaccount'),
(35,'Can delete social account',9,'delete_socialaccount'),
(36,'Can view social account',9,'view_socialaccount'),
(37,'Can add social application',10,'add_socialapp'),
(38,'Can change social application',10,'change_socialapp'),
(39,'Can delete social application',10,'delete_socialapp'),
(40,'Can view social application',10,'view_socialapp'),
(41,'Can add social application token',11,'add_socialtoken'),
(42,'Can change social application token',11,'change_socialtoken'),
(43,'Can delete social application token',11,'delete_socialtoken'),
(44,'Can view social application token',11,'view_socialtoken'),
(45,'Can add user',12,'add_user'),
(46,'Can change user',12,'change_user'),
(47,'Can delete user',12,'delete_user'),
(48,'Can view user',12,'view_user'),
(49,'Can add dataset catalog',13,'add_datasetcatalog'),
(50,'Can change dataset catalog',13,'change_datasetcatalog'),
(51,'Can delete dataset catalog',13,'delete_datasetcatalog'),
(52,'Can view dataset catalog',13,'view_datasetcatalog'),
(53,'Can add dataset',14,'add_dataset'),
(54,'Can change dataset',14,'change_dataset'),
(55,'Can delete dataset',14,'delete_dataset'),
(56,'Can view dataset',14,'view_dataset'),
(57,'Can add dataset sensor',15,'add_datasetsensor'),
(58,'Can change dataset sensor',15,'change_datasetsensor'),
(59,'Can delete dataset sensor',15,'delete_datasetsensor'),
(60,'Can view dataset sensor',15,'view_datasetsensor'),
(61,'Can add tag',16,'add_tag'),
(62,'Can change tag',16,'change_tag'),
(63,'Can delete tag',16,'delete_tag'),
(64,'Can view tag',16,'view_tag'),
(65,'Can add dataset tag',17,'add_datasettag'),
(66,'Can change dataset tag',17,'change_datasettag'),
(67,'Can delete dataset tag',17,'delete_datasettag'),
(68,'Can view dataset tag',17,'view_datasettag'),
(69,'Can add dataset access',18,'add_datasetaccess'),
(70,'Can change dataset access',18,'change_datasetaccess'),
(71,'Can delete dataset access',18,'delete_datasetaccess'),
(72,'Can view dataset access',18,'view_datasetaccess'),
(73,'Can add download',19,'add_download'),
(74,'Can change download',19,'change_download'),
(75,'Can delete download',19,'delete_download'),
(76,'Can view download',19,'view_download'),
(77,'Can add review',20,'add_review'),
(78,'Can change review',20,'change_review'),
(79,'Can delete review',20,'delete_review'),
(80,'Can view review',20,'view_review'),
(81,'Can add report',21,'add_report'),
(82,'Can change report',21,'change_report'),
(83,'Can delete report',21,'delete_report'),
(84,'Can view report',21,'view_report'),
(85,'Can add certification',22,'add_certification'),
(86,'Can change certification',22,'change_certification'),
(87,'Can delete certification',22,'delete_certification'),
(88,'Can view certification',22,'view_certification'),
(89,'Can add message',23,'add_message'),
(90,'Can change message',23,'change_message'),
(91,'Can delete message',23,'delete_message'),
(92,'Can view message',23,'view_message'),
(93,'Can add admin dashboard',24,'add_admindashboard'),
(94,'Can change admin dashboard',24,'change_admindashboard'),
(95,'Can delete admin dashboard',24,'delete_admindashboard'),
(96,'Can view admin dashboard',24,'view_admindashboard'),
(97,'Can add role distribution',25,'add_roledistribution'),
(98,'Can change role distribution',25,'change_roledistribution'),
(99,'Can delete role distribution',25,'delete_roledistribution'),
(100,'Can view role distribution',25,'view_roledistribution'),
(101,'Can add monthly downloads',26,'add_monthlydownloads'),
(102,'Can change monthly downloads',26,'change_monthlydownloads'),
(103,'Can delete monthly downloads',26,'delete_monthlydownloads'),
(104,'Can view monthly downloads',26,'view_monthlydownloads');
/*!40000 ALTER TABLE `auth_permission` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `certifications`
--

DROP TABLE IF EXISTS `certifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `certifications` (
  `cert_id` bigint(20) NOT NULL AUTO_INCREMENT,
  `dataset_id` bigint(20) NOT NULL,
  `status` enum('pendente','aprovado','rejeitado') NOT NULL DEFAULT 'pendente',
  `robot_desc` text NOT NULL,
  `env_desc` text NOT NULL,
  `evidence_path` varchar(500) DEFAULT NULL COMMENT 'Evidências em storage/evidence/',
  `requested_at` datetime NOT NULL DEFAULT current_timestamp(),
  `decided_by` bigint(20) DEFAULT NULL,
  `decided_at` datetime DEFAULT NULL,
  `decision_note` text DEFAULT NULL,
  `pending_dataset_id` bigint(20) GENERATED ALWAYS AS (case when `status` = 'pendente' then `dataset_id` else NULL end) STORED,
  PRIMARY KEY (`cert_id`),
  UNIQUE KEY `uq_cert_pending_dataset` (`pending_dataset_id`),
  KEY `fk_cert_decided_by` (`decided_by`),
  KEY `idx_cert_dataset_status` (`dataset_id`,`status`),
  CONSTRAINT `fk_cert_dataset` FOREIGN KEY (`dataset_id`) REFERENCES `datasets` (`dataset_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_cert_decided_by` FOREIGN KEY (`decided_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL,
  CONSTRAINT `chk_cert_decision` CHECK (`status` = 'pendente' or `decision_note` is not null and trim(`decision_note`) <> '')
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `certifications`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `certifications` WRITE;
/*!40000 ALTER TABLE `certifications` DISABLE KEYS */;
INSERT INTO `certifications` VALUES
(1,1,'aprovado','TurtleBot4 com Xsens MTi-3 montada no centro geométrico.','Corredor do piso 2 do ISEP, temperatura controlada a 21 C.','storage/evidence/cert_1_turtlebot_setup.jpg','2026-11-26 00:41:24',2,'2026-11-28 00:41:24','Evidências fotográficas e folha de calibração verificadas.',NULL),
(2,2,'aprovado','Robotino Festo omnidirecional com Bosch BNO055 e proteção IP.','Pavilhão de ensaios industriais com película de água controlada.','storage/evidence/cert_2_robotino_piso.pdf','2026-12-01 00:41:24',2,'2026-12-02 00:41:24','Setup real validado sem indícios de geração sintética.',NULL),
(3,3,'pendente','Boston Dynamics Spot com payload IMU adicional no dorso.','Escadaria de betão interior de 12 degraus.','storage/evidence/cert_3_spot_degraus.jpg','2026-12-15 00:41:24',NULL,NULL,NULL,3);
/*!40000 ALTER TABLE `certifications` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `dataset_access`
--

DROP TABLE IF EXISTS `dataset_access`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `dataset_access` (
  `access_id` bigint(20) NOT NULL AUTO_INCREMENT,
  `dataset_id` bigint(20) NOT NULL,
  `user_id` bigint(20) NOT NULL,
  `status` enum('pendente','em_validacao','aprovado','rejeitado') NOT NULL DEFAULT 'pendente',
  `justification` text NOT NULL,
  `proof_path` varchar(500) DEFAULT NULL COMMENT 'Comprovativo em storage/payments quando price > 0',
  `requested_at` datetime NOT NULL DEFAULT current_timestamp(),
  `decided_by` bigint(20) DEFAULT NULL,
  `decided_at` datetime DEFAULT NULL,
  `decision_note` text DEFAULT NULL,
  PRIMARY KEY (`access_id`),
  UNIQUE KEY `uq_access_dataset_user` (`dataset_id`,`user_id`),
  KEY `fk_access_user` (`user_id`),
  KEY `fk_access_decided_by` (`decided_by`),
  KEY `idx_access_status` (`status`,`requested_at`),
  CONSTRAINT `fk_access_dataset` FOREIGN KEY (`dataset_id`) REFERENCES `datasets` (`dataset_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_access_decided_by` FOREIGN KEY (`decided_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL,
  CONSTRAINT `fk_access_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `chk_access_decision` CHECK (`status` in ('pendente','em_validacao') or `decision_note` is not null and trim(`decision_note`) <> '')
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dataset_access`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `dataset_access` WRITE;
/*!40000 ALTER TABLE `dataset_access` DISABLE KEYS */;
INSERT INTO `dataset_access` VALUES
(1,3,4,'aprovado','Validação de algoritmo de locomoção em escadas no mestrado FEUP.',NULL,'2026-12-06 00:41:24',3,'2026-12-07 00:41:24','Acesso académico aprovado pelo autor.'),
(2,4,5,'em_validacao','Análise espectral de vibração em robôs industriais (UA).','storage/payments/req_2_carlos_ur5e.pdf','2026-12-14 00:41:24',NULL,NULL,NULL),
(3,3,6,'pendente','Benchmark comparativo entre quadrúpedes em ambiente indoor.',NULL,'2026-12-15 00:41:24',NULL,NULL,NULL),
(4,8,4,'rejeitado','Teste exploratório de terreno deformável.','storage/payments/req_4_ana_ilegivel.png','2026-12-10 00:41:24',2,'2026-12-11 00:41:24','Comprovativo cortado e ilegível.');
/*!40000 ALTER TABLE `dataset_access` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_uca1400_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`argus_user`@`%`*/ /*!50003 TRIGGER trg_access_only_private
BEFORE INSERT ON dataset_access
FOR EACH ROW
BEGIN
    IF (SELECT visibility FROM datasets WHERE dataset_id = NEW.dataset_id) = 'publico' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Datasets publicos nao geram pedidos de acesso';
    END IF;
END 
*/;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `dataset_sensors`
--

DROP TABLE IF EXISTS `dataset_sensors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `dataset_sensors` (
  `sensor_id` bigint(20) NOT NULL AUTO_INCREMENT,
  `dataset_id` bigint(20) NOT NULL,
  `model` varchar(120) NOT NULL,
  `position` varchar(120) NOT NULL,
  `details` text DEFAULT NULL,
  PRIMARY KEY (`sensor_id`),
  KEY `fk_sensors_dataset` (`dataset_id`),
  CONSTRAINT `fk_sensors_dataset` FOREIGN KEY (`dataset_id`) REFERENCES `datasets` (`dataset_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dataset_sensors`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `dataset_sensors` WRITE;
/*!40000 ALTER TABLE `dataset_sensors` DISABLE KEYS */;
INSERT INTO `dataset_sensors` VALUES
(1,1,'Xsens MTi-3 IMU','Centro do Chassi','Acelerómetro 3 eixos + Giroscópio 3 eixos calibrados'),
(2,1,'Encoders Óticos HEDS-5540','Eixo das Rodas','Odometria diferencial esquerda/direita (2048 CPR)'),
(3,2,'Bosch BNO055','Base Central','IMU 9-DOF em modo NDOF'),
(4,3,'Spot Internal IMU + Joint Encoders','Corpo Principal e Patas','Telemetria interna a 400 Hz'),
(5,4,'PCB Piezotronics 352C33','Flange do Efetuador','Acelerómetro piezoelétrico triaxial de alta frequência'),
(6,5,'u-blox ZED-F9P RTK','Mastro Superior (+65 cm)','GNSS RTK precisão centimétrica + NMEA'),
(7,5,'VectorNav VN-100','Caixa de Eletrónica','IMU tática com compensação térmica'),
(8,6,'Pixhawk 6X Dual IMU','Centro de Massa','ICM-42688-P + Barómetro MS5611'),
(9,7,'MicroStrain 3DM-GX5-25','Plataforma Superior','AHRS + encoders das 4 rodas'),
(10,9,'ATI Mini45 F/T','Pulso do Manipulador','Força Fx, Fy, Fz e Torque Tx, Ty, Tz'),
(11,11,'BMI088 Onboard IMU','PCB Central','Sincronizado com Optitrack');
/*!40000 ALTER TABLE `dataset_sensors` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `dataset_tags`
--

DROP TABLE IF EXISTS `dataset_tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `dataset_tags` (
  `dataset_id` bigint(20) NOT NULL,
  `tag_id` bigint(20) NOT NULL,
  PRIMARY KEY (`dataset_id`,`tag_id`),
  KEY `fk_dataset_tags_tag` (`tag_id`),
  CONSTRAINT `fk_dataset_tags_dataset` FOREIGN KEY (`dataset_id`) REFERENCES `datasets` (`dataset_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_dataset_tags_tag` FOREIGN KEY (`tag_id`) REFERENCES `tags` (`tag_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dataset_tags`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `dataset_tags` WRITE;
/*!40000 ALTER TABLE `dataset_tags` DISABLE KEYS */;
INSERT INTO `dataset_tags` VALUES
(1,1),
(7,1),
(2,2),
(3,3),
(8,3),
(4,4),
(9,4),
(5,5),
(10,5),
(6,6),
(11,6),
(1,7),
(2,7),
(3,7),
(5,7),
(6,7),
(7,7),
(8,7),
(10,7),
(11,7),
(1,8),
(2,8),
(7,8),
(10,8),
(5,9),
(4,10),
(3,11),
(9,11),
(1,12),
(2,12),
(3,12),
(4,12),
(9,12),
(11,12),
(5,13),
(6,13),
(8,13),
(10,13);
/*!40000 ALTER TABLE `dataset_tags` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `datasets`
--

DROP TABLE IF EXISTS `datasets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `datasets` (
  `dataset_id` bigint(20) NOT NULL AUTO_INCREMENT,
  `owner_id` bigint(20) NOT NULL,
  `name` varchar(200) NOT NULL,
  `description` text NOT NULL,
  `dataset_version` varchar(100) NOT NULL DEFAULT 'v1.0' COMMENT 'Versão indicada pelo utilizador (informativa)',
  `visibility` enum('publico','privado') NOT NULL DEFAULT 'publico',
  `status` enum('publicado','escondido','rascunho') NOT NULL DEFAULT 'publicado',
  `price` decimal(10,2) NOT NULL DEFAULT 0.00,
  `sample_rate` decimal(10,3) DEFAULT NULL COMMENT 'Taxa de amostragem global do dataset (Hz)',
  `device_model` varchar(150) DEFAULT NULL,
  `connection` enum('wired','wireless') NOT NULL DEFAULT 'wired',
  `file_path` varchar(500) NOT NULL COMMENT 'Caminho relativo: storage/datasets/{user_id}/{dataset_id}/{filename}.csv',
  `preview_json` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL COMMENT 'Amostra da série temporal gerada no upload (preview_json)' CHECK (json_valid(`preview_json`)),
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`dataset_id`),
  KEY `fk_datasets_owner` (`owner_id`),
  KEY `idx_datasets_catalog` (`status`,`visibility`,`created_at`),
  CONSTRAINT `fk_datasets_owner` FOREIGN KEY (`owner_id`) REFERENCES `users` (`user_id`),
  CONSTRAINT `chk_datasets_price` CHECK (`price` >= 0.00),
  CONSTRAINT `chk_datasets_public_price` CHECK (`visibility` = 'privado' or `price` = 0.00),
  CONSTRAINT `chk_datasets_sample_rate` CHECK (`sample_rate` is null or `sample_rate` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `datasets`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `datasets` WRITE;
/*!40000 ALTER TABLE `datasets` DISABLE KEYS */;
INSERT INTO `datasets` VALUES
(1,3,'IMU e Odometria em Corredor Fechado','Série temporal de navegação indoor com robô móvel diferencial em piso cerâmico.','v1.2','publico','publicado',0.00,100.000,'TurtleBot4 / Xsens MTi-3','wired','storage/datasets/3/1/imu_odometria_corredor.csv','{\"columns\": [\"timestamp\", \"ax\", \"ay\", \"az\"], \"rows\": [[\"0.00\", \"0.1\", \"0.2\", \"9.8\"], [\"0.01\", \"0.1\", \"0.2\", \"9.8\"]], \"total_rows\": 2, \"truncated\": false}','2026-12-16 00:41:24','2026-12-16 00:41:24'),
(2,6,'Deslizamento de Rodas em Piso Molhado','Testes controlados de derrapagem com robô omnidirecional em ambiente industrial.','v2.0','publico','publicado',0.00,200.000,'Robotino Festo + Bosch BNO055','wired','storage/datasets/6/2/deslizamento_piso_molhado.csv','{\"columns\": [\"timestamp\", \"ax\", \"ay\", \"az\", \"gx\", \"gy\", \"gz\"], \"rows\": [[\"0.0000\", \"0.0786\", \"0.0239\", \"9.8413\", \"0.0195\", \"-0.0368\", \"0.0000\"], [\"0.0050\", \"0.0734\", \"0.0206\", \"9.8354\", \"0.0185\", \"-0.0371\", \"0.0009\"], [\"0.0100\", \"0.0680\", \"0.0172\", \"9.8294\", \"0.0175\", \"-0.0374\", \"0.0019\"], [\"0.0150\", \"0.0626\", \"0.0139\", \"9.8232\", \"0.0165\", \"-0.0376\", \"0.0028\"], [\"0.0200\", \"0.0570\", \"0.0105\", \"9.8170\", \"0.0154\", \"-0.0379\", \"0.0038\"], [\"0.0250\", \"0.0514\", \"0.0071\", \"9.8107\", \"0.0144\", \"-0.0381\", \"0.0047\"], [\"0.0300\", \"0.0457\", \"0.0037\", \"9.8044\", \"0.0133\", \"-0.0383\", \"0.0057\"], [\"0.0350\", \"0.0400\", \"0.0003\", \"9.7982\", \"0.0123\", \"-0.0386\", \"0.0066\"], [\"0.0400\", \"0.0342\", \"-0.0030\", \"9.7920\", \"0.0112\", \"-0.0387\", \"0.0075\"], [\"0.0450\", \"0.0284\", \"-0.0064\", \"9.7860\", \"0.0101\", \"-0.0389\", \"0.0085\"], [\"0.0500\", \"0.0225\", \"-0.0098\", \"9.7800\", \"0.0090\", \"-0.0391\", \"0.0094\"], [\"0.0550\", \"0.0166\", \"-0.0132\", \"9.7743\", \"0.0080\", \"-0.0392\", \"0.0103\"], [\"0.0600\", \"0.0106\", \"-0.0166\", \"9.7688\", \"0.0069\", \"-0.0394\", \"0.0113\"], [\"0.0650\", \"0.0047\", \"-0.0199\", \"9.7636\", \"0.0058\", \"-0.0395\", \"0.0122\"], [\"0.0700\", \"-0.0012\", \"-0.0233\", \"9.7586\", \"0.0047\", \"-0.0396\", \"0.0132\"], [\"0.0750\", \"-0.0072\", \"-0.0266\", \"9.7539\", \"0.0036\", \"-0.0397\", \"0.0141\"], [\"0.0800\", \"-0.0131\", \"-0.0299\", \"9.7496\", \"0.0025\", \"-0.0398\", \"0.0150\"], [\"0.0850\", \"-0.0190\", \"-0.0331\", \"9.7457\", \"0.0014\", \"-0.0399\", \"0.0160\"], [\"0.0900\", \"-0.0249\", \"-0.0364\", \"9.7422\", \"0.0003\", \"-0.0399\", \"0.0169\"], [\"0.0950\", \"-0.0307\", \"-0.0396\", \"9.7390\", \"-0.0008\", \"-0.0400\", \"0.0178\"], [\"0.1000\", \"-0.0365\", \"-0.0428\", \"9.7364\", \"-0.0019\", \"-0.0400\", \"0.0187\"], [\"0.1050\", \"-0.0422\", \"-0.0460\", \"9.7341\", \"-0.0030\", \"-0.0400\", \"0.0197\"], [\"0.1100\", \"-0.0479\", \"-0.0491\", \"9.7324\", \"-0.0041\", \"-0.0400\", \"0.0206\"], [\"0.1150\", \"-0.0535\", \"-0.0521\", \"9.7311\", \"-0.0052\", \"-0.0400\", \"0.0215\"], [\"0.1200\", \"-0.0590\", \"-0.0552\", \"9.7303\", \"-0.0063\", \"-0.0399\", \"0.0224\"], [\"0.1250\", \"-0.0644\", \"-0.0582\", \"9.7300\", \"-0.0074\", \"-0.0399\", \"0.0233\"], [\"0.1300\", \"-0.0698\", \"-0.0611\", \"9.7302\", \"-0.0085\", \"-0.0398\", \"0.0243\"], [\"0.1350\", \"-0.0750\", \"-0.0640\", \"9.7309\", \"-0.0095\", \"-0.0398\", \"0.0252\"], [\"0.1400\", \"-0.0801\", \"-0.0669\", \"9.7320\", \"-0.0106\", \"-0.0397\", \"0.0261\"], [\"0.1450\", \"-0.0851\", \"-0.0696\", \"9.7337\", \"-0.0117\", \"-0.0396\", \"0.0270\"], [\"0.1500\", \"-0.0900\", \"-0.0724\", \"9.7358\", \"-0.0128\", \"-0.0395\", \"0.0279\"], [\"0.1550\", \"-0.0948\", \"-0.0751\", \"9.7384\", \"-0.0138\", \"-0.0393\", \"0.0288\"], [\"0.1600\", \"-0.0994\", \"-0.0777\", \"9.7414\", \"-0.0149\", \"-0.0392\", \"0.0297\"], [\"0.1650\", \"-0.1039\", \"-0.0802\", \"9.7449\", \"-0.0159\", \"-0.0390\", \"0.0306\"], [\"0.1700\", \"-0.1082\", \"-0.0827\", \"9.7487\", \"-0.0170\", \"-0.0389\", \"0.0315\"], [\"0.1750\", \"-0.1124\", \"-0.0851\", \"9.7529\", \"-0.0180\", \"-0.0387\", \"0.0324\"], [\"0.1800\", \"-0.1164\", \"-0.0875\", \"9.7575\", \"-0.0190\", \"-0.0385\", \"0.0333\"], [\"0.1850\", \"-0.1202\", \"-0.0898\", \"9.7624\", \"-0.0200\", \"-0.0383\", \"0.0342\"], [\"0.1900\", \"-0.1239\", \"-0.0920\", \"9.7676\", \"-0.0210\", \"-0.0380\", \"0.0351\"], [\"0.1950\", \"-0.1274\", \"-0.0941\", \"9.7730\", \"-0.0220\", \"-0.0378\", \"0.0359\"], [\"0.2000\", \"-0.1307\", \"-0.0962\", \"9.7787\", \"-0.0230\", \"-0.0375\", \"0.0368\"], [\"0.2050\", \"-0.1338\", \"-0.0982\", \"9.7846\", \"-0.0240\", \"-0.0373\", \"0.0377\"], [\"0.2100\", \"-0.1368\", \"-0.1001\", \"9.7906\", \"-0.0249\", \"-0.0370\", \"0.0386\"], [\"0.2150\", \"-0.1395\", \"-0.1019\", \"9.7968\", \"-0.0259\", \"-0.0367\", \"0.0394\"], [\"0.2200\", \"-0.1421\", \"-0.1037\", \"9.8030\", \"-0.0268\", \"-0.0364\", \"0.0403\"], [\"0.2250\", \"-0.1444\", \"-0.1054\", \"9.8093\", \"-0.0277\", \"-0.0361\", \"0.0412\"], [\"0.2300\", \"-0.1465\", \"-0.1069\", \"9.8156\", \"-0.0286\", \"-0.0357\", \"0.0420\"], [\"0.2350\", \"-0.1485\", \"-0.1084\", \"9.8218\", \"-0.0295\", \"-0.0354\", \"0.0429\"], [\"0.2400\", \"-0.1502\", \"-0.1098\", \"9.8280\", \"-0.0304\", \"-0.0350\", \"0.0437\"], [\"0.2450\", \"-0.1517\", \"-0.1112\", \"9.8340\", \"-0.0313\", \"-0.0347\", \"0.0446\"]], \"total_rows\": 120, \"truncated\": true}','2026-12-16 00:41:24','2026-12-16 00:42:16'),
(3,3,'Subida de Degraus e Obstáculos com Quadrúpede','Força de contacto e IMU durante subida de escadas de 18 cm.','v1.0','privado','publicado',0.00,400.000,'Boston Dynamics Spot','wireless','storage/datasets/3/3/quadrupede_degraus.csv','{\"columns\": [\"timestamp\", \"ax\", \"ay\", \"az\", \"gx\", \"gy\", \"gz\"], \"rows\": [[\"0.0000\", \"-0.1036\", \"-0.0559\", \"9.7441\", \"-0.0412\", \"-0.0227\", \"0.0000\"], [\"0.0025\", \"-0.1052\", \"-0.0574\", \"9.7424\", \"-0.0415\", \"-0.0224\", \"0.0005\"], [\"0.0050\", \"-0.1067\", \"-0.0588\", \"9.7407\", \"-0.0418\", \"-0.0220\", \"0.0009\"], [\"0.0075\", \"-0.1082\", \"-0.0603\", \"9.7392\", \"-0.0421\", \"-0.0217\", \"0.0014\"], [\"0.0100\", \"-0.1097\", \"-0.0618\", \"9.7378\", \"-0.0424\", \"-0.0214\", \"0.0019\"], [\"0.0125\", \"-0.1111\", \"-0.0632\", \"9.7365\", \"-0.0427\", \"-0.0211\", \"0.0024\"], [\"0.0150\", \"-0.1125\", \"-0.0647\", \"9.7353\", \"-0.0430\", \"-0.0208\", \"0.0028\"], [\"0.0175\", \"-0.1139\", \"-0.0661\", \"9.7343\", \"-0.0433\", \"-0.0204\", \"0.0033\"], [\"0.0200\", \"-0.1152\", \"-0.0675\", \"9.7333\", \"-0.0435\", \"-0.0201\", \"0.0038\"], [\"0.0225\", \"-0.1164\", \"-0.0689\", \"9.7325\", \"-0.0438\", \"-0.0198\", \"0.0042\"], [\"0.0250\", \"-0.1176\", \"-0.0703\", \"9.7318\", \"-0.0441\", \"-0.0195\", \"0.0047\"], [\"0.0275\", \"-0.1188\", \"-0.0716\", \"9.7312\", \"-0.0443\", \"-0.0191\", \"0.0052\"], [\"0.0300\", \"-0.1199\", \"-0.0730\", \"9.7307\", \"-0.0446\", \"-0.0188\", \"0.0057\"], [\"0.0325\", \"-0.1210\", \"-0.0743\", \"9.7303\", \"-0.0448\", \"-0.0185\", \"0.0061\"], [\"0.0350\", \"-0.1221\", \"-0.0757\", \"9.7301\", \"-0.0451\", \"-0.0181\", \"0.0066\"], [\"0.0375\", \"-0.1231\", \"-0.0770\", \"9.7300\", \"-0.0453\", \"-0.0178\", \"0.0071\"], [\"0.0400\", \"-0.1240\", \"-0.0783\", \"9.7300\", \"-0.0455\", \"-0.0175\", \"0.0075\"], [\"0.0425\", \"-0.1250\", \"-0.0795\", \"9.7302\", \"-0.0457\", \"-0.0171\", \"0.0080\"], [\"0.0450\", \"-0.1258\", \"-0.0808\", \"9.7304\", \"-0.0460\", \"-0.0168\", \"0.0085\"], [\"0.0475\", \"-0.1266\", \"-0.0820\", \"9.7308\", \"-0.0462\", \"-0.0164\", \"0.0089\"], [\"0.0500\", \"-0.1274\", \"-0.0833\", \"9.7313\", \"-0.0464\", \"-0.0161\", \"0.0094\"], [\"0.0525\", \"-0.1281\", \"-0.0845\", \"9.7320\", \"-0.0466\", \"-0.0157\", \"0.0099\"], [\"0.0550\", \"-0.1288\", \"-0.0857\", \"9.7327\", \"-0.0468\", \"-0.0154\", \"0.0103\"], [\"0.0575\", \"-0.1295\", \"-0.0869\", \"9.7336\", \"-0.0470\", \"-0.0150\", \"0.0108\"], [\"0.0600\", \"-0.1301\", \"-0.0880\", \"9.7346\", \"-0.0472\", \"-0.0147\", \"0.0113\"], [\"0.0625\", \"-0.1306\", \"-0.0892\", \"9.7357\", \"-0.0473\", \"-0.0143\", \"0.0118\"], [\"0.0650\", \"-0.1311\", \"-0.0903\", \"9.7369\", \"-0.0475\", \"-0.0140\", \"0.0122\"], [\"0.0675\", \"-0.1315\", \"-0.0914\", \"9.7382\", \"-0.0477\", \"-0.0136\", \"0.0127\"], [\"0.0700\", \"-0.1319\", \"-0.0925\", \"9.7397\", \"-0.0478\", \"-0.0133\", \"0.0132\"], [\"0.0725\", \"-0.1323\", \"-0.0936\", \"9.7412\", \"-0.0480\", \"-0.0129\", \"0.0136\"], [\"0.0750\", \"-0.1326\", \"-0.0946\", \"9.7429\", \"-0.0482\", \"-0.0126\", \"0.0141\"], [\"0.0775\", \"-0.1328\", \"-0.0957\", \"9.7447\", \"-0.0483\", \"-0.0122\", \"0.0146\"], [\"0.0800\", \"-0.1331\", \"-0.0967\", \"9.7465\", \"-0.0484\", \"-0.0119\", \"0.0150\"], [\"0.0825\", \"-0.1332\", \"-0.0977\", \"9.7485\", \"-0.0486\", \"-0.0115\", \"0.0155\"], [\"0.0850\", \"-0.1333\", \"-0.0986\", \"9.7505\", \"-0.0487\", \"-0.0111\", \"0.0160\"], [\"0.0875\", \"-0.1334\", \"-0.0996\", \"9.7527\", \"-0.0488\", \"-0.0108\", \"0.0164\"], [\"0.0900\", \"-0.1334\", \"-0.1005\", \"9.7549\", \"-0.0489\", \"-0.0104\", \"0.0169\"], [\"0.0925\", \"-0.1334\", \"-0.1014\", \"9.7572\", \"-0.0490\", \"-0.0100\", \"0.0173\"], [\"0.0950\", \"-0.1333\", \"-0.1023\", \"9.7596\", \"-0.0492\", \"-0.0097\", \"0.0178\"], [\"0.0975\", \"-0.1332\", \"-0.1032\", \"9.7621\", \"-0.0492\", \"-0.0093\", \"0.0183\"], [\"0.1000\", \"-0.1330\", \"-0.1041\", \"9.7647\", \"-0.0493\", \"-0.0089\", \"0.0187\"], [\"0.1025\", \"-0.1328\", \"-0.1049\", \"9.7673\", \"-0.0494\", \"-0.0086\", \"0.0192\"], [\"0.1050\", \"-0.1325\", \"-0.1057\", \"9.7700\", \"-0.0495\", \"-0.0082\", \"0.0197\"], [\"0.1075\", \"-0.1322\", \"-0.1065\", \"9.7727\", \"-0.0496\", \"-0.0078\", \"0.0201\"], [\"0.1100\", \"-0.1318\", \"-0.1073\", \"9.7755\", \"-0.0496\", \"-0.0075\", \"0.0206\"], [\"0.1125\", \"-0.1314\", \"-0.1080\", \"9.7784\", \"-0.0497\", \"-0.0071\", \"0.0210\"], [\"0.1150\", \"-0.1309\", \"-0.1088\", \"9.7813\", \"-0.0498\", \"-0.0067\", \"0.0215\"], [\"0.1175\", \"-0.1304\", \"-0.1095\", \"9.7843\", \"-0.0498\", \"-0.0063\", \"0.0220\"], [\"0.1200\", \"-0.1298\", \"-0.1101\", \"9.7873\", \"-0.0499\", \"-0.0060\", \"0.0224\"], [\"0.1225\", \"-0.1292\", \"-0.1108\", \"9.7903\", \"-0.0499\", \"-0.0056\", \"0.0229\"]], \"total_rows\": 120, \"truncated\": true}','2026-12-16 00:41:24','2026-12-16 00:42:16'),
(4,6,'Vibração Espectral de Braço Robótico Industrial','Sinais de vibração em 6-DOF durante operações de fresagem leve.','v1.0','privado','publicado',15.00,1000.000,'UR5e + PCB Piezotronics','wired','storage/datasets/6/4/vibracao_ur5e.csv','{\"columns\": [\"timestamp\", \"ax\", \"ay\", \"az\", \"gx\", \"gy\", \"gz\"], \"rows\": [[\"0.0000\", \"-0.0879\", \"-0.1105\", \"9.7524\", \"-0.0360\", \"0.0278\", \"0.0000\"], [\"0.0010\", \"-0.0871\", \"-0.1107\", \"9.7533\", \"-0.0358\", \"0.0279\", \"0.0002\"], [\"0.0020\", \"-0.0864\", \"-0.1110\", \"9.7542\", \"-0.0357\", \"0.0280\", \"0.0004\"], [\"0.0030\", \"-0.0856\", \"-0.1112\", \"9.7551\", \"-0.0355\", \"0.0281\", \"0.0006\"], [\"0.0040\", \"-0.0848\", \"-0.1115\", \"9.7560\", \"-0.0354\", \"0.0282\", \"0.0008\"], [\"0.0050\", \"-0.0839\", \"-0.1117\", \"9.7570\", \"-0.0352\", \"0.0283\", \"0.0009\"], [\"0.0060\", \"-0.0831\", \"-0.1120\", \"9.7579\", \"-0.0350\", \"0.0284\", \"0.0011\"], [\"0.0070\", \"-0.0823\", \"-0.1122\", \"9.7589\", \"-0.0349\", \"0.0285\", \"0.0013\"], [\"0.0080\", \"-0.0815\", \"-0.1125\", \"9.7599\", \"-0.0347\", \"0.0286\", \"0.0015\"], [\"0.0090\", \"-0.0807\", \"-0.1127\", \"9.7608\", \"-0.0346\", \"0.0287\", \"0.0017\"], [\"0.0100\", \"-0.0798\", \"-0.1129\", \"9.7618\", \"-0.0344\", \"0.0288\", \"0.0019\"], [\"0.0110\", \"-0.0790\", \"-0.1132\", \"9.7628\", \"-0.0343\", \"0.0289\", \"0.0021\"], [\"0.0120\", \"-0.0782\", \"-0.1134\", \"9.7639\", \"-0.0341\", \"0.0290\", \"0.0023\"], [\"0.0130\", \"-0.0773\", \"-0.1136\", \"9.7649\", \"-0.0339\", \"0.0292\", \"0.0025\"], [\"0.0140\", \"-0.0765\", \"-0.1138\", \"9.7659\", \"-0.0338\", \"0.0293\", \"0.0026\"], [\"0.0150\", \"-0.0756\", \"-0.1140\", \"9.7670\", \"-0.0336\", \"0.0294\", \"0.0028\"], [\"0.0160\", \"-0.0747\", \"-0.1142\", \"9.7681\", \"-0.0334\", \"0.0295\", \"0.0030\"], [\"0.0170\", \"-0.0739\", \"-0.1144\", \"9.7691\", \"-0.0333\", \"0.0296\", \"0.0032\"], [\"0.0180\", \"-0.0730\", \"-0.1146\", \"9.7702\", \"-0.0331\", \"0.0297\", \"0.0034\"], [\"0.0190\", \"-0.0721\", \"-0.1148\", \"9.7713\", \"-0.0330\", \"0.0298\", \"0.0036\"], [\"0.0200\", \"-0.0713\", \"-0.1150\", \"9.7724\", \"-0.0328\", \"0.0299\", \"0.0038\"], [\"0.0210\", \"-0.0704\", \"-0.1152\", \"9.7735\", \"-0.0326\", \"0.0300\", \"0.0040\"], [\"0.0220\", \"-0.0695\", \"-0.1154\", \"9.7747\", \"-0.0325\", \"0.0301\", \"0.0041\"], [\"0.0230\", \"-0.0686\", \"-0.1156\", \"9.7758\", \"-0.0323\", \"0.0302\", \"0.0043\"], [\"0.0240\", \"-0.0677\", \"-0.1158\", \"9.7769\", \"-0.0321\", \"0.0303\", \"0.0045\"], [\"0.0250\", \"-0.0668\", \"-0.1160\", \"9.7781\", \"-0.0320\", \"0.0304\", \"0.0047\"], [\"0.0260\", \"-0.0659\", \"-0.1161\", \"9.7792\", \"-0.0318\", \"0.0305\", \"0.0049\"], [\"0.0270\", \"-0.0650\", \"-0.1163\", \"9.7804\", \"-0.0316\", \"0.0306\", \"0.0051\"], [\"0.0280\", \"-0.0641\", \"-0.1165\", \"9.7816\", \"-0.0314\", \"0.0307\", \"0.0053\"], [\"0.0290\", \"-0.0632\", \"-0.1166\", \"9.7827\", \"-0.0313\", \"0.0308\", \"0.0055\"], [\"0.0300\", \"-0.0623\", \"-0.1168\", \"9.7839\", \"-0.0311\", \"0.0308\", \"0.0057\"], [\"0.0310\", \"-0.0613\", \"-0.1169\", \"9.7851\", \"-0.0309\", \"0.0309\", \"0.0058\"], [\"0.0320\", \"-0.0604\", \"-0.1171\", \"9.7863\", \"-0.0308\", \"0.0310\", \"0.0060\"], [\"0.0330\", \"-0.0595\", \"-0.1172\", \"9.7875\", \"-0.0306\", \"0.0311\", \"0.0062\"], [\"0.0340\", \"-0.0586\", \"-0.1174\", \"9.7887\", \"-0.0304\", \"0.0312\", \"0.0064\"], [\"0.0350\", \"-0.0576\", \"-0.1175\", \"9.7899\", \"-0.0302\", \"0.0313\", \"0.0066\"], [\"0.0360\", \"-0.0567\", \"-0.1177\", \"9.7912\", \"-0.0301\", \"0.0314\", \"0.0068\"], [\"0.0370\", \"-0.0557\", \"-0.1178\", \"9.7924\", \"-0.0299\", \"0.0315\", \"0.0070\"], [\"0.0380\", \"-0.0548\", \"-0.1179\", \"9.7936\", \"-0.0297\", \"0.0316\", \"0.0072\"], [\"0.0390\", \"-0.0539\", \"-0.1180\", \"9.7948\", \"-0.0295\", \"0.0317\", \"0.0073\"], [\"0.0400\", \"-0.0529\", \"-0.1182\", \"9.7961\", \"-0.0293\", \"0.0318\", \"0.0075\"], [\"0.0410\", \"-0.0519\", \"-0.1183\", \"9.7973\", \"-0.0292\", \"0.0319\", \"0.0077\"], [\"0.0420\", \"-0.0510\", \"-0.1184\", \"9.7986\", \"-0.0290\", \"0.0320\", \"0.0079\"], [\"0.0430\", \"-0.0500\", \"-0.1185\", \"9.7998\", \"-0.0288\", \"0.0321\", \"0.0081\"], [\"0.0440\", \"-0.0491\", \"-0.1186\", \"9.8011\", \"-0.0286\", \"0.0321\", \"0.0083\"], [\"0.0450\", \"-0.0481\", \"-0.1187\", \"9.8023\", \"-0.0284\", \"0.0322\", \"0.0085\"], [\"0.0460\", \"-0.0471\", \"-0.1188\", \"9.8036\", \"-0.0283\", \"0.0323\", \"0.0087\"], [\"0.0470\", \"-0.0462\", \"-0.1189\", \"9.8048\", \"-0.0281\", \"0.0324\", \"0.0088\"], [\"0.0480\", \"-0.0452\", \"-0.1190\", \"9.8061\", \"-0.0279\", \"0.0325\", \"0.0090\"], [\"0.0490\", \"-0.0442\", \"-0.1191\", \"9.8073\", \"-0.0277\", \"0.0326\", \"0.0092\"]], \"total_rows\": 120, \"truncated\": true}','2026-12-16 00:41:24','2026-12-16 00:42:16'),
(5,3,'Navegação Exterior em Robô Agrícola com GPS e IMU','Recolha em vinha com declive entre 5% e 15%.','v1.1','publico','publicado',0.00,50.000,'Husky A200 + u-blox ZED-F9P','wireless','storage/datasets/3/5/agro_gps_imu.csv','{\"columns\": [\"timestamp\", \"ax\", \"ay\", \"az\", \"gx\", \"gy\", \"gz\"], \"rows\": [[\"0.0000\", \"0.1005\", \"-0.1152\", \"9.8530\", \"0.0268\", \"0.0337\", \"0.0000\"], [\"0.0200\", \"0.1184\", \"-0.1107\", \"9.8717\", \"0.0304\", \"0.0320\", \"0.0038\"], [\"0.0400\", \"0.1337\", \"-0.1048\", \"9.8844\", \"0.0338\", \"0.0301\", \"0.0075\"], [\"0.0600\", \"0.1460\", \"-0.0975\", \"9.8898\", \"0.0369\", \"0.0281\", \"0.0113\"], [\"0.0800\", \"0.1551\", \"-0.0890\", \"9.8875\", \"0.0397\", \"0.0258\", \"0.0150\"], [\"0.1000\", \"0.1606\", \"-0.0793\", \"9.8775\", \"0.0423\", \"0.0235\", \"0.0187\"], [\"0.1200\", \"0.1626\", \"-0.0686\", \"9.8609\", \"0.0444\", \"0.0210\", \"0.0224\"], [\"0.1400\", \"0.1609\", \"-0.0571\", \"9.8394\", \"0.0463\", \"0.0183\", \"0.0261\"], [\"0.1600\", \"0.1557\", \"-0.0448\", \"9.8149\", \"0.0478\", \"0.0156\", \"0.0297\"], [\"0.1800\", \"0.1469\", \"-0.0320\", \"9.7900\", \"0.0489\", \"0.0128\", \"0.0333\"], [\"0.2000\", \"0.1347\", \"-0.0187\", \"9.7670\", \"0.0496\", \"0.0099\", \"0.0368\"], [\"0.2200\", \"0.1196\", \"-0.0052\", \"9.7483\", \"0.0500\", \"0.0069\", \"0.0403\"], [\"0.2400\", \"0.1017\", \"0.0084\", \"9.7356\", \"0.0499\", \"0.0040\", \"0.0437\"], [\"0.2600\", \"0.0815\", \"0.0218\", \"9.7302\", \"0.0495\", \"0.0010\", \"0.0471\"], [\"0.2800\", \"0.0595\", \"0.0350\", \"9.7325\", \"0.0487\", \"-0.0021\", \"0.0504\"], [\"0.3000\", \"0.0361\", \"0.0477\", \"9.7425\", \"0.0475\", \"-0.0051\", \"0.0536\"], [\"0.3200\", \"0.0118\", \"0.0599\", \"9.7591\", \"0.0460\", \"-0.0080\", \"0.0567\"], [\"0.3400\", \"-0.0128\", \"0.0712\", \"9.7806\", \"0.0441\", \"-0.0110\", \"0.0598\"], [\"0.3600\", \"-0.0371\", \"0.0817\", \"9.8051\", \"0.0418\", \"-0.0138\", \"0.0628\"], [\"0.3800\", \"-0.0607\", \"0.0911\", \"9.8300\", \"0.0393\", \"-0.0166\", \"0.0657\"], [\"0.4000\", \"-0.0829\", \"0.0993\", \"9.8530\", \"0.0364\", \"-0.0193\", \"0.0685\"], [\"0.4200\", \"-0.1033\", \"0.1063\", \"9.8717\", \"0.0333\", \"-0.0219\", \"0.0712\"], [\"0.4400\", \"-0.1214\", \"0.1119\", \"9.8844\", \"0.0298\", \"-0.0244\", \"0.0738\"], [\"0.4600\", \"-0.1368\", \"0.1161\", \"9.8898\", \"0.0262\", \"-0.0267\", \"0.0762\"], [\"0.4800\", \"-0.1492\", \"0.1188\", \"9.8875\", \"0.0224\", \"-0.0288\", \"0.0786\"], [\"0.5000\", \"-0.1583\", \"0.1199\", \"9.8775\", \"0.0183\", \"-0.0309\", \"0.0809\"], [\"0.5200\", \"-0.1638\", \"0.1196\", \"9.8609\", \"0.0142\", \"-0.0327\", \"0.0831\"], [\"0.5400\", \"-0.1656\", \"0.1177\", \"9.8394\", \"0.0099\", \"-0.0343\", \"0.0851\"], [\"0.5600\", \"-0.1638\", \"0.1143\", \"9.8149\", \"0.0056\", \"-0.0358\", \"0.0870\"], [\"0.5800\", \"-0.1583\", \"0.1095\", \"9.7900\", \"0.0012\", \"-0.0370\", \"0.0888\"], [\"0.6000\", \"-0.1492\", \"0.1032\", \"9.7670\", \"-0.0032\", \"-0.0381\", \"0.0905\"], [\"0.6200\", \"-0.1368\", \"0.0957\", \"9.7483\", \"-0.0076\", \"-0.0389\", \"0.0920\"], [\"0.6400\", \"-0.1213\", \"0.0869\", \"9.7356\", \"-0.0119\", \"-0.0395\", \"0.0934\"], [\"0.6600\", \"-0.1030\", \"0.0770\", \"9.7302\", \"-0.0161\", \"-0.0398\", \"0.0947\"], [\"0.6800\", \"-0.0824\", \"0.0661\", \"9.7325\", \"-0.0202\", \"-0.0400\", \"0.0959\"], [\"0.7000\", \"-0.0600\", \"0.0544\", \"9.7425\", \"-0.0241\", \"-0.0399\", \"0.0969\"], [\"0.7200\", \"-0.0361\", \"0.0420\", \"9.7591\", \"-0.0279\", \"-0.0396\", \"0.0977\"], [\"0.7400\", \"-0.0115\", \"0.0290\", \"9.7806\", \"-0.0314\", \"-0.0391\", \"0.0985\"], [\"0.7600\", \"0.0135\", \"0.0157\", \"9.8051\", \"-0.0347\", \"-0.0383\", \"0.0990\"], [\"0.7800\", \"0.0382\", \"0.0022\", \"9.8300\", \"-0.0378\", \"-0.0374\", \"0.0995\"], [\"0.8000\", \"0.0621\", \"-0.0114\", \"9.8530\", \"-0.0405\", \"-0.0362\", \"0.0998\"], [\"0.8200\", \"0.0846\", \"-0.0248\", \"9.8717\", \"-0.0429\", \"-0.0348\", \"0.1000\"], [\"0.8400\", \"0.1052\", \"-0.0379\", \"9.8844\", \"-0.0450\", \"-0.0332\", \"0.1000\"], [\"0.8600\", \"0.1235\", \"-0.0505\", \"9.8898\", \"-0.0467\", \"-0.0314\", \"0.0999\"], [\"0.8800\", \"0.1391\", \"-0.0624\", \"9.8875\", \"-0.0481\", \"-0.0295\", \"0.0996\"], [\"0.9000\", \"0.1515\", \"-0.0736\", \"9.8775\", \"-0.0491\", \"-0.0273\", \"0.0992\"], [\"0.9200\", \"0.1606\", \"-0.0838\", \"9.8609\", \"-0.0498\", \"-0.0251\", \"0.0987\"], [\"0.9400\", \"0.1661\", \"-0.0930\", \"9.8394\", \"-0.0500\", \"-0.0226\", \"0.0980\"], [\"0.9600\", \"0.1679\", \"-0.1010\", \"9.8149\", \"-0.0499\", \"-0.0201\", \"0.0972\"], [\"0.9800\", \"0.1660\", \"-0.1076\", \"9.7900\", \"-0.0493\", \"-0.0174\", \"0.0962\"]], \"total_rows\": 120, \"truncated\": true}','2026-12-16 00:41:24','2026-12-16 00:42:16'),
(6,6,'Voo Estacionário de Drone sob Rajadas de Vento','Telemetria de quadrotor sujeito a perturbações laterais em túnel de vento.','v1.0','publico','publicado',0.00,250.000,'PX4 Holybro S500','wireless','storage/datasets/6/6/drone_vento.csv','{\"columns\": [\"timestamp\", \"ax\", \"ay\", \"az\", \"gx\", \"gy\", \"gz\"], \"rows\": [[\"0.0000\", \"0.1601\", \"-0.0680\", \"9.8847\", \"0.0467\", \"-0.0143\", \"0.0000\"], [\"0.0040\", \"0.1584\", \"-0.0657\", \"9.8828\", \"0.0464\", \"-0.0149\", \"0.0008\"], [\"0.0080\", \"0.1565\", \"-0.0635\", \"9.8805\", \"0.0460\", \"-0.0154\", \"0.0015\"], [\"0.0120\", \"0.1546\", \"-0.0611\", \"9.8780\", \"0.0457\", \"-0.0160\", \"0.0023\"], [\"0.0160\", \"0.1525\", \"-0.0588\", \"9.8752\", \"0.0453\", \"-0.0165\", \"0.0030\"], [\"0.0200\", \"0.1502\", \"-0.0564\", \"9.8722\", \"0.0449\", \"-0.0171\", \"0.0038\"], [\"0.0240\", \"0.1478\", \"-0.0540\", \"9.8689\", \"0.0445\", \"-0.0176\", \"0.0045\"], [\"0.0280\", \"0.1453\", \"-0.0516\", \"9.8654\", \"0.0441\", \"-0.0182\", \"0.0053\"], [\"0.0320\", \"0.1427\", \"-0.0491\", \"9.8617\", \"0.0437\", \"-0.0187\", \"0.0060\"], [\"0.0360\", \"0.1399\", \"-0.0466\", \"9.8577\", \"0.0433\", \"-0.0192\", \"0.0068\"], [\"0.0400\", \"0.1370\", \"-0.0441\", \"9.8536\", \"0.0428\", \"-0.0198\", \"0.0075\"], [\"0.0440\", \"0.1340\", \"-0.0416\", \"9.8493\", \"0.0424\", \"-0.0203\", \"0.0083\"], [\"0.0480\", \"0.1309\", \"-0.0390\", \"9.8449\", \"0.0419\", \"-0.0208\", \"0.0090\"], [\"0.0520\", \"0.1276\", \"-0.0364\", \"9.8403\", \"0.0414\", \"-0.0213\", \"0.0098\"], [\"0.0560\", \"0.1242\", \"-0.0338\", \"9.8356\", \"0.0409\", \"-0.0218\", \"0.0105\"], [\"0.0600\", \"0.1208\", \"-0.0312\", \"9.8307\", \"0.0404\", \"-0.0223\", \"0.0113\"], [\"0.0640\", \"0.1172\", \"-0.0286\", \"9.8259\", \"0.0399\", \"-0.0228\", \"0.0120\"], [\"0.0680\", \"0.1135\", \"-0.0259\", \"9.8209\", \"0.0393\", \"-0.0233\", \"0.0128\"], [\"0.0720\", \"0.1097\", \"-0.0233\", \"9.8159\", \"0.0388\", \"-0.0238\", \"0.0135\"], [\"0.0760\", \"0.1058\", \"-0.0206\", \"9.8109\", \"0.0382\", \"-0.0243\", \"0.0143\"], [\"0.0800\", \"0.1018\", \"-0.0179\", \"9.8059\", \"0.0377\", \"-0.0248\", \"0.0150\"], [\"0.0840\", \"0.0978\", \"-0.0152\", \"9.8008\", \"0.0371\", \"-0.0252\", \"0.0158\"], [\"0.0880\", \"0.0936\", \"-0.0125\", \"9.7959\", \"0.0365\", \"-0.0257\", \"0.0165\"], [\"0.0920\", \"0.0894\", \"-0.0098\", \"9.7910\", \"0.0359\", \"-0.0262\", \"0.0173\"], [\"0.0960\", \"0.0850\", \"-0.0071\", \"9.7861\", \"0.0353\", \"-0.0266\", \"0.0180\"], [\"0.1000\", \"0.0806\", \"-0.0044\", \"9.7814\", \"0.0346\", \"-0.0271\", \"0.0187\"], [\"0.1040\", \"0.0762\", \"-0.0017\", \"9.7767\", \"0.0340\", \"-0.0275\", \"0.0195\"], [\"0.1080\", \"0.0716\", \"0.0010\", \"9.7722\", \"0.0333\", \"-0.0279\", \"0.0202\"], [\"0.1120\", \"0.0670\", \"0.0037\", \"9.7679\", \"0.0327\", \"-0.0284\", \"0.0210\"], [\"0.1160\", \"0.0624\", \"0.0064\", \"9.7637\", \"0.0320\", \"-0.0288\", \"0.0217\"], [\"0.1200\", \"0.0577\", \"0.0091\", \"9.7597\", \"0.0313\", \"-0.0292\", \"0.0224\"], [\"0.1240\", \"0.0529\", \"0.0118\", \"9.7559\", \"0.0306\", \"-0.0296\", \"0.0232\"], [\"0.1280\", \"0.0481\", \"0.0145\", \"9.7523\", \"0.0299\", \"-0.0300\", \"0.0239\"], [\"0.1320\", \"0.0433\", \"0.0172\", \"9.7489\", \"0.0292\", \"-0.0304\", \"0.0246\"], [\"0.1360\", \"0.0384\", \"0.0199\", \"9.7458\", \"0.0285\", \"-0.0308\", \"0.0254\"], [\"0.1400\", \"0.0334\", \"0.0226\", \"9.7429\", \"0.0278\", \"-0.0312\", \"0.0261\"], [\"0.1440\", \"0.0285\", \"0.0252\", \"9.7403\", \"0.0270\", \"-0.0316\", \"0.0268\"], [\"0.1480\", \"0.0235\", \"0.0279\", \"9.7380\", \"0.0263\", \"-0.0319\", \"0.0275\"], [\"0.1520\", \"0.0185\", \"0.0305\", \"9.7359\", \"0.0255\", \"-0.0323\", \"0.0283\"], [\"0.1560\", \"0.0135\", \"0.0331\", \"9.7342\", \"0.0248\", \"-0.0326\", \"0.0290\"], [\"0.1600\", \"0.0085\", \"0.0357\", \"9.7327\", \"0.0240\", \"-0.0330\", \"0.0297\"], [\"0.1640\", \"0.0034\", \"0.0383\", \"9.7316\", \"0.0232\", \"-0.0333\", \"0.0304\"], [\"0.1680\", \"-0.0016\", \"0.0409\", \"9.7307\", \"0.0225\", \"-0.0336\", \"0.0311\"], [\"0.1720\", \"-0.0066\", \"0.0434\", \"9.7302\", \"0.0217\", \"-0.0340\", \"0.0319\"], [\"0.1760\", \"-0.0116\", \"0.0459\", \"9.7300\", \"0.0209\", \"-0.0343\", \"0.0326\"], [\"0.1800\", \"-0.0167\", \"0.0484\", \"9.7301\", \"0.0201\", \"-0.0346\", \"0.0333\"], [\"0.1840\", \"-0.0216\", \"0.0509\", \"9.7305\", \"0.0193\", \"-0.0349\", \"0.0340\"], [\"0.1880\", \"-0.0266\", \"0.0534\", \"9.7313\", \"0.0184\", \"-0.0352\", \"0.0347\"], [\"0.1920\", \"-0.0316\", \"0.0558\", \"9.7323\", \"0.0176\", \"-0.0355\", \"0.0354\"], [\"0.1960\", \"-0.0365\", \"0.0582\", \"9.7336\", \"0.0168\", \"-0.0357\", \"0.0361\"]], \"total_rows\": 120, \"truncated\": true}','2026-12-16 00:41:24','2026-12-16 00:42:16'),
(7,3,'Trajetórias de Calibração Sensor-to-Sensor','Movimentos em 8 para calibração extrínseca IMU-Odometria.','v1.0','publico','publicado',0.00,200.000,'Clearpath Jackal','wired','storage/datasets/3/7/calibracao_sensor_to_sensor.csv','{\"columns\": [\"timestamp\", \"ax\", \"ay\", \"az\", \"gx\", \"gy\", \"gz\"], \"rows\": [[\"0.0000\", \"-0.0047\", \"0.0099\", \"9.7968\", \"-0.0082\", \"-0.0395\", \"0.0000\"], [\"0.0050\", \"-0.0102\", \"0.0133\", \"9.7907\", \"-0.0093\", \"-0.0393\", \"0.0009\"], [\"0.0100\", \"-0.0158\", \"0.0166\", \"9.7847\", \"-0.0104\", \"-0.0392\", \"0.0019\"], [\"0.0150\", \"-0.0213\", \"0.0200\", \"9.7788\", \"-0.0115\", \"-0.0390\", \"0.0028\"], [\"0.0200\", \"-0.0268\", \"0.0233\", \"9.7731\", \"-0.0125\", \"-0.0388\", \"0.0038\"], [\"0.0250\", \"-0.0323\", \"0.0267\", \"9.7676\", \"-0.0136\", \"-0.0387\", \"0.0047\"], [\"0.0300\", \"-0.0377\", \"0.0300\", \"9.7625\", \"-0.0146\", \"-0.0385\", \"0.0057\"], [\"0.0350\", \"-0.0430\", \"0.0332\", \"9.7576\", \"-0.0157\", \"-0.0382\", \"0.0066\"], [\"0.0400\", \"-0.0483\", \"0.0365\", \"9.7530\", \"-0.0167\", \"-0.0380\", \"0.0075\"], [\"0.0450\", \"-0.0535\", \"0.0397\", \"9.7487\", \"-0.0178\", \"-0.0378\", \"0.0085\"], [\"0.0500\", \"-0.0586\", \"0.0429\", \"9.7449\", \"-0.0188\", \"-0.0375\", \"0.0094\"], [\"0.0550\", \"-0.0637\", \"0.0460\", \"9.7415\", \"-0.0198\", \"-0.0373\", \"0.0103\"], [\"0.0600\", \"-0.0686\", \"0.0491\", \"9.7384\", \"-0.0208\", \"-0.0370\", \"0.0113\"], [\"0.0650\", \"-0.0734\", \"0.0522\", \"9.7358\", \"-0.0218\", \"-0.0367\", \"0.0122\"], [\"0.0700\", \"-0.0782\", \"0.0552\", \"9.7337\", \"-0.0228\", \"-0.0364\", \"0.0132\"], [\"0.0750\", \"-0.0828\", \"0.0582\", \"9.7321\", \"-0.0238\", \"-0.0361\", \"0.0141\"], [\"0.0800\", \"-0.0873\", \"0.0612\", \"9.7309\", \"-0.0247\", \"-0.0357\", \"0.0150\"], [\"0.0850\", \"-0.0917\", \"0.0641\", \"9.7302\", \"-0.0257\", \"-0.0354\", \"0.0160\"], [\"0.0900\", \"-0.0959\", \"0.0669\", \"9.7300\", \"-0.0266\", \"-0.0350\", \"0.0169\"], [\"0.0950\", \"-0.1000\", \"0.0697\", \"9.7303\", \"-0.0275\", \"-0.0346\", \"0.0178\"], [\"0.1000\", \"-0.1040\", \"0.0724\", \"9.7311\", \"-0.0284\", \"-0.0343\", \"0.0187\"], [\"0.1050\", \"-0.1078\", \"0.0751\", \"9.7324\", \"-0.0293\", \"-0.0339\", \"0.0197\"], [\"0.1100\", \"-0.1114\", \"0.0777\", \"9.7341\", \"-0.0302\", \"-0.0335\", \"0.0206\"], [\"0.1150\", \"-0.1149\", \"0.0803\", \"9.7363\", \"-0.0311\", \"-0.0330\", \"0.0215\"], [\"0.1200\", \"-0.1182\", \"0.0828\", \"9.7390\", \"-0.0319\", \"-0.0326\", \"0.0224\"], [\"0.1250\", \"-0.1214\", \"0.0852\", \"9.7421\", \"-0.0328\", \"-0.0322\", \"0.0233\"], [\"0.1300\", \"-0.1244\", \"0.0876\", \"9.7457\", \"-0.0336\", \"-0.0317\", \"0.0243\"], [\"0.1350\", \"-0.1272\", \"0.0898\", \"9.7496\", \"-0.0344\", \"-0.0312\", \"0.0252\"], [\"0.1400\", \"-0.1298\", \"0.0921\", \"9.7539\", \"-0.0352\", \"-0.0308\", \"0.0261\"], [\"0.1450\", \"-0.1322\", \"0.0942\", \"9.7585\", \"-0.0360\", \"-0.0303\", \"0.0270\"], [\"0.1500\", \"-0.1344\", \"0.0963\", \"9.7635\", \"-0.0367\", \"-0.0298\", \"0.0279\"], [\"0.1550\", \"-0.1365\", \"0.0982\", \"9.7688\", \"-0.0375\", \"-0.0293\", \"0.0288\"], [\"0.1600\", \"-0.1383\", \"0.1002\", \"9.7743\", \"-0.0382\", \"-0.0288\", \"0.0297\"], [\"0.1650\", \"-0.1400\", \"0.1020\", \"9.7800\", \"-0.0389\", \"-0.0282\", \"0.0306\"], [\"0.1700\", \"-0.1414\", \"0.1037\", \"9.7859\", \"-0.0396\", \"-0.0277\", \"0.0315\"], [\"0.1750\", \"-0.1427\", \"0.1054\", \"9.7920\", \"-0.0402\", \"-0.0271\", \"0.0324\"], [\"0.1800\", \"-0.1437\", \"0.1070\", \"9.7981\", \"-0.0409\", \"-0.0266\", \"0.0333\"], [\"0.1850\", \"-0.1445\", \"0.1085\", \"9.8044\", \"-0.0415\", \"-0.0260\", \"0.0342\"], [\"0.1900\", \"-0.1452\", \"0.1099\", \"9.8107\", \"-0.0421\", \"-0.0254\", \"0.0351\"], [\"0.1950\", \"-0.1456\", \"0.1112\", \"9.8169\", \"-0.0427\", \"-0.0249\", \"0.0359\"], [\"0.2000\", \"-0.1458\", \"0.1124\", \"9.8232\", \"-0.0432\", \"-0.0243\", \"0.0368\"], [\"0.2050\", \"-0.1458\", \"0.1136\", \"9.8293\", \"-0.0438\", \"-0.0237\", \"0.0377\"], [\"0.2100\", \"-0.1456\", \"0.1146\", \"9.8353\", \"-0.0443\", \"-0.0230\", \"0.0386\"], [\"0.2150\", \"-0.1452\", \"0.1156\", \"9.8412\", \"-0.0448\", \"-0.0224\", \"0.0394\"], [\"0.2200\", \"-0.1446\", \"0.1164\", \"9.8469\", \"-0.0453\", \"-0.0218\", \"0.0403\"], [\"0.2250\", \"-0.1438\", \"0.1172\", \"9.8524\", \"-0.0457\", \"-0.0212\", \"0.0412\"], [\"0.2300\", \"-0.1428\", \"0.1179\", \"9.8575\", \"-0.0462\", \"-0.0205\", \"0.0420\"], [\"0.2350\", \"-0.1415\", \"0.1185\", \"9.8624\", \"-0.0466\", \"-0.0199\", \"0.0429\"], [\"0.2400\", \"-0.1401\", \"0.1190\", \"9.8670\", \"-0.0470\", \"-0.0192\", \"0.0437\"], [\"0.2450\", \"-0.1385\", \"0.1194\", \"9.8713\", \"-0.0473\", \"-0.0185\", \"0.0446\"]], \"total_rows\": 120, \"truncated\": true}','2026-12-16 00:41:24','2026-12-16 00:42:16'),
(8,6,'Locomoção em Relva Alta e Lama (Quadrúpede)','Marcha trote e crawl em terreno deformável exterior.','v1.0','privado','publicado',20.00,300.000,'Unitree Go1 Edu','wireless','storage/datasets/6/8/relva_lama_go1.csv','{\"columns\": [\"timestamp\", \"ax\", \"ay\", \"az\", \"gx\", \"gy\", \"gz\"], \"rows\": [[\"0.0000\", \"-0.1299\", \"0.0833\", \"9.7301\", \"-0.0500\", \"-0.0014\", \"0.0000\"], [\"0.0033\", \"-0.1300\", \"0.0849\", \"9.7300\", \"-0.0500\", \"-0.0009\", \"0.0006\"], [\"0.0067\", \"-0.1300\", \"0.0865\", \"9.7302\", \"-0.0500\", \"-0.0004\", \"0.0013\"], [\"0.0100\", \"-0.1299\", \"0.0881\", \"9.7306\", \"-0.0500\", \"0.0001\", \"0.0019\"], [\"0.0133\", \"-0.1298\", \"0.0896\", \"9.7312\", \"-0.0500\", \"0.0006\", \"0.0025\"], [\"0.0167\", \"-0.1295\", \"0.0911\", \"9.7320\", \"-0.0500\", \"0.0011\", \"0.0031\"], [\"0.0200\", \"-0.1292\", \"0.0925\", \"9.7331\", \"-0.0499\", \"0.0016\", \"0.0038\"], [\"0.0233\", \"-0.1288\", \"0.0940\", \"9.7343\", \"-0.0499\", \"0.0021\", \"0.0044\"], [\"0.0267\", \"-0.1283\", \"0.0954\", \"9.7358\", \"-0.0498\", \"0.0026\", \"0.0050\"], [\"0.0300\", \"-0.1277\", \"0.0967\", \"9.7375\", \"-0.0498\", \"0.0031\", \"0.0057\"], [\"0.0333\", \"-0.1271\", \"0.0980\", \"9.7393\", \"-0.0497\", \"0.0036\", \"0.0063\"], [\"0.0367\", \"-0.1263\", \"0.0993\", \"9.7414\", \"-0.0496\", \"0.0041\", \"0.0069\"], [\"0.0400\", \"-0.1255\", \"0.1006\", \"9.7436\", \"-0.0495\", \"0.0046\", \"0.0075\"], [\"0.0433\", \"-0.1246\", \"0.1018\", \"9.7461\", \"-0.0494\", \"0.0051\", \"0.0082\"], [\"0.0467\", \"-0.1236\", \"0.1030\", \"9.7487\", \"-0.0493\", \"0.0056\", \"0.0088\"], [\"0.0500\", \"-0.1226\", \"0.1041\", \"9.7515\", \"-0.0492\", \"0.0061\", \"0.0094\"], [\"0.0533\", \"-0.1214\", \"0.1052\", \"9.7544\", \"-0.0490\", \"0.0066\", \"0.0100\"], [\"0.0567\", \"-0.1202\", \"0.1063\", \"9.7575\", \"-0.0489\", \"0.0071\", \"0.0107\"], [\"0.0600\", \"-0.1189\", \"0.1073\", \"9.7607\", \"-0.0487\", \"0.0076\", \"0.0113\"], [\"0.0633\", \"-0.1175\", \"0.1083\", \"9.7641\", \"-0.0485\", \"0.0081\", \"0.0119\"], [\"0.0667\", \"-0.1161\", \"0.1093\", \"9.7676\", \"-0.0483\", \"0.0086\", \"0.0125\"], [\"0.0700\", \"-0.1145\", \"0.1102\", \"9.7712\", \"-0.0482\", \"0.0091\", \"0.0132\"], [\"0.0733\", \"-0.1129\", \"0.1111\", \"9.7749\", \"-0.0480\", \"0.0095\", \"0.0138\"], [\"0.0767\", \"-0.1113\", \"0.1119\", \"9.7787\", \"-0.0477\", \"0.0100\", \"0.0144\"], [\"0.0800\", \"-0.1095\", \"0.1127\", \"9.7826\", \"-0.0475\", \"0.0105\", \"0.0150\"], [\"0.0833\", \"-0.1077\", \"0.1134\", \"9.7866\", \"-0.0473\", \"0.0110\", \"0.0156\"], [\"0.0867\", \"-0.1058\", \"0.1142\", \"9.7906\", \"-0.0470\", \"0.0115\", \"0.0163\"], [\"0.0900\", \"-0.1039\", \"0.1148\", \"9.7947\", \"-0.0468\", \"0.0120\", \"0.0169\"], [\"0.0933\", \"-0.1019\", \"0.1155\", \"9.7988\", \"-0.0465\", \"0.0124\", \"0.0175\"], [\"0.0967\", \"-0.0998\", \"0.1161\", \"9.8030\", \"-0.0463\", \"0.0129\", \"0.0181\"], [\"0.1000\", \"-0.0976\", \"0.1166\", \"9.8072\", \"-0.0460\", \"0.0134\", \"0.0187\"], [\"0.1033\", \"-0.0954\", \"0.1171\", \"9.8113\", \"-0.0457\", \"0.0139\", \"0.0194\"], [\"0.1067\", \"-0.0931\", \"0.1176\", \"9.8155\", \"-0.0454\", \"0.0143\", \"0.0200\"], [\"0.1100\", \"-0.0908\", \"0.1180\", \"9.8197\", \"-0.0451\", \"0.0148\", \"0.0206\"], [\"0.1133\", \"-0.0884\", \"0.1184\", \"9.8238\", \"-0.0447\", \"0.0153\", \"0.0212\"], [\"0.1167\", \"-0.0860\", \"0.1188\", \"9.8279\", \"-0.0444\", \"0.0157\", \"0.0218\"], [\"0.1200\", \"-0.0835\", \"0.1191\", \"9.8320\", \"-0.0441\", \"0.0162\", \"0.0224\"], [\"0.1233\", \"-0.0809\", \"0.1193\", \"9.8360\", \"-0.0437\", \"0.0167\", \"0.0230\"], [\"0.1267\", \"-0.0783\", \"0.1195\", \"9.8399\", \"-0.0434\", \"0.0171\", \"0.0236\"], [\"0.1300\", \"-0.0756\", \"0.1197\", \"9.8438\", \"-0.0430\", \"0.0176\", \"0.0243\"], [\"0.1333\", \"-0.0729\", \"0.1199\", \"9.8475\", \"-0.0426\", \"0.0180\", \"0.0249\"], [\"0.1367\", \"-0.0702\", \"0.1199\", \"9.8512\", \"-0.0422\", \"0.0185\", \"0.0255\"], [\"0.1400\", \"-0.0674\", \"0.1200\", \"9.8547\", \"-0.0418\", \"0.0189\", \"0.0261\"], [\"0.1433\", \"-0.0645\", \"0.1200\", \"9.8581\", \"-0.0414\", \"0.0193\", \"0.0267\"], [\"0.1467\", \"-0.0616\", \"0.1200\", \"9.8614\", \"-0.0410\", \"0.0198\", \"0.0273\"], [\"0.1500\", \"-0.0587\", \"0.1199\", \"9.8645\", \"-0.0406\", \"0.0202\", \"0.0279\"], [\"0.1533\", \"-0.0557\", \"0.1198\", \"9.8675\", \"-0.0401\", \"0.0207\", \"0.0285\"], [\"0.1567\", \"-0.0527\", \"0.1196\", \"9.8703\", \"-0.0397\", \"0.0211\", \"0.0291\"], [\"0.1600\", \"-0.0497\", \"0.1194\", \"9.8730\", \"-0.0392\", \"0.0215\", \"0.0297\"], [\"0.1633\", \"-0.0466\", \"0.1191\", \"9.8755\", \"-0.0388\", \"0.0219\", \"0.0303\"]], \"total_rows\": 120, \"truncated\": true}','2026-12-16 00:41:24','2026-12-16 00:42:16'),
(9,3,'Impacto e Choque em Manipulação Robótica','Picos de força e torque durante contacto rígido de garra paralela.','v1.0','publico','publicado',0.00,500.000,'Franka Emika Panda','wired','storage/datasets/3/9/impacto_manipulador.csv','{\"columns\": [\"timestamp\", \"ax\", \"ay\", \"az\", \"gx\", \"gy\", \"gz\"], \"rows\": [[\"0.0000\", \"-0.0151\", \"0.1192\", \"9.7913\", \"-0.0117\", \"0.0389\", \"0.0000\"], [\"0.0020\", \"-0.0129\", \"0.1193\", \"9.7937\", \"-0.0113\", \"0.0390\", \"0.0004\"], [\"0.0040\", \"-0.0107\", \"0.1195\", \"9.7962\", \"-0.0109\", \"0.0390\", \"0.0008\"], [\"0.0060\", \"-0.0085\", \"0.1196\", \"9.7987\", \"-0.0104\", \"0.0391\", \"0.0011\"], [\"0.0080\", \"-0.0063\", \"0.1197\", \"9.8012\", \"-0.0100\", \"0.0392\", \"0.0015\"], [\"0.0100\", \"-0.0041\", \"0.1198\", \"9.8037\", \"-0.0096\", \"0.0392\", \"0.0019\"], [\"0.0120\", \"-0.0019\", \"0.1198\", \"9.8062\", \"-0.0091\", \"0.0393\", \"0.0023\"], [\"0.0140\", \"0.0003\", \"0.1199\", \"9.8087\", \"-0.0087\", \"0.0393\", \"0.0026\"], [\"0.0160\", \"0.0026\", \"0.1200\", \"9.8112\", \"-0.0083\", \"0.0394\", \"0.0030\"], [\"0.0180\", \"0.0048\", \"0.1200\", \"9.8137\", \"-0.0078\", \"0.0394\", \"0.0034\"], [\"0.0200\", \"0.0070\", \"0.1200\", \"9.8162\", \"-0.0074\", \"0.0395\", \"0.0038\"], [\"0.0220\", \"0.0092\", \"0.1200\", \"9.8187\", \"-0.0070\", \"0.0395\", \"0.0041\"], [\"0.0240\", \"0.0114\", \"0.1200\", \"9.8212\", \"-0.0065\", \"0.0396\", \"0.0045\"], [\"0.0260\", \"0.0136\", \"0.1200\", \"9.8237\", \"-0.0061\", \"0.0396\", \"0.0049\"], [\"0.0280\", \"0.0158\", \"0.1199\", \"9.8262\", \"-0.0056\", \"0.0397\", \"0.0053\"], [\"0.0300\", \"0.0180\", \"0.1198\", \"9.8286\", \"-0.0052\", \"0.0397\", \"0.0057\"], [\"0.0320\", \"0.0202\", \"0.1198\", \"9.8311\", \"-0.0048\", \"0.0397\", \"0.0060\"], [\"0.0340\", \"0.0224\", \"0.1197\", \"9.8335\", \"-0.0043\", \"0.0398\", \"0.0064\"], [\"0.0360\", \"0.0246\", \"0.1196\", \"9.8359\", \"-0.0039\", \"0.0398\", \"0.0068\"], [\"0.0380\", \"0.0268\", \"0.1194\", \"9.8382\", \"-0.0035\", \"0.0398\", \"0.0072\"], [\"0.0400\", \"0.0290\", \"0.1193\", \"9.8406\", \"-0.0030\", \"0.0399\", \"0.0075\"], [\"0.0420\", \"0.0312\", \"0.1191\", \"9.8429\", \"-0.0026\", \"0.0399\", \"0.0079\"], [\"0.0440\", \"0.0333\", \"0.1190\", \"9.8451\", \"-0.0021\", \"0.0399\", \"0.0083\"], [\"0.0460\", \"0.0355\", \"0.1188\", \"9.8474\", \"-0.0017\", \"0.0399\", \"0.0087\"], [\"0.0480\", \"0.0377\", \"0.1186\", \"9.8496\", \"-0.0013\", \"0.0399\", \"0.0090\"], [\"0.0500\", \"0.0398\", \"0.1184\", \"9.8517\", \"-0.0008\", \"0.0400\", \"0.0094\"], [\"0.0520\", \"0.0420\", \"0.1181\", \"9.8539\", \"-0.0004\", \"0.0400\", \"0.0098\"], [\"0.0540\", \"0.0441\", \"0.1179\", \"9.8560\", \"0.0001\", \"0.0400\", \"0.0102\"], [\"0.0560\", \"0.0462\", \"0.1176\", \"9.8580\", \"0.0005\", \"0.0400\", \"0.0105\"], [\"0.0580\", \"0.0483\", \"0.1174\", \"9.8600\", \"0.0009\", \"0.0400\", \"0.0109\"], [\"0.0600\", \"0.0504\", \"0.1171\", \"9.8619\", \"0.0014\", \"0.0400\", \"0.0113\"], [\"0.0620\", \"0.0525\", \"0.1168\", \"9.8638\", \"0.0018\", \"0.0400\", \"0.0117\"], [\"0.0640\", \"0.0546\", \"0.1165\", \"9.8656\", \"0.0023\", \"0.0400\", \"0.0120\"], [\"0.0660\", \"0.0566\", \"0.1161\", \"9.8674\", \"0.0027\", \"0.0400\", \"0.0124\"], [\"0.0680\", \"0.0587\", \"0.1158\", \"9.8691\", \"0.0031\", \"0.0400\", \"0.0128\"], [\"0.0700\", \"0.0607\", \"0.1154\", \"9.8708\", \"0.0036\", \"0.0400\", \"0.0132\"], [\"0.0720\", \"0.0628\", \"0.1150\", \"9.8724\", \"0.0040\", \"0.0400\", \"0.0135\"], [\"0.0740\", \"0.0648\", \"0.1146\", \"9.8739\", \"0.0044\", \"0.0400\", \"0.0139\"], [\"0.0760\", \"0.0668\", \"0.1142\", \"9.8754\", \"0.0049\", \"0.0399\", \"0.0143\"], [\"0.0780\", \"0.0688\", \"0.1138\", \"9.8768\", \"0.0053\", \"0.0399\", \"0.0146\"], [\"0.0800\", \"0.0707\", \"0.1134\", \"9.8782\", \"0.0058\", \"0.0399\", \"0.0150\"], [\"0.0820\", \"0.0727\", \"0.1129\", \"9.8795\", \"0.0062\", \"0.0399\", \"0.0154\"], [\"0.0840\", \"0.0746\", \"0.1124\", \"9.8807\", \"0.0066\", \"0.0399\", \"0.0158\"], [\"0.0860\", \"0.0766\", \"0.1120\", \"9.8818\", \"0.0071\", \"0.0398\", \"0.0161\"], [\"0.0880\", \"0.0785\", \"0.1115\", \"9.8829\", \"0.0075\", \"0.0398\", \"0.0165\"], [\"0.0900\", \"0.0804\", \"0.1110\", \"9.8839\", \"0.0079\", \"0.0398\", \"0.0169\"], [\"0.0920\", \"0.0822\", \"0.1104\", \"9.8848\", \"0.0084\", \"0.0398\", \"0.0173\"], [\"0.0940\", \"0.0841\", \"0.1099\", \"9.8857\", \"0.0088\", \"0.0397\", \"0.0176\"], [\"0.0960\", \"0.0859\", \"0.1093\", \"9.8864\", \"0.0092\", \"0.0397\", \"0.0180\"], [\"0.0980\", \"0.0877\", \"0.1088\", \"9.8871\", \"0.0097\", \"0.0396\", \"0.0184\"]], \"total_rows\": 120, \"truncated\": true}','2026-12-16 00:41:24','2026-12-16 00:42:16'),
(10,6,'Navegação em Pomares Sem Cobertura GPS','Dead-reckoning puro por encoders e giroscópio sob copa densa.','v1.0','publico','publicado',0.00,100.000,'AgriBot Custom V2','wired','storage/datasets/6/10/pomar_dead_reckoning.csv','{\"columns\": [\"timestamp\", \"ax\", \"ay\", \"az\", \"gx\", \"gy\", \"gz\"], \"rows\": [[\"0.0000\", \"0.1559\", \"0.1012\", \"9.8825\", \"0.0453\", \"0.0169\", \"0.0000\"], [\"0.0100\", \"0.1602\", \"0.0974\", \"9.8869\", \"0.0462\", \"0.0156\", \"0.0019\"], [\"0.0200\", \"0.1637\", \"0.0933\", \"9.8894\", \"0.0470\", \"0.0142\", \"0.0038\"], [\"0.0300\", \"0.1662\", \"0.0889\", \"9.8900\", \"0.0477\", \"0.0127\", \"0.0057\"], [\"0.0400\", \"0.1678\", \"0.0842\", \"9.8885\", \"0.0483\", \"0.0113\", \"0.0075\"], [\"0.0500\", \"0.1685\", \"0.0792\", \"9.8852\", \"0.0488\", \"0.0098\", \"0.0094\"], [\"0.0600\", \"0.1682\", \"0.0740\", \"9.8800\", \"0.0493\", \"0.0084\", \"0.0113\"], [\"0.0700\", \"0.1670\", \"0.0686\", \"9.8731\", \"0.0496\", \"0.0069\", \"0.0132\"], [\"0.0800\", \"0.1649\", \"0.0629\", \"9.8646\", \"0.0498\", \"0.0054\", \"0.0150\"], [\"0.0900\", \"0.1618\", \"0.0570\", \"9.8548\", \"0.0500\", \"0.0039\", \"0.0169\"], [\"0.1000\", \"0.1578\", \"0.0509\", \"9.8439\", \"0.0500\", \"0.0024\", \"0.0187\"], [\"0.1100\", \"0.1530\", \"0.0447\", \"9.8321\", \"0.0499\", \"0.0009\", \"0.0206\"], [\"0.1200\", \"0.1472\", \"0.0384\", \"9.8198\", \"0.0498\", \"-0.0006\", \"0.0224\"], [\"0.1300\", \"0.1407\", \"0.0319\", \"9.8073\", \"0.0495\", \"-0.0021\", \"0.0243\"], [\"0.1400\", \"0.1334\", \"0.0253\", \"9.7948\", \"0.0492\", \"-0.0036\", \"0.0261\"], [\"0.1500\", \"0.1253\", \"0.0186\", \"9.7827\", \"0.0488\", \"-0.0051\", \"0.0279\"], [\"0.1600\", \"0.1165\", \"0.0119\", \"9.7713\", \"0.0482\", \"-0.0066\", \"0.0297\"], [\"0.1700\", \"0.1070\", \"0.0051\", \"9.7608\", \"0.0476\", \"-0.0081\", \"0.0315\"], [\"0.1800\", \"0.0970\", \"-0.0017\", \"9.7515\", \"0.0469\", \"-0.0096\", \"0.0333\"], [\"0.1900\", \"0.0864\", \"-0.0084\", \"9.7437\", \"0.0461\", \"-0.0110\", \"0.0351\"], [\"0.2000\", \"0.0753\", \"-0.0152\", \"9.7375\", \"0.0452\", \"-0.0125\", \"0.0368\"], [\"0.2100\", \"0.0638\", \"-0.0219\", \"9.7331\", \"0.0442\", \"-0.0139\", \"0.0386\"], [\"0.2200\", \"0.0519\", \"-0.0285\", \"9.7306\", \"0.0431\", \"-0.0153\", \"0.0403\"], [\"0.2300\", \"0.0398\", \"-0.0351\", \"9.7300\", \"0.0420\", \"-0.0167\", \"0.0420\"], [\"0.2400\", \"0.0274\", \"-0.0415\", \"9.7315\", \"0.0407\", \"-0.0180\", \"0.0437\"], [\"0.2500\", \"0.0148\", \"-0.0478\", \"9.7348\", \"0.0394\", \"-0.0194\", \"0.0454\"], [\"0.2600\", \"0.0022\", \"-0.0539\", \"9.7400\", \"0.0380\", \"-0.0207\", \"0.0471\"], [\"0.2700\", \"-0.0104\", \"-0.0599\", \"9.7469\", \"0.0366\", \"-0.0219\", \"0.0487\"], [\"0.2800\", \"-0.0230\", \"-0.0657\", \"9.7554\", \"0.0350\", \"-0.0232\", \"0.0504\"], [\"0.2900\", \"-0.0355\", \"-0.0713\", \"9.7652\", \"0.0334\", \"-0.0244\", \"0.0520\"], [\"0.3000\", \"-0.0478\", \"-0.0766\", \"9.7761\", \"0.0318\", \"-0.0256\", \"0.0536\"], [\"0.3100\", \"-0.0598\", \"-0.0817\", \"9.7879\", \"0.0300\", \"-0.0267\", \"0.0552\"], [\"0.3200\", \"-0.0715\", \"-0.0865\", \"9.8002\", \"0.0283\", \"-0.0278\", \"0.0567\"], [\"0.3300\", \"-0.0828\", \"-0.0911\", \"9.8127\", \"0.0264\", \"-0.0289\", \"0.0583\"], [\"0.3400\", \"-0.0936\", \"-0.0954\", \"9.8252\", \"0.0245\", \"-0.0299\", \"0.0598\"], [\"0.3500\", \"-0.1039\", \"-0.0993\", \"9.8373\", \"0.0226\", \"-0.0309\", \"0.0613\"], [\"0.3600\", \"-0.1136\", \"-0.1030\", \"9.8487\", \"0.0206\", \"-0.0318\", \"0.0628\"], [\"0.3700\", \"-0.1227\", \"-0.1063\", \"9.8592\", \"0.0186\", \"-0.0327\", \"0.0642\"], [\"0.3800\", \"-0.1311\", \"-0.1093\", \"9.8685\", \"0.0165\", \"-0.0336\", \"0.0657\"], [\"0.3900\", \"-0.1388\", \"-0.1119\", \"9.8763\", \"0.0144\", \"-0.0344\", \"0.0671\"], [\"0.4000\", \"-0.1457\", \"-0.1142\", \"9.8825\", \"0.0123\", \"-0.0351\", \"0.0685\"], [\"0.4100\", \"-0.1518\", \"-0.1161\", \"9.8869\", \"0.0102\", \"-0.0358\", \"0.0698\"], [\"0.4200\", \"-0.1570\", \"-0.1176\", \"9.8894\", \"0.0080\", \"-0.0364\", \"0.0712\"], [\"0.4300\", \"-0.1614\", \"-0.1188\", \"9.8900\", \"0.0058\", \"-0.0370\", \"0.0725\"], [\"0.4400\", \"-0.1649\", \"-0.1195\", \"9.8885\", \"0.0036\", \"-0.0376\", \"0.0738\"], [\"0.4500\", \"-0.1674\", \"-0.1199\", \"9.8852\", \"0.0014\", \"-0.0381\", \"0.0750\"], [\"0.4600\", \"-0.1690\", \"-0.1200\", \"9.8800\", \"-0.0008\", \"-0.0385\", \"0.0762\"], [\"0.4700\", \"-0.1697\", \"-0.1196\", \"9.8731\", \"-0.0030\", \"-0.0389\", \"0.0775\"], [\"0.4800\", \"-0.1694\", \"-0.1188\", \"9.8646\", \"-0.0052\", \"-0.0392\", \"0.0786\"], [\"0.4900\", \"-0.1682\", \"-0.1177\", \"9.8548\", \"-0.0073\", \"-0.0395\", \"0.0798\"]], \"total_rows\": 120, \"truncated\": true}','2026-12-16 00:41:24','2026-12-16 00:42:16'),
(11,3,'Manobras Agressivas de Quadrotor em Espaço Confinado','Acelerações até 3G e inversões rápidas em arena indoor.','v1.0','publico','publicado',0.00,500.000,'Crazyflie 2.1 + Optitrack','wireless','storage/datasets/3/11/quadrotor_confinado.csv','{\"columns\": [\"timestamp\", \"ax\", \"ay\", \"az\", \"gx\", \"gy\", \"gz\"], \"rows\": [[\"0.0000\", \"0.1093\", \"0.0376\", \"9.8576\", \"0.0298\", \"-0.0321\", \"0.0000\"], [\"0.0020\", \"0.1075\", \"0.0363\", \"9.8556\", \"0.0294\", \"-0.0323\", \"0.0004\"], [\"0.0040\", \"0.1057\", \"0.0350\", \"9.8535\", \"0.0291\", \"-0.0325\", \"0.0008\"], [\"0.0060\", \"0.1038\", \"0.0337\", \"9.8514\", \"0.0287\", \"-0.0327\", \"0.0011\"], [\"0.0080\", \"0.1019\", \"0.0324\", \"9.8492\", \"0.0283\", \"-0.0328\", \"0.0015\"], [\"0.0100\", \"0.1000\", \"0.0311\", \"9.8470\", \"0.0280\", \"-0.0330\", \"0.0019\"], [\"0.0120\", \"0.0980\", \"0.0298\", \"9.8448\", \"0.0276\", \"-0.0332\", \"0.0023\"], [\"0.0140\", \"0.0960\", \"0.0285\", \"9.8425\", \"0.0272\", \"-0.0333\", \"0.0026\"], [\"0.0160\", \"0.0941\", \"0.0272\", \"9.8402\", \"0.0269\", \"-0.0335\", \"0.0030\"], [\"0.0180\", \"0.0921\", \"0.0259\", \"9.8378\", \"0.0265\", \"-0.0337\", \"0.0034\"], [\"0.0200\", \"0.0900\", \"0.0245\", \"9.8355\", \"0.0261\", \"-0.0338\", \"0.0038\"], [\"0.0220\", \"0.0880\", \"0.0232\", \"9.8331\", \"0.0258\", \"-0.0340\", \"0.0041\"], [\"0.0240\", \"0.0859\", \"0.0219\", \"9.8306\", \"0.0254\", \"-0.0342\", \"0.0045\"], [\"0.0260\", \"0.0838\", \"0.0205\", \"9.8282\", \"0.0250\", \"-0.0343\", \"0.0049\"], [\"0.0280\", \"0.0817\", \"0.0192\", \"9.8257\", \"0.0246\", \"-0.0345\", \"0.0053\"], [\"0.0300\", \"0.0796\", \"0.0179\", \"9.8233\", \"0.0242\", \"-0.0346\", \"0.0057\"], [\"0.0320\", \"0.0775\", \"0.0165\", \"9.8208\", \"0.0238\", \"-0.0348\", \"0.0060\"], [\"0.0340\", \"0.0753\", \"0.0152\", \"9.8183\", \"0.0235\", \"-0.0349\", \"0.0064\"], [\"0.0360\", \"0.0731\", \"0.0138\", \"9.8158\", \"0.0231\", \"-0.0351\", \"0.0068\"], [\"0.0380\", \"0.0709\", \"0.0125\", \"9.8133\", \"0.0227\", \"-0.0352\", \"0.0072\"], [\"0.0400\", \"0.0687\", \"0.0111\", \"9.8108\", \"0.0223\", \"-0.0353\", \"0.0075\"], [\"0.0420\", \"0.0665\", \"0.0098\", \"9.8083\", \"0.0219\", \"-0.0355\", \"0.0079\"], [\"0.0440\", \"0.0643\", \"0.0084\", \"9.8057\", \"0.0215\", \"-0.0356\", \"0.0083\"], [\"0.0460\", \"0.0620\", \"0.0071\", \"9.8032\", \"0.0211\", \"-0.0358\", \"0.0087\"], [\"0.0480\", \"0.0598\", \"0.0057\", \"9.8007\", \"0.0207\", \"-0.0359\", \"0.0090\"], [\"0.0500\", \"0.0575\", \"0.0043\", \"9.7982\", \"0.0203\", \"-0.0360\", \"0.0094\"], [\"0.0520\", \"0.0552\", \"0.0030\", \"9.7958\", \"0.0199\", \"-0.0362\", \"0.0098\"], [\"0.0540\", \"0.0529\", \"0.0016\", \"9.7933\", \"0.0195\", \"-0.0363\", \"0.0102\"], [\"0.0560\", \"0.0506\", \"0.0003\", \"9.7909\", \"0.0191\", \"-0.0364\", \"0.0105\"], [\"0.0580\", \"0.0483\", \"-0.0011\", \"9.7884\", \"0.0187\", \"-0.0365\", \"0.0109\"], [\"0.0600\", \"0.0459\", \"-0.0024\", \"9.7860\", \"0.0183\", \"-0.0367\", \"0.0113\"], [\"0.0620\", \"0.0436\", \"-0.0038\", \"9.7836\", \"0.0179\", \"-0.0368\", \"0.0117\"], [\"0.0640\", \"0.0412\", \"-0.0051\", \"9.7813\", \"0.0174\", \"-0.0369\", \"0.0120\"], [\"0.0660\", \"0.0389\", \"-0.0065\", \"9.7789\", \"0.0170\", \"-0.0370\", \"0.0124\"], [\"0.0680\", \"0.0365\", \"-0.0079\", \"9.7766\", \"0.0166\", \"-0.0371\", \"0.0128\"], [\"0.0700\", \"0.0341\", \"-0.0092\", \"9.7744\", \"0.0162\", \"-0.0372\", \"0.0132\"], [\"0.0720\", \"0.0318\", \"-0.0106\", \"9.7721\", \"0.0158\", \"-0.0373\", \"0.0135\"], [\"0.0740\", \"0.0294\", \"-0.0119\", \"9.7699\", \"0.0154\", \"-0.0375\", \"0.0139\"], [\"0.0760\", \"0.0270\", \"-0.0133\", \"9.7678\", \"0.0150\", \"-0.0376\", \"0.0143\"], [\"0.0780\", \"0.0246\", \"-0.0146\", \"9.7657\", \"0.0145\", \"-0.0377\", \"0.0146\"], [\"0.0800\", \"0.0222\", \"-0.0160\", \"9.7636\", \"0.0141\", \"-0.0378\", \"0.0150\"], [\"0.0820\", \"0.0197\", \"-0.0173\", \"9.7616\", \"0.0137\", \"-0.0379\", \"0.0154\"], [\"0.0840\", \"0.0173\", \"-0.0186\", \"9.7596\", \"0.0133\", \"-0.0380\", \"0.0158\"], [\"0.0860\", \"0.0149\", \"-0.0200\", \"9.7577\", \"0.0128\", \"-0.0380\", \"0.0161\"], [\"0.0880\", \"0.0125\", \"-0.0213\", \"9.7558\", \"0.0124\", \"-0.0381\", \"0.0165\"], [\"0.0900\", \"0.0101\", \"-0.0227\", \"9.7540\", \"0.0120\", \"-0.0382\", \"0.0169\"], [\"0.0920\", \"0.0076\", \"-0.0240\", \"9.7522\", \"0.0116\", \"-0.0383\", \"0.0173\"], [\"0.0940\", \"0.0052\", \"-0.0253\", \"9.7505\", \"0.0111\", \"-0.0384\", \"0.0176\"], [\"0.0960\", \"0.0028\", \"-0.0266\", \"9.7489\", \"0.0107\", \"-0.0385\", \"0.0180\"], [\"0.0980\", \"0.0004\", \"-0.0280\", \"9.7473\", \"0.0103\", \"-0.0386\", \"0.0184\"]], \"total_rows\": 120, \"truncated\": true}','2026-12-16 00:41:24','2026-12-16 00:42:16'),
(12,6,'Repetibilidade de Trajetória em Robô de Entrega','10 voltas idênticas em corredor hospitalar para estudo de deriva.','v1.0','privado','rascunho',0.00,100.000,'MiR100 Autonomous','wired','storage/datasets/6/12/entrega_repetibilidade.csv','{\"columns\": [\"timestamp\", \"ax\", \"ay\", \"az\", \"gx\", \"gy\", \"gz\"], \"rows\": [[\"0.0000\", \"-0.0803\", \"-0.0429\", \"9.7565\", \"-0.0334\", \"-0.0298\", \"0.0000\"], [\"0.0100\", \"-0.0884\", \"-0.0492\", \"9.7479\", \"-0.0350\", \"-0.0287\", \"0.0019\"], [\"0.0200\", \"-0.0961\", \"-0.0553\", \"9.7408\", \"-0.0366\", \"-0.0277\", \"0.0038\"], [\"0.0300\", \"-0.1032\", \"-0.0612\", \"9.7353\", \"-0.0380\", \"-0.0265\", \"0.0057\"], [\"0.0400\", \"-0.1097\", \"-0.0670\", \"9.7318\", \"-0.0394\", \"-0.0254\", \"0.0075\"], [\"0.0500\", \"-0.1155\", \"-0.0725\", \"9.7301\", \"-0.0407\", \"-0.0242\", \"0.0094\"], [\"0.0600\", \"-0.1207\", \"-0.0778\", \"9.7304\", \"-0.0420\", \"-0.0230\", \"0.0113\"], [\"0.0700\", \"-0.1252\", \"-0.0828\", \"9.7327\", \"-0.0431\", \"-0.0217\", \"0.0132\"], [\"0.0800\", \"-0.1289\", \"-0.0876\", \"9.7369\", \"-0.0442\", \"-0.0205\", \"0.0150\"], [\"0.0900\", \"-0.1319\", \"-0.0921\", \"9.7429\", \"-0.0452\", \"-0.0192\", \"0.0169\"], [\"0.1000\", \"-0.1342\", \"-0.0963\", \"9.7505\", \"-0.0461\", \"-0.0178\", \"0.0187\"], [\"0.1100\", \"-0.1356\", \"-0.1002\", \"9.7596\", \"-0.0469\", \"-0.0165\", \"0.0206\"], [\"0.1200\", \"-0.1363\", \"-0.1038\", \"9.7699\", \"-0.0476\", \"-0.0151\", \"0.0224\"], [\"0.1300\", \"-0.1362\", \"-0.1070\", \"9.7813\", \"-0.0482\", \"-0.0137\", \"0.0243\"], [\"0.1400\", \"-0.1353\", \"-0.1099\", \"9.7933\", \"-0.0488\", \"-0.0122\", \"0.0261\"], [\"0.1500\", \"-0.1337\", \"-0.1125\", \"9.8057\", \"-0.0492\", \"-0.0108\", \"0.0279\"], [\"0.1600\", \"-0.1313\", \"-0.1146\", \"9.8183\", \"-0.0495\", \"-0.0093\", \"0.0297\"], [\"0.1700\", \"-0.1281\", \"-0.1165\", \"9.8306\", \"-0.0498\", \"-0.0079\", \"0.0315\"], [\"0.1800\", \"-0.1242\", \"-0.1179\", \"9.8425\", \"-0.0499\", \"-0.0064\", \"0.0333\"], [\"0.1900\", \"-0.1196\", \"-0.1190\", \"9.8535\", \"-0.0500\", \"-0.0049\", \"0.0351\"], [\"0.2000\", \"-0.1142\", \"-0.1197\", \"9.8635\", \"-0.0500\", \"-0.0034\", \"0.0368\"], [\"0.2100\", \"-0.1083\", \"-0.1200\", \"9.8721\", \"-0.0498\", \"-0.0019\", \"0.0386\"], [\"0.2200\", \"-0.1017\", \"-0.1199\", \"9.8792\", \"-0.0496\", \"-0.0004\", \"0.0403\"], [\"0.2300\", \"-0.0946\", \"-0.1194\", \"9.8847\", \"-0.0493\", \"0.0011\", \"0.0420\"], [\"0.2400\", \"-0.0869\", \"-0.1186\", \"9.8882\", \"-0.0488\", \"0.0026\", \"0.0437\"], [\"0.2500\", \"-0.0787\", \"-0.1174\", \"9.8899\", \"-0.0483\", \"0.0041\", \"0.0454\"], [\"0.2600\", \"-0.0701\", \"-0.1158\", \"9.8896\", \"-0.0477\", \"0.0056\", \"0.0471\"], [\"0.2700\", \"-0.0611\", \"-0.1138\", \"9.8873\", \"-0.0470\", \"0.0071\", \"0.0487\"], [\"0.2800\", \"-0.0517\", \"-0.1115\", \"9.8831\", \"-0.0462\", \"0.0086\", \"0.0504\"], [\"0.2900\", \"-0.0420\", \"-0.1088\", \"9.8771\", \"-0.0453\", \"0.0101\", \"0.0520\"], [\"0.3000\", \"-0.0322\", \"-0.1058\", \"9.8695\", \"-0.0443\", \"0.0115\", \"0.0536\"], [\"0.3100\", \"-0.0221\", \"-0.1024\", \"9.8604\", \"-0.0433\", \"0.0130\", \"0.0552\"], [\"0.3200\", \"-0.0119\", \"-0.0987\", \"9.8501\", \"-0.0421\", \"0.0144\", \"0.0567\"], [\"0.3300\", \"-0.0017\", \"-0.0947\", \"9.8387\", \"-0.0409\", \"0.0158\", \"0.0583\"], [\"0.3400\", \"0.0085\", \"-0.0904\", \"9.8267\", \"-0.0396\", \"0.0171\", \"0.0598\"], [\"0.3500\", \"0.0187\", \"-0.0858\", \"9.8143\", \"-0.0382\", \"0.0185\", \"0.0613\"], [\"0.3600\", \"0.0288\", \"-0.0809\", \"9.8017\", \"-0.0368\", \"0.0198\", \"0.0628\"], [\"0.3700\", \"0.0386\", \"-0.0758\", \"9.7894\", \"-0.0352\", \"0.0211\", \"0.0642\"], [\"0.3800\", \"0.0483\", \"-0.0704\", \"9.7775\", \"-0.0336\", \"0.0224\", \"0.0657\"], [\"0.3900\", \"0.0576\", \"-0.0648\", \"9.7665\", \"-0.0320\", \"0.0236\", \"0.0671\"], [\"0.4000\", \"0.0666\", \"-0.0590\", \"9.7565\", \"-0.0303\", \"0.0248\", \"0.0685\"], [\"0.4100\", \"0.0753\", \"-0.0530\", \"9.7479\", \"-0.0285\", \"0.0260\", \"0.0698\"], [\"0.4200\", \"0.0834\", \"-0.0468\", \"9.7408\", \"-0.0267\", \"0.0271\", \"0.0712\"], [\"0.4300\", \"0.0911\", \"-0.0405\", \"9.7353\", \"-0.0248\", \"0.0282\", \"0.0725\"], [\"0.4400\", \"0.0983\", \"-0.0340\", \"9.7318\", \"-0.0228\", \"0.0292\", \"0.0738\"], [\"0.4500\", \"0.1049\", \"-0.0275\", \"9.7301\", \"-0.0209\", \"0.0303\", \"0.0750\"], [\"0.4600\", \"0.1108\", \"-0.0208\", \"9.7304\", \"-0.0188\", \"0.0312\", \"0.0762\"], [\"0.4700\", \"0.1161\", \"-0.0141\", \"9.7327\", \"-0.0168\", \"0.0321\", \"0.0775\"], [\"0.4800\", \"0.1208\", \"-0.0073\", \"9.7369\", \"-0.0147\", \"0.0330\", \"0.0786\"], [\"0.4900\", \"0.1247\", \"-0.0006\", \"9.7429\", \"-0.0126\", \"0.0338\", \"0.0798\"]], \"total_rows\": 120, \"truncated\": true}','2026-12-16 00:41:24','2026-12-16 00:42:17');
/*!40000 ALTER TABLE `datasets` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `django_admin_log`
--

DROP TABLE IF EXISTS `django_admin_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_admin_log` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `action_time` datetime(6) NOT NULL,
  `object_id` longtext DEFAULT NULL,
  `object_repr` varchar(200) NOT NULL,
  `action_flag` smallint(5) unsigned NOT NULL CHECK (`action_flag` >= 0),
  `change_message` longtext NOT NULL,
  `content_type_id` int(11) DEFAULT NULL,
  `user_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `django_admin_log_content_type_id_c4bce8eb_fk_django_co` (`content_type_id`),
  KEY `django_admin_log_user_id_c564eba6_fk_users_user_id` (`user_id`),
  CONSTRAINT `django_admin_log_content_type_id_c4bce8eb_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`),
  CONSTRAINT `django_admin_log_user_id_c564eba6_fk_users_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_admin_log`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `django_admin_log` WRITE;
/*!40000 ALTER TABLE `django_admin_log` DISABLE KEYS */;
/*!40000 ALTER TABLE `django_admin_log` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `django_content_type`
--

DROP TABLE IF EXISTS `django_content_type`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_content_type` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `app_label` varchar(100) NOT NULL,
  `model` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `django_content_type_app_label_model_76bd3d3b_uniq` (`app_label`,`model`)
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_content_type`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `django_content_type` WRITE;
/*!40000 ALTER TABLE `django_content_type` DISABLE KEYS */;
INSERT INTO `django_content_type` VALUES
(18,'access','datasetaccess'),
(19,'access','download'),
(7,'account','emailaddress'),
(8,'account','emailconfirmation'),
(1,'admin','logentry'),
(24,'analytics','admindashboard'),
(26,'analytics','monthlydownloads'),
(25,'analytics','roledistribution'),
(3,'auth','group'),
(2,'auth','permission'),
(13,'catalog','datasetcatalog'),
(4,'contenttypes','contenttype'),
(14,'datasets','dataset'),
(15,'datasets','datasetsensor'),
(17,'datasets','datasettag'),
(16,'datasets','tag'),
(22,'moderation','certification'),
(23,'moderation','message'),
(21,'moderation','report'),
(20,'moderation','review'),
(5,'sessions','session'),
(6,'sites','site'),
(9,'socialaccount','socialaccount'),
(10,'socialaccount','socialapp'),
(11,'socialaccount','socialtoken'),
(12,'users','user');
/*!40000 ALTER TABLE `django_content_type` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `django_migrations`
--

DROP TABLE IF EXISTS `django_migrations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_migrations` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `app` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `applied` datetime(6) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=36 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_migrations`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `django_migrations` WRITE;
/*!40000 ALTER TABLE `django_migrations` DISABLE KEYS */;
INSERT INTO `django_migrations` VALUES
(1,'account','0001_initial','2026-12-16 00:41:26.383567'),
(2,'account','0002_email_max_length','2026-12-16 00:41:26.430127'),
(3,'account','0003_alter_emailaddress_create_unique_verified_email','2026-12-16 00:41:26.507723'),
(4,'account','0004_alter_emailaddress_drop_unique_email','2026-12-16 00:41:26.560218'),
(5,'account','0005_emailaddress_idx_upper_email','2026-12-16 00:41:26.565660'),
(6,'account','0006_emailaddress_lower','2026-12-16 00:41:26.577623'),
(7,'account','0007_emailaddress_idx_email','2026-12-16 00:41:26.640109'),
(8,'account','0008_emailaddress_unique_primary_email_fixup','2026-12-16 00:41:26.652820'),
(9,'account','0009_emailaddress_unique_primary_email','2026-12-16 00:41:26.657533'),
(10,'contenttypes','0001_initial','2026-12-16 00:41:26.746319'),
(11,'admin','0001_initial','2026-12-16 00:41:26.965933'),
(12,'admin','0002_logentry_remove_auto_add','2026-12-16 00:41:26.972904'),
(13,'admin','0003_logentry_add_action_flag_choices','2026-12-16 00:41:26.981331'),
(14,'contenttypes','0002_remove_content_type_name','2026-12-16 00:41:27.107580'),
(15,'auth','0001_initial','2026-12-16 00:41:27.526907'),
(16,'auth','0002_alter_permission_name_max_length','2026-12-16 00:41:27.610004'),
(17,'auth','0003_alter_user_email_max_length','2026-12-16 00:41:27.616978'),
(18,'auth','0004_alter_user_username_opts','2026-12-16 00:41:27.625653'),
(19,'auth','0005_alter_user_last_login_null','2026-12-16 00:41:27.632436'),
(20,'auth','0006_require_contenttypes_0002','2026-12-16 00:41:27.635757'),
(21,'auth','0007_alter_validators_add_error_messages','2026-12-16 00:41:27.641397'),
(22,'auth','0008_alter_user_username_max_length','2026-12-16 00:41:27.647146'),
(23,'auth','0009_alter_user_last_name_max_length','2026-12-16 00:41:27.653149'),
(24,'auth','0010_alter_group_name_max_length','2026-12-16 00:41:27.701772'),
(25,'auth','0011_update_proxy_permissions','2026-12-16 00:41:27.716897'),
(26,'auth','0012_alter_user_first_name_max_length','2026-12-16 00:41:27.724142'),
(27,'sessions','0001_initial','2026-12-16 00:41:27.810890'),
(28,'sites','0001_initial','2026-12-16 00:41:27.839591'),
(29,'sites','0002_alter_domain_unique','2026-12-16 00:41:27.896242'),
(30,'socialaccount','0001_initial','2026-12-16 00:41:28.588138'),
(31,'socialaccount','0002_token_max_lengths','2026-12-16 00:41:28.718759'),
(32,'socialaccount','0003_extra_data_default_dict','2026-12-16 00:41:28.725188'),
(33,'socialaccount','0004_app_provider_id_settings','2026-12-16 00:41:28.938668'),
(34,'socialaccount','0005_socialtoken_nullable_app','2026-12-16 00:41:29.152385'),
(35,'socialaccount','0006_alter_socialaccount_extra_data','2026-12-16 00:41:29.318225');
/*!40000 ALTER TABLE `django_migrations` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `django_session`
--

DROP TABLE IF EXISTS `django_session`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_session` (
  `session_key` varchar(40) NOT NULL,
  `session_data` longtext NOT NULL,
  `expire_date` datetime(6) NOT NULL,
  PRIMARY KEY (`session_key`),
  KEY `django_session_expire_date_a5c62663` (`expire_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_session`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `django_session` WRITE;
/*!40000 ALTER TABLE `django_session` DISABLE KEYS */;
INSERT INTO `django_session` VALUES
('3b8ue3pdh7xgv8v7fabxa9sp5tra4ogs','.eJyFkMFKxTAQRf8l6xKS9CVpuhLBrxApk2RqgzYNnRSVx_t32_o24sLdcObeuZe5Mghh2XIdYKsT5poC1LTkYcY6LZFY_3xlPzPrWQGij2WNrGFQWS-ts22npNZcKK0ubdcwnCG971KIc8oPsL5uxBNh4akUXiq7vTT_RA4b4bpfkHvKKTnBkOJf5iG8YT4WUArxgxG_Q-JPR5XHu-SXbwKadlMnhHbGGBmd1mP02PrL6FsZwFprXBvRjkGLzjlUKmgdHEQpXaec1Gr0ZxlCoqM8fpa0fu0_UcIZIW7fGklynQ:1xddCl:eN3VCXynDZT26XI4J-1GLaatMCprRQTjP1ucy_TCYlY','2026-12-30 00:49:15.045651');
/*!40000 ALTER TABLE `django_session` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `django_site`
--

DROP TABLE IF EXISTS `django_site`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `django_site` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `domain` varchar(100) NOT NULL,
  `name` varchar(50) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `django_site_domain_a2e37b91_uniq` (`domain`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `django_site`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `django_site` WRITE;
/*!40000 ALTER TABLE `django_site` DISABLE KEYS */;
INSERT INTO `django_site` VALUES
(1,'localhost:8000','Argus');
/*!40000 ALTER TABLE `django_site` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `downloads`
--

DROP TABLE IF EXISTS `downloads`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `downloads` (
  `download_id` bigint(20) NOT NULL AUTO_INCREMENT,
  `dataset_id` bigint(20) NOT NULL,
  `user_id` bigint(20) NOT NULL,
  `downloaded_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`download_id`),
  KEY `fk_downloads_user` (`user_id`),
  KEY `idx_downloads_dataset_date` (`dataset_id`,`downloaded_at`),
  CONSTRAINT `fk_downloads_dataset` FOREIGN KEY (`dataset_id`) REFERENCES `datasets` (`dataset_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_downloads_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `downloads`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `downloads` WRITE;
/*!40000 ALTER TABLE `downloads` DISABLE KEYS */;
INSERT INTO `downloads` VALUES
(1,1,4,'2026-10-16 00:41:24'),
(2,1,5,'2026-10-16 00:41:24'),
(3,1,6,'2026-11-16 00:41:24'),
(4,1,7,'2026-12-01 00:41:24'),
(5,1,2,'2026-12-11 00:41:24'),
(6,2,4,'2026-11-16 00:41:24'),
(7,2,5,'2026-11-26 00:41:24'),
(8,2,3,'2026-12-12 00:41:24'),
(9,3,4,'2026-12-08 00:41:24'),
(10,5,4,'2026-12-04 00:41:24'),
(11,5,5,'2026-12-07 00:41:24'),
(12,6,4,'2026-12-10 00:41:24'),
(13,6,5,'2026-12-13 00:41:24'),
(14,6,3,'2026-12-14 00:41:24'),
(15,9,5,'2026-12-15 00:41:24');
/*!40000 ALTER TABLE `downloads` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `messages`
--

DROP TABLE IF EXISTS `messages`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `messages` (
  `message_id` bigint(20) NOT NULL AUTO_INCREMENT,
  `dataset_id` bigint(20) DEFAULT NULL COMMENT 'Dataset em contexto (opcional; pode mudar entre mensagens)',
  `sender_id` bigint(20) NOT NULL,
  `receiver_id` bigint(20) NOT NULL,
  `parent_id` bigint(20) DEFAULT NULL,
  `body` text NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `read_at` datetime DEFAULT NULL,
  PRIMARY KEY (`message_id`),
  KEY `fk_messages_dataset` (`dataset_id`),
  KEY `fk_messages_parent` (`parent_id`),
  KEY `idx_messages_pair` (`sender_id`,`receiver_id`,`created_at`),
  KEY `idx_messages_receiver` (`receiver_id`,`created_at`),
  CONSTRAINT `fk_messages_dataset` FOREIGN KEY (`dataset_id`) REFERENCES `datasets` (`dataset_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_messages_parent` FOREIGN KEY (`parent_id`) REFERENCES `messages` (`message_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_messages_receiver` FOREIGN KEY (`receiver_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_messages_sender` FOREIGN KEY (`sender_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `chk_messages_participants` CHECK (`sender_id` <> `receiver_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `messages`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `messages` WRITE;
/*!40000 ALTER TABLE `messages` DISABLE KEYS */;
INSERT INTO `messages` VALUES
(1,1,4,3,NULL,'Olá Rui, os valores do eixo Z da IMU já descontam a gravidade (+9.81 m/s^2)?','2026-12-12 00:41:24','2026-12-13 00:41:24'),
(2,1,3,4,1,'Olá Ana! Não, estão em bruto com a gravidade incluída no eixo Z positivo.','2026-12-13 00:41:24','2026-12-14 00:41:24'),
(3,4,5,6,NULL,'Boa tarde Mariana, é possível partilhar a frequência de corte do filtro anti-aliasing?','2026-12-15 00:41:24',NULL);
/*!40000 ALTER TABLE `messages` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `reports`
--

DROP TABLE IF EXISTS `reports`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `reports` (
  `report_id` bigint(20) NOT NULL AUTO_INCREMENT,
  `reporter_id` bigint(20) NOT NULL,
  `dataset_id` bigint(20) DEFAULT NULL,
  `target_user_id` bigint(20) DEFAULT NULL,
  `category` enum('ficheiro_corrompido','metadados_incorretos','dados_falsos','privacidade','comportamento') NOT NULL,
  `description` text NOT NULL,
  `status` enum('aberto','em_analise','resolvido','rejeitado') NOT NULL DEFAULT 'aberto',
  `resolved_by` bigint(20) DEFAULT NULL,
  `resolved_at` datetime DEFAULT NULL,
  `resolution_note` text DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`report_id`),
  KEY `fk_reports_reporter` (`reporter_id`),
  KEY `fk_reports_dataset` (`dataset_id`),
  KEY `fk_reports_target_user` (`target_user_id`),
  KEY `fk_reports_resolved_by` (`resolved_by`),
  KEY `idx_reports_status` (`status`,`created_at`),
  CONSTRAINT `fk_reports_dataset` FOREIGN KEY (`dataset_id`) REFERENCES `datasets` (`dataset_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reports_reporter` FOREIGN KEY (`reporter_id`) REFERENCES `users` (`user_id`),
  CONSTRAINT `fk_reports_resolved_by` FOREIGN KEY (`resolved_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL,
  CONSTRAINT `fk_reports_target_user` FOREIGN KEY (`target_user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `chk_reports_target` CHECK (`dataset_id` is not null or `target_user_id` is not null)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reports`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `reports` WRITE;
/*!40000 ALTER TABLE `reports` DISABLE KEYS */;
INSERT INTO `reports` VALUES
(1,4,5,NULL,'metadados_incorretos','A frequência indicada na ficha do GPS aparece a 50 Hz mas os pacotes NMEA estão a 10 Hz.','aberto',NULL,NULL,NULL,'2026-12-13 00:41:24'),
(2,2,NULL,7,'comportamento','Envio repetido de mensagens comerciais externas não solicitadas.','em_analise',NULL,NULL,NULL,'2026-12-12 00:41:24'),
(3,5,6,NULL,'ficheiro_corrompido','Suspeita de valores saturados na coluna az.','resolvido',2,'2026-12-14 00:41:24','Contribuidor notificado para rever calibração.','2026-12-09 00:41:24'),
(4,4,NULL,9,'comportamento','Utilizador reincidente em comentários ofensivos nas reviews.','aberto',NULL,NULL,NULL,'2026-12-15 00:41:24');
/*!40000 ALTER TABLE `reports` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `reviews`
--

DROP TABLE IF EXISTS `reviews`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `reviews` (
  `review_id` bigint(20) NOT NULL AUTO_INCREMENT,
  `dataset_id` bigint(20) NOT NULL,
  `user_id` bigint(20) NOT NULL,
  `rating` tinyint(4) NOT NULL COMMENT '-1 = mau, 0 = neutro, 1 = bom',
  `comment` varchar(500) DEFAULT NULL,
  `hidden` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`review_id`),
  UNIQUE KEY `uq_reviews_dataset_user` (`dataset_id`,`user_id`),
  KEY `fk_reviews_user` (`user_id`),
  KEY `idx_reviews_dataset_visible` (`dataset_id`,`hidden`),
  CONSTRAINT `fk_reviews_dataset` FOREIGN KEY (`dataset_id`) REFERENCES `datasets` (`dataset_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reviews_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `chk_reviews_rating` CHECK (`rating` in (-1,0,1))
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reviews`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `reviews` WRITE;
/*!40000 ALTER TABLE `reviews` DISABLE KEYS */;
INSERT INTO `reviews` VALUES
(1,1,4,1,'Dados perfeitos, sincronização IMU/encoders impecável para ROS 2.',0,'2026-12-04 00:41:24'),
(2,1,5,1,'Sem ruído espúrio e metadados muito claros.',0,'2026-12-06 00:41:24'),
(3,1,6,1,'Referência sólida para SLAM indoor.',0,'2026-12-08 00:41:24'),
(4,2,4,1,'Excelente captura de deslizamento em piso molhado.',0,'2026-12-09 00:41:24'),
(5,2,5,0,'Bom dataset, mas faltam notas sobre coeficiente de atrito.',0,'2026-12-10 00:41:24'),
(6,2,3,1,'Muito útil para estimação de escorregamento.',0,'2026-12-13 00:41:24'),
(7,5,4,1,'Sinal RTK muito estável em zona aberta.',0,'2026-12-07 00:41:24'),
(8,5,5,0,'Taxa de 50 Hz suficiente, mas com alguma vibração na caixa.',0,'2026-12-10 00:41:24'),
(9,5,6,0,'Metadados corretos, útil para testes básicos.',0,'2026-12-12 00:41:24'),
(10,6,4,-1,'Saturação frequente nos eixos durante rajadas fortes.',0,'2026-12-11 00:41:24'),
(11,6,5,-1,'Timestamps com saltos irregulares sem explicação.',0,'2026-12-13 00:41:24'),
(12,6,3,-1,'Difícil de alinhar sem calibração descrita.',0,'2026-12-15 00:41:24');
/*!40000 ALTER TABLE `reviews` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `socialaccount_socialaccount`
--

DROP TABLE IF EXISTS `socialaccount_socialaccount`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `socialaccount_socialaccount` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `provider` varchar(200) NOT NULL,
  `uid` varchar(191) NOT NULL,
  `last_login` datetime(6) NOT NULL,
  `date_joined` datetime(6) NOT NULL,
  `extra_data` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`extra_data`)),
  `user_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `socialaccount_socialaccount_provider_uid_fc810c6e_uniq` (`provider`,`uid`),
  KEY `socialaccount_socialaccount_user_id_8146e70c_fk_users_user_id` (`user_id`),
  CONSTRAINT `socialaccount_socialaccount_user_id_8146e70c_fk_users_user_id` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `socialaccount_socialaccount`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `socialaccount_socialaccount` WRITE;
/*!40000 ALTER TABLE `socialaccount_socialaccount` DISABLE KEYS */;
/*!40000 ALTER TABLE `socialaccount_socialaccount` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `socialaccount_socialapp`
--

DROP TABLE IF EXISTS `socialaccount_socialapp`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `socialaccount_socialapp` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `provider` varchar(30) NOT NULL,
  `name` varchar(40) NOT NULL,
  `client_id` varchar(191) NOT NULL,
  `secret` varchar(191) NOT NULL,
  `key` varchar(191) NOT NULL,
  `provider_id` varchar(200) NOT NULL,
  `settings` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`settings`)),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `socialaccount_socialapp`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `socialaccount_socialapp` WRITE;
/*!40000 ALTER TABLE `socialaccount_socialapp` DISABLE KEYS */;
/*!40000 ALTER TABLE `socialaccount_socialapp` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `socialaccount_socialapp_sites`
--

DROP TABLE IF EXISTS `socialaccount_socialapp_sites`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `socialaccount_socialapp_sites` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `socialapp_id` int(11) NOT NULL,
  `site_id` int(11) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `socialaccount_socialapp_sites_socialapp_id_site_id_71a9a768_uniq` (`socialapp_id`,`site_id`),
  KEY `socialaccount_socialapp_sites_site_id_2579dee5_fk_django_site_id` (`site_id`),
  CONSTRAINT `socialaccount_social_socialapp_id_97fb6e7d_fk_socialacc` FOREIGN KEY (`socialapp_id`) REFERENCES `socialaccount_socialapp` (`id`),
  CONSTRAINT `socialaccount_socialapp_sites_site_id_2579dee5_fk_django_site_id` FOREIGN KEY (`site_id`) REFERENCES `django_site` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `socialaccount_socialapp_sites`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `socialaccount_socialapp_sites` WRITE;
/*!40000 ALTER TABLE `socialaccount_socialapp_sites` DISABLE KEYS */;
/*!40000 ALTER TABLE `socialaccount_socialapp_sites` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `socialaccount_socialtoken`
--

DROP TABLE IF EXISTS `socialaccount_socialtoken`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `socialaccount_socialtoken` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `token` longtext NOT NULL,
  `token_secret` longtext NOT NULL,
  `expires_at` datetime(6) DEFAULT NULL,
  `account_id` int(11) NOT NULL,
  `app_id` int(11) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `socialaccount_socialtoken_app_id_account_id_fca4e0ac_uniq` (`app_id`,`account_id`),
  KEY `socialaccount_social_account_id_951f210e_fk_socialacc` (`account_id`),
  CONSTRAINT `socialaccount_social_account_id_951f210e_fk_socialacc` FOREIGN KEY (`account_id`) REFERENCES `socialaccount_socialaccount` (`id`),
  CONSTRAINT `socialaccount_social_app_id_636a42d7_fk_socialacc` FOREIGN KEY (`app_id`) REFERENCES `socialaccount_socialapp` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_uca1400_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `socialaccount_socialtoken`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `socialaccount_socialtoken` WRITE;
/*!40000 ALTER TABLE `socialaccount_socialtoken` DISABLE KEYS */;
/*!40000 ALTER TABLE `socialaccount_socialtoken` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `tags`
--

DROP TABLE IF EXISTS `tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `tags` (
  `tag_id` bigint(20) NOT NULL AUTO_INCREMENT,
  `name` varchar(60) NOT NULL,
  PRIMARY KEY (`tag_id`),
  UNIQUE KEY `uq_tags_name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tags`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `tags` WRITE;
/*!40000 ALTER TABLE `tags` DISABLE KEYS */;
INSERT INTO `tags` VALUES
(6,'drone-uav'),
(11,'forca-torque'),
(9,'gps-rtk'),
(7,'imu'),
(12,'indoor'),
(4,'manipulador-6dof'),
(8,'odometria'),
(13,'outdoor'),
(3,'quadrupede'),
(5,'robo-agricola'),
(1,'robo-diferencial'),
(2,'robo-omnidirecional'),
(10,'vibracao');
/*!40000 ALTER TABLE `tags` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `user_id` bigint(20) NOT NULL AUTO_INCREMENT,
  `nome` varchar(150) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` set('investigador','contribuidor','moderador','admin') NOT NULL DEFAULT 'investigador',
  `flags` set('suspenso','banido','verificado','sinalizado') NOT NULL DEFAULT '',
  `affiliation` varchar(200) DEFAULT NULL COMMENT 'Equipa, grupo ou instituição (team/group)',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `last_login` datetime DEFAULT NULL COMMENT 'Preenchido pelo Django (AbstractBaseUser)',
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `uq_users_email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

SET @OLD_AUTOCOMMIT=@@AUTOCOMMIT, @@AUTOCOMMIT=0;
LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES
(1,'Administrador Argus','admin@argus.isep.ipp.pt','pbkdf2_sha256$1000000$fV9WlVZgiEClMKWUyZs04Q$Ok+VutedxzRAeeOKc9/OkIRN08guD+HfPsrVN8XgbFs=','admin','verificado','DEE / ISEP','2026-12-16 00:41:23','2026-12-16 00:49:15'),
(2,'Inês Curadora','ines.moderadora@argus.isep.ipp.pt','pbkdf2_sha256$1000000$Spxn4r1l1giSBb3QQx72oQ$by6tWR8wLrhKwKX8kIp4JsY/I2yEzWCF/M8QvQHQ4Hg=','moderador','verificado','Laboratório de Robótica ISEP','2026-12-16 00:41:23','2026-12-16 00:47:45'),
(3,'Rui Contribuidor','rui.contribuidor@isep.ipp.pt','pbkdf2_sha256$1000000$wILnR32zy6PfgnsmNquKjh$xUZZeH4G2+R0Wsppg1C7yQ8176DtV6+dj2HqrYm69AM=','investigador,contribuidor','verificado','Doutorando INESC TEC / ISEP','2026-12-16 00:41:23','2026-12-16 00:46:57'),
(4,'Ana Investigadora','ana.investigadora@fe.up.pt','pbkdf2_sha256$1000000$DKz1NJrxGhwM8aBdYM5V8Z$rxo3CfWKyca+eDW1R3NZ27NejoW4IE3GHAjh2XkW5oA=','investigador','','FEUP — Engenharia Eletrotécnica','2026-12-16 00:41:23','2026-12-16 00:45:53'),
(5,'Carlos Investigador','carlos.robotica@ua.pt','pbkdf2_sha256$600000$F6lb9hS2A7bZCPwm$7xBqlRIsyNZTjE6ENxMXwlz5fQPStakFUp+1NW0jYag=','investigador','','Universidade de Aveiro','2026-12-16 00:41:23',NULL),
(6,'Mariana Silva','mariana.silva@robotics.org','pbkdf2_sha256$600000$u1L8bkpo8nP8XrBU$3g2QXOwTtuigi118FUp4OVzKu91iGtUdS/OZQcuoE4Q=','investigador,contribuidor','','Open Robotics Foundation','2026-12-16 00:41:23',NULL),
(7,'Pedro Suspenso','pedro.infrator@spam.pt','pbkdf2_sha256$1000000$SM33foccw16RQ24Jq8WzXn$H/1/8sanQT+hDldaLn+EktP9UDIBgF6JAcEVd3z7hZY=','investigador','suspenso','Conta Experimental','2026-10-17 00:41:23',NULL),
(8,'Carla Banida','carla.banida@spam.pt','pbkdf2_sha256$600000$NYXX39xT7YMO2Xsv$/nfjL5oB71Jw8CqVNMxY9bNaOskDjSumk0r4zZ/BNfI=','investigador','banido','Conta Experimental','2026-09-17 00:41:23',NULL),
(9,'Tiago Sinalizado','tiago.sinalizado@isep.ipp.pt','pbkdf2_sha256$600000$NYXX39xT7YMO2Xsv$/nfjL5oB71Jw8CqVNMxY9bNaOskDjSumk0r4zZ/BNfI=','investigador','sinalizado','Ex-Estudante ISEP','2025-06-16 00:41:23',NULL);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;
COMMIT;
SET AUTOCOMMIT=@OLD_AUTOCOMMIT;

--
-- Temporary table structure for view `vw_admin_dashboard`
--

DROP TABLE IF EXISTS `vw_admin_dashboard`;
/*!50001 DROP VIEW IF EXISTS `vw_admin_dashboard`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `vw_admin_dashboard` AS SELECT
 NULL AS `total_users`,
 NULL AS `suspended_users`,
 NULL AS `flagged_users`,
 NULL AS `total_datasets`,
 NULL AS `published_datasets`,
 NULL AS `total_downloads`,
 NULL AS `open_reports`,
 NULL AS `pending_certifications`,
 NULL AS `pending_payments` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `vw_dataset_catalog`
--

DROP TABLE IF EXISTS `vw_dataset_catalog`;
/*!50001 DROP VIEW IF EXISTS `vw_dataset_catalog`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `vw_dataset_catalog` AS SELECT
 NULL AS `dataset_id`,
 NULL AS `owner_id`,
 NULL AS `owner_name`,
 NULL AS `owner_affiliation`,
 NULL AS `name`,
 NULL AS `description`,
 NULL AS `dataset_version`,
 NULL AS `visibility`,
 NULL AS `price`,
 NULL AS `sample_rate`,
 NULL AS `device_model`,
 NULL AS `connection`,
 NULL AS `downloads`,
 NULL AS `review_count`,
 NULL AS `avg_rating`,
 NULL AS `reviews_bom`,
 NULL AS `reviews_neutra`,
 NULL AS `reviews_mau`,
 NULL AS `qualitative_label`,
 NULL AS `is_certified`,
 NULL AS `created_at`,
 NULL AS `updated_at` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `vw_moderation_queue`
--

DROP TABLE IF EXISTS `vw_moderation_queue`;
/*!50001 DROP VIEW IF EXISTS `vw_moderation_queue`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `vw_moderation_queue` AS SELECT
 NULL AS `item_type`,
 NULL AS `item_id`,
 NULL AS `dataset_id`,
 NULL AS `dataset_name`,
 NULL AS `requester_id`,
 NULL AS `requester_name`,
 NULL AS `created_at`,
 NULL AS `status`,
 NULL AS `summary` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `vw_monthly_downloads`
--

DROP TABLE IF EXISTS `vw_monthly_downloads`;
/*!50001 DROP VIEW IF EXISTS `vw_monthly_downloads`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `vw_monthly_downloads` AS SELECT
 NULL AS `year_month`,
 NULL AS `total_downloads`,
 NULL AS `unique_users`,
 NULL AS `active_datasets` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `vw_role_distribution`
--

DROP TABLE IF EXISTS `vw_role_distribution`;
/*!50001 DROP VIEW IF EXISTS `vw_role_distribution`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8mb4;
/*!50001 CREATE VIEW `vw_role_distribution` AS SELECT
 NULL AS `role`,
 NULL AS `total` */;
SET character_set_client = @saved_cs_client;

--
-- Dumping routines for database 'argus_db'
--

--
-- Final view structure for view `vw_admin_dashboard`
--

/*!50001 DROP VIEW IF EXISTS `vw_admin_dashboard`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_uca1400_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`argus_user`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_admin_dashboard` AS select (select count(0) from `users`) AS `total_users`,(select count(0) from `users` where find_in_set('suspenso',`users`.`flags`)) AS `suspended_users`,(select count(0) from `users` where find_in_set('sinalizado',`users`.`flags`)) AS `flagged_users`,(select count(0) from `datasets`) AS `total_datasets`,(select count(0) from `datasets` where `datasets`.`status` = 'publicado') AS `published_datasets`,(select count(0) from `downloads`) AS `total_downloads`,(select count(0) from `reports` where `reports`.`status` in ('aberto','em_analise')) AS `open_reports`,(select count(0) from `certifications` where `certifications`.`status` = 'pendente') AS `pending_certifications`,(select count(0) from `dataset_access` where `dataset_access`.`status` = 'em_validacao') AS `pending_payments` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_dataset_catalog`
--

/*!50001 DROP VIEW IF EXISTS `vw_dataset_catalog`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_uca1400_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`argus_user`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_dataset_catalog` AS select `d`.`dataset_id` AS `dataset_id`,`d`.`owner_id` AS `owner_id`,`u`.`nome` AS `owner_name`,`u`.`affiliation` AS `owner_affiliation`,`d`.`name` AS `name`,`d`.`description` AS `description`,`d`.`dataset_version` AS `dataset_version`,`d`.`visibility` AS `visibility`,`d`.`price` AS `price`,`d`.`sample_rate` AS `sample_rate`,`d`.`device_model` AS `device_model`,`d`.`connection` AS `connection`,coalesce(`dl`.`total_downloads`,0) AS `downloads`,coalesce(`rv`.`review_count`,0) AS `review_count`,round(`rv`.`avg_rating`,2) AS `avg_rating`,coalesce(`rv`.`reviews_bom`,0) AS `reviews_bom`,coalesce(`rv`.`reviews_neutra`,0) AS `reviews_neutra`,coalesce(`rv`.`reviews_mau`,0) AS `reviews_mau`,case when coalesce(`rv`.`review_count`,0) = 0 then 'sem_avaliacoes' when round(`rv`.`avg_rating`,2) <= -0.34 then 'mau' when round(`rv`.`avg_rating`,2) >= 0.34 then 'bom' else 'neutro' end AS `qualitative_label`,`cert`.`dataset_id` is not null AS `is_certified`,`d`.`created_at` AS `created_at`,`d`.`updated_at` AS `updated_at` from ((((`datasets` `d` join `users` `u` on(`u`.`user_id` = `d`.`owner_id`)) left join (select distinct `certifications`.`dataset_id` AS `dataset_id` from `certifications` where `certifications`.`status` = 'aprovado') `cert` on(`cert`.`dataset_id` = `d`.`dataset_id`)) left join (select `downloads`.`dataset_id` AS `dataset_id`,count(0) AS `total_downloads` from `downloads` group by `downloads`.`dataset_id`) `dl` on(`dl`.`dataset_id` = `d`.`dataset_id`)) left join (select `reviews`.`dataset_id` AS `dataset_id`,count(0) AS `review_count`,avg(`reviews`.`rating`) AS `avg_rating`,sum(`reviews`.`rating` = 1) AS `reviews_bom`,sum(`reviews`.`rating` = 0) AS `reviews_neutra`,sum(`reviews`.`rating` = -1) AS `reviews_mau` from `reviews` where `reviews`.`hidden` = 0 group by `reviews`.`dataset_id`) `rv` on(`rv`.`dataset_id` = `d`.`dataset_id`)) where `d`.`status` = 'publicado' */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_moderation_queue`
--

/*!50001 DROP VIEW IF EXISTS `vw_moderation_queue`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_uca1400_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`argus_user`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_moderation_queue` AS select 'certification' AS `item_type`,`c`.`cert_id` AS `item_id`,`d`.`dataset_id` AS `dataset_id`,`d`.`name` AS `dataset_name`,`u`.`user_id` AS `requester_id`,`u`.`nome` AS `requester_name`,`c`.`requested_at` AS `created_at`,`c`.`status` AS `status`,concat('Versão: ',`d`.`dataset_version`,' | Robô: ',left(`c`.`robot_desc`,50)) AS `summary` from ((`certifications` `c` join `datasets` `d` on(`d`.`dataset_id` = `c`.`dataset_id`)) join `users` `u` on(`u`.`user_id` = `d`.`owner_id`)) where `c`.`status` = 'pendente' union all select 'access_proof' AS `item_type`,`da`.`access_id` AS `item_id`,`d`.`dataset_id` AS `dataset_id`,`d`.`name` AS `dataset_name`,`u`.`user_id` AS `requester_id`,`u`.`nome` AS `requester_name`,`da`.`requested_at` AS `created_at`,`da`.`status` AS `status`,concat('Preço: ',`d`.`price`,' € | Comprovativo: ',coalesce(`da`.`proof_path`,'N/A')) AS `summary` from ((`dataset_access` `da` join `datasets` `d` on(`d`.`dataset_id` = `da`.`dataset_id`)) join `users` `u` on(`u`.`user_id` = `da`.`user_id`)) where `da`.`status` = 'em_validacao' union all select 'report' AS `item_type`,`rep`.`report_id` AS `item_id`,`rep`.`dataset_id` AS `dataset_id`,coalesce(`d`.`name`,concat('Utilizador: ',`tu`.`nome`)) AS `dataset_name`,`u`.`user_id` AS `requester_id`,`u`.`nome` AS `requester_name`,`rep`.`created_at` AS `created_at`,`rep`.`status` AS `status`,concat('Categoria: ',`rep`.`category`,' | ',left(`rep`.`description`,50)) AS `summary` from (((`reports` `rep` join `users` `u` on(`u`.`user_id` = `rep`.`reporter_id`)) left join `datasets` `d` on(`d`.`dataset_id` = `rep`.`dataset_id`)) left join `users` `tu` on(`tu`.`user_id` = `rep`.`target_user_id`)) where `rep`.`status` in ('aberto','em_analise') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_monthly_downloads`
--

/*!50001 DROP VIEW IF EXISTS `vw_monthly_downloads`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_uca1400_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`argus_user`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_monthly_downloads` AS select date_format(`dl`.`downloaded_at`,'%Y-%m') AS `year_month`,count(0) AS `total_downloads`,count(distinct `dl`.`user_id`) AS `unique_users`,count(distinct `dl`.`dataset_id`) AS `active_datasets` from `downloads` `dl` group by date_format(`dl`.`downloaded_at`,'%Y-%m') */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `vw_role_distribution`
--

/*!50001 DROP VIEW IF EXISTS `vw_role_distribution`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_uca1400_ai_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`argus_user`@`%` SQL SECURITY DEFINER */
/*!50001 VIEW `vw_role_distribution` AS select 'investigador' AS `role`,count(0) AS `total` from `users` where find_in_set('investigador',`users`.`role`) union all select 'contribuidor' AS `contribuidor`,count(0) AS `COUNT(*)` from `users` where find_in_set('contribuidor',`users`.`role`) union all select 'moderador' AS `moderador`,count(0) AS `COUNT(*)` from `users` where find_in_set('moderador',`users`.`role`) union all select 'admin' AS `admin`,count(0) AS `COUNT(*)` from `users` where find_in_set('admin',`users`.`role`) */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*M!100616 SET NOTE_VERBOSITY=@OLD_NOTE_VERBOSITY */;

-- Dump completed on 2026-12-16  0:59:30
