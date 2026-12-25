-- MySQL dump 10.13  Distrib 8.0.45, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: fleetms
-- ------------------------------------------------------
-- Server version	8.0.45

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `api_keys`
--

DROP TABLE IF EXISTS `api_keys`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `api_keys` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `api_key_hash` varbinary(512) DEFAULT NULL,
  `expires_at` datetime(6) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_api_keys_hash` (`api_key_hash`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `api_keys`
--

LOCK TABLES `api_keys` WRITE;
/*!40000 ALTER TABLE `api_keys` DISABLE KEYS */;
/*!40000 ALTER TABLE `api_keys` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `billing_invoices`
--

DROP TABLE IF EXISTS `billing_invoices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `billing_invoices` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `number` text COLLATE utf8mb4_unicode_ci,
  `status` text COLLATE utf8mb4_unicode_ci,
  `currency` text COLLATE utf8mb4_unicode_ci,
  `amount_due` decimal(18,4) DEFAULT NULL,
  `amount_paid` decimal(18,4) DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `period_start` datetime(6) DEFAULT NULL,
  `period_end` datetime(6) DEFAULT NULL,
  `due_date` date DEFAULT NULL,
  `issued_at` datetime(6) DEFAULT NULL,
  `paid_at` datetime(6) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `subscription_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_billing_invoices_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `billing_invoices`
--

LOCK TABLES `billing_invoices` WRITE;
/*!40000 ALTER TABLE `billing_invoices` DISABLE KEYS */;
/*!40000 ALTER TABLE `billing_invoices` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `billing_payments`
--

DROP TABLE IF EXISTS `billing_payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `billing_payments` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `reference` text COLLATE utf8mb4_unicode_ci,
  `provider` text COLLATE utf8mb4_unicode_ci,
  `method` text COLLATE utf8mb4_unicode_ci,
  `status` text COLLATE utf8mb4_unicode_ci,
  `amount` decimal(18,4) DEFAULT NULL,
  `provider_reference` text COLLATE utf8mb4_unicode_ci,
  `checkout_url` text COLLATE utf8mb4_unicode_ci,
  `instructions` json DEFAULT NULL,
  `customer_name` text COLLATE utf8mb4_unicode_ci,
  `customer_email` text COLLATE utf8mb4_unicode_ci,
  `customer_phone` text COLLATE utf8mb4_unicode_ci,
  `failure_reason` text COLLATE utf8mb4_unicode_ci,
  `raw_request` json DEFAULT NULL,
  `raw_response` json DEFAULT NULL,
  `paid_at` datetime(6) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `invoice_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `subscription_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_billing_payments_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `billing_payments`
--

LOCK TABLES `billing_payments` WRITE;
/*!40000 ALTER TABLE `billing_payments` DISABLE KEYS */;
/*!40000 ALTER TABLE `billing_payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `billing_plans`
--

DROP TABLE IF EXISTS `billing_plans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `billing_plans` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `code` text COLLATE utf8mb4_unicode_ci,
  `name` text COLLATE utf8mb4_unicode_ci,
  `description` text COLLATE utf8mb4_unicode_ci,
  `interval` text COLLATE utf8mb4_unicode_ci,
  `interval_count` bigint DEFAULT NULL,
  `price` decimal(18,4) DEFAULT NULL,
  `price_per_vehicle` decimal(18,4) DEFAULT NULL,
  `included_vehicles` bigint DEFAULT NULL,
  `max_vehicles` bigint DEFAULT NULL,
  `trial_days` bigint DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `billing_plans`
--

LOCK TABLES `billing_plans` WRITE;
/*!40000 ALTER TABLE `billing_plans` DISABLE KEYS */;
/*!40000 ALTER TABLE `billing_plans` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `billing_subscriptions`
--

DROP TABLE IF EXISTS `billing_subscriptions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `billing_subscriptions` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` text COLLATE utf8mb4_unicode_ci,
  `quantity` bigint DEFAULT NULL,
  `current_period_start` datetime(6) DEFAULT NULL,
  `current_period_end` datetime(6) DEFAULT NULL,
  `trial_end` datetime(6) DEFAULT NULL,
  `started_at` datetime(6) DEFAULT NULL,
  `canceled_at` datetime(6) DEFAULT NULL,
  `provider` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `plan_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_billing_subscriptions_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `billing_subscriptions`
--

LOCK TABLES `billing_subscriptions` WRITE;
/*!40000 ALTER TABLE `billing_subscriptions` DISABLE KEYS */;
/*!40000 ALTER TABLE `billing_subscriptions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `client_profiles`
--

DROP TABLE IF EXISTS `client_profiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `client_profiles` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `contact_name` text COLLATE utf8mb4_unicode_ci,
  `contact_email` text COLLATE utf8mb4_unicode_ci,
  `contact_phone` text COLLATE utf8mb4_unicode_ci,
  `address` text COLLATE utf8mb4_unicode_ci,
  `reg_number` text COLLATE utf8mb4_unicode_ci,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `status` text COLLATE utf8mb4_unicode_ci,
  `verified_at` datetime(6) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `verified_by_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `owner_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_client_profiles_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `client_profiles`
--

LOCK TABLES `client_profiles` WRITE;
/*!40000 ALTER TABLE `client_profiles` DISABLE KEYS */;
/*!40000 ALTER TABLE `client_profiles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `comments`
--

DROP TABLE IF EXISTS `comments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `comments` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `body` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `author_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `issue_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `work_order_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `inspection_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_comments_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `comments`
--

LOCK TABLES `comments` WRITE;
/*!40000 ALTER TABLE `comments` DISABLE KEYS */;
/*!40000 ALTER TABLE `comments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `contacts`
--

DROP TABLE IF EXISTS `contacts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `contacts` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci,
  `company` text COLLATE utf8mb4_unicode_ci,
  `title` text COLLATE utf8mb4_unicode_ci,
  `contact_type` text COLLATE utf8mb4_unicode_ci,
  `phone` text COLLATE utf8mb4_unicode_ci,
  `email` text COLLATE utf8mb4_unicode_ci,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `archived_at` datetime(6) DEFAULT NULL,
  `owner_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_contacts_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `contacts`
--

LOCK TABLES `contacts` WRITE;
/*!40000 ALTER TABLE `contacts` DISABLE KEYS */;
/*!40000 ALTER TABLE `contacts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `drivers`
--

DROP TABLE IF EXISTS `drivers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `drivers` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `first_name` text COLLATE utf8mb4_unicode_ci,
  `last_name` text COLLATE utf8mb4_unicode_ci,
  `status` text COLLATE utf8mb4_unicode_ci,
  `phone` text COLLATE utf8mb4_unicode_ci,
  `email` text COLLATE utf8mb4_unicode_ci,
  `license_number` text COLLATE utf8mb4_unicode_ci,
  `license_class` text COLLATE utf8mb4_unicode_ci,
  `license_expiry` date DEFAULT NULL,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `archived_at` datetime(6) DEFAULT NULL,
  `owner_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_drivers_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `drivers`
--

LOCK TABLES `drivers` WRITE;
/*!40000 ALTER TABLE `drivers` DISABLE KEYS */;
INSERT INTO `drivers` VALUES ('bbbbbbbb-0001-4000-8000-000000000001','Chanda','Banda','Active','+260 97 000 0001',NULL,'DL-1001',NULL,NULL,NULL,'2026-12-23 15:50:49.833137','2026-12-23 15:50:49.833137',NULL,NULL,'11111111-1111-4111-8111-111111111111'),('bbbbbbbb-0002-4000-8000-000000000002','Mwansa','Phiri','Active','+260 97 000 0002',NULL,'DL-1002',NULL,NULL,NULL,'2026-12-23 15:50:49.833137','2026-12-23 15:50:49.833137',NULL,NULL,'11111111-1111-4111-8111-111111111111');
/*!40000 ALTER TABLE `drivers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `expenses`
--

DROP TABLE IF EXISTS `expenses`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `expenses` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `expense_date` date DEFAULT NULL,
  `category` text COLLATE utf8mb4_unicode_ci,
  `amount` decimal(18,4) DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `odometer` decimal(18,4) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `archived_at` datetime(6) DEFAULT NULL,
  `owner_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vendor_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_expenses_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `expenses`
--

LOCK TABLES `expenses` WRITE;
/*!40000 ALTER TABLE `expenses` DISABLE KEYS */;
/*!40000 ALTER TABLE `expenses` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `flyway_schema_history`
--

DROP TABLE IF EXISTS `flyway_schema_history`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `flyway_schema_history` (
  `installed_rank` int NOT NULL,
  `version` varchar(50) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `description` varchar(200) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` varchar(20) COLLATE utf8mb4_unicode_ci NOT NULL,
  `script` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `checksum` int DEFAULT NULL,
  `installed_by` varchar(100) COLLATE utf8mb4_unicode_ci NOT NULL,
  `installed_on` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `execution_time` int NOT NULL,
  `success` tinyint(1) NOT NULL,
  PRIMARY KEY (`installed_rank`),
  KEY `flyway_schema_history_s_idx` (`success`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `flyway_schema_history`
--

LOCK TABLES `flyway_schema_history` WRITE;
/*!40000 ALTER TABLE `flyway_schema_history` DISABLE KEYS */;
INSERT INTO `flyway_schema_history` VALUES (1,'1','init schema','SQL','V1__init_schema.sql',1370930031,'root','2026-12-23 07:50:49',1578,1),(2,'2','seed','SQL','V2__seed.sql',2069452196,'root','2026-12-23 07:50:49',20,1);
/*!40000 ALTER TABLE `flyway_schema_history` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fuel_entries`
--

DROP TABLE IF EXISTS `fuel_entries`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fuel_entries` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `odometer` decimal(18,4) DEFAULT NULL,
  `refueled_at` datetime(6) DEFAULT NULL,
  `quantity` decimal(18,4) DEFAULT NULL,
  `cost` decimal(18,4) DEFAULT NULL,
  `fuel_type` text COLLATE utf8mb4_unicode_ci,
  `payment_method` text COLLATE utf8mb4_unicode_ci,
  `location` text COLLATE utf8mb4_unicode_ci,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `refueled_by_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `archived_at` datetime(6) DEFAULT NULL,
  `owner_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `receipt_image_key` text COLLATE utf8mb4_unicode_ci,
  `receipt_thumbnail_key` text COLLATE utf8mb4_unicode_ci,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_fuel_entries_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fuel_entries`
--

LOCK TABLES `fuel_entries` WRITE;
/*!40000 ALTER TABLE `fuel_entries` DISABLE KEYS */;
INSERT INTO `fuel_entries` VALUES ('db9855f1-c921-4411-bacf-62d381da28e9',123456.0000,NULL,40.0000,80.0000,'Diesel',NULL,NULL,NULL,'2026-12-23 08:09:20.293662','2026-12-23 08:09:20.293662','b0853fb6-8992-49f1-aff9-e2a39649970a',NULL,NULL,NULL,NULL,NULL,'11111111-1111-4111-8111-111111111111'),('eeeeeeee-0001-4000-8000-000000000001',45200.0000,'2026-12-23 15:50:49.834083',65.0000,95.0000,'Diesel',NULL,NULL,NULL,'2026-12-23 15:50:49.834083','2026-12-23 15:50:49.834083','aaaaaaaa-0001-4000-8000-000000000001',NULL,NULL,NULL,NULL,NULL,'11111111-1111-4111-8111-111111111111');
/*!40000 ALTER TABLE `fuel_entries` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inspection_assignments`
--

DROP TABLE IF EXISTS `inspection_assignments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inspection_assignments` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `due_on` date DEFAULT NULL,
  `completed_at` datetime(6) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `schedule_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `inspection_form_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `assigned_to_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `inspection_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_inspection_assignments_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inspection_assignments`
--

LOCK TABLES `inspection_assignments` WRITE;
/*!40000 ALTER TABLE `inspection_assignments` DISABLE KEYS */;
/*!40000 ALTER TABLE `inspection_assignments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inspection_failures`
--

DROP TABLE IF EXISTS `inspection_failures`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inspection_failures` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `item_id` text COLLATE utf8mb4_unicode_ci,
  `item_label` text COLLATE utf8mb4_unicode_ci,
  `value_snapshot` text COLLATE utf8mb4_unicode_ci,
  `comment` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `inspection_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `issue_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_inspection_failures_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inspection_failures`
--

LOCK TABLES `inspection_failures` WRITE;
/*!40000 ALTER TABLE `inspection_failures` DISABLE KEYS */;
/*!40000 ALTER TABLE `inspection_failures` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inspection_form_versions`
--

DROP TABLE IF EXISTS `inspection_form_versions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inspection_form_versions` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `version_number` bigint DEFAULT NULL,
  `schema` json DEFAULT NULL,
  `published_at` datetime(6) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `inspection_form_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `published_by_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_inspection_form_versions_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inspection_form_versions`
--

LOCK TABLES `inspection_form_versions` WRITE;
/*!40000 ALTER TABLE `inspection_form_versions` DISABLE KEYS */;
/*!40000 ALTER TABLE `inspection_form_versions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inspection_forms`
--

DROP TABLE IF EXISTS `inspection_forms`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inspection_forms` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `title` text COLLATE utf8mb4_unicode_ci,
  `description` text COLLATE utf8mb4_unicode_ci,
  `status` text COLLATE utf8mb4_unicode_ci,
  `draft_schema` json DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_inspection_forms_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inspection_forms`
--

LOCK TABLES `inspection_forms` WRITE;
/*!40000 ALTER TABLE `inspection_forms` DISABLE KEYS */;
/*!40000 ALTER TABLE `inspection_forms` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inspection_schedules`
--

DROP TABLE IF EXISTS `inspection_schedules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inspection_schedules` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci,
  `interval_days` bigint DEFAULT NULL,
  `start_date` date DEFAULT NULL,
  `active` tinyint(1) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `inspection_form_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `assigned_to_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_inspection_schedules_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inspection_schedules`
--

LOCK TABLES `inspection_schedules` WRITE;
/*!40000 ALTER TABLE `inspection_schedules` DISABLE KEYS */;
/*!40000 ALTER TABLE `inspection_schedules` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inspections`
--

DROP TABLE IF EXISTS `inspections`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inspections` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` text COLLATE utf8mb4_unicode_ci,
  `result` text COLLATE utf8mb4_unicode_ci,
  `submitted_at` datetime(6) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `inspection_form_version_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `inspection_form_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `submitted_by_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `workflows_ran_at` datetime(6) DEFAULT NULL,
  `archived_at` datetime(6) DEFAULT NULL,
  `owner_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_inspections_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inspections`
--

LOCK TABLES `inspections` WRITE;
/*!40000 ALTER TABLE `inspections` DISABLE KEYS */;
/*!40000 ALTER TABLE `inspections` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `inventory_locations`
--

DROP TABLE IF EXISTS `inventory_locations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `inventory_locations` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci,
  `description` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `archived_at` datetime(6) DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_inventory_locations_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `inventory_locations`
--

LOCK TABLES `inventory_locations` WRITE;
/*!40000 ALTER TABLE `inventory_locations` DISABLE KEYS */;
INSERT INTO `inventory_locations` VALUES ('ffffffff-0001-4000-8000-000000000001','Main Store','Central spare parts store','2026-12-23 15:50:49.834351','2026-12-23 15:50:49.834351',NULL,'11111111-1111-4111-8111-111111111111');
/*!40000 ALTER TABLE `inventory_locations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `invitations`
--

DROP TABLE IF EXISTS `invitations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `invitations` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` text COLLATE utf8mb4_unicode_ci,
  `hashed_token` text COLLATE utf8mb4_unicode_ci,
  `expires_at` datetime(6) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `invited_by_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_invitations_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `invitations`
--

LOCK TABLES `invitations` WRITE;
/*!40000 ALTER TABLE `invitations` DISABLE KEYS */;
/*!40000 ALTER TABLE `invitations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `issue_documents`
--

DROP TABLE IF EXISTS `issue_documents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `issue_documents` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `filename` text COLLATE utf8mb4_unicode_ci,
  `storage_key` text COLLATE utf8mb4_unicode_ci,
  `content_type` text COLLATE utf8mb4_unicode_ci,
  `byte_size` bigint DEFAULT NULL,
  `caption` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `issue_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_issue_documents_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `issue_documents`
--

LOCK TABLES `issue_documents` WRITE;
/*!40000 ALTER TABLE `issue_documents` DISABLE KEYS */;
/*!40000 ALTER TABLE `issue_documents` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `issue_photos`
--

DROP TABLE IF EXISTS `issue_photos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `issue_photos` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `image_key` text COLLATE utf8mb4_unicode_ci,
  `thumbnail_key` text COLLATE utf8mb4_unicode_ci,
  `caption` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `issue_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_issue_photos_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `issue_photos`
--

LOCK TABLES `issue_photos` WRITE;
/*!40000 ALTER TABLE `issue_photos` DISABLE KEYS */;
/*!40000 ALTER TABLE `issue_photos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `issue_watchers`
--

DROP TABLE IF EXISTS `issue_watchers`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `issue_watchers` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `issue_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_issue_watchers_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `issue_watchers`
--

LOCK TABLES `issue_watchers` WRITE;
/*!40000 ALTER TABLE `issue_watchers` DISABLE KEYS */;
/*!40000 ALTER TABLE `issue_watchers` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `issues`
--

DROP TABLE IF EXISTS `issues`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `issues` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `issue_number` bigint DEFAULT NULL,
  `title` text COLLATE utf8mb4_unicode_ci,
  `description` text COLLATE utf8mb4_unicode_ci,
  `priority` text COLLATE utf8mb4_unicode_ci,
  `reported_at` datetime(6) DEFAULT NULL,
  `due_date` date DEFAULT NULL,
  `mileage` decimal(18,4) DEFAULT NULL,
  `hours` decimal(18,4) DEFAULT NULL,
  `resolved_at` datetime(6) DEFAULT NULL,
  `closed_at` datetime(6) DEFAULT NULL,
  `resolve_comments` text COLLATE utf8mb4_unicode_ci,
  `close_comments` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `status` text COLLATE utf8mb4_unicode_ci,
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `reported_by_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `assigned_to_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `work_order_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `archived_at` datetime(6) DEFAULT NULL,
  `owner_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_issues_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `issues`
--

LOCK TABLES `issues` WRITE;
/*!40000 ALTER TABLE `issues` DISABLE KEYS */;
INSERT INTO `issues` VALUES ('dddddddd-0001-4000-8000-000000000001',1,'Rear tyre puncture','Left rear tyre loses air overnight','High','2026-12-23 15:50:49.833821',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'2026-12-23 15:50:49.833821','2026-12-23 15:50:49.833821','Open','aaaaaaaa-0001-4000-8000-000000000001',NULL,NULL,NULL,NULL,NULL,'11111111-1111-4111-8111-111111111111');
/*!40000 ALTER TABLE `issues` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `issues_versions`
--

DROP TABLE IF EXISTS `issues_versions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `issues_versions` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `version_action_type` text COLLATE utf8mb4_unicode_ci,
  `version_action_name` text COLLATE utf8mb4_unicode_ci,
  `version_source_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `changes` json DEFAULT NULL,
  `version_inserted_at` datetime(6) DEFAULT NULL,
  `version_updated_at` datetime(6) DEFAULT NULL,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_issues_versions_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `issues_versions`
--

LOCK TABLES `issues_versions` WRITE;
/*!40000 ALTER TABLE `issues_versions` DISABLE KEYS */;
/*!40000 ALTER TABLE `issues_versions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notification_preferences`
--

DROP TABLE IF EXISTS `notification_preferences`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notification_preferences` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `issues` tinyint(1) DEFAULT NULL,
  `comments` tinyint(1) DEFAULT NULL,
  `inspections` tinyint(1) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_notification_preferences_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notification_preferences`
--

LOCK TABLES `notification_preferences` WRITE;
/*!40000 ALTER TABLE `notification_preferences` DISABLE KEYS */;
/*!40000 ALTER TABLE `notification_preferences` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `notifications` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `type` text COLLATE utf8mb4_unicode_ci,
  `title` text COLLATE utf8mb4_unicode_ci,
  `body` text COLLATE utf8mb4_unicode_ci,
  `path` text COLLATE utf8mb4_unicode_ci,
  `read_at` datetime(6) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `recipient_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `actor_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_notifications_org` (`organization_id`),
  KEY `idx_notifications_recipient` (`recipient_id`,`read_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `organizations`
--

DROP TABLE IF EXISTS `organizations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `organizations` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `public_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `unit_system` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT 'metric',
  `currency` varchar(8) COLLATE utf8mb4_unicode_ci DEFAULT 'USD',
  `timezone` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT 'UTC',
  `date_format` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT 'YYYY-MM-DD',
  `account_type` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT 'business',
  `status` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT 'active',
  `suspended_at` datetime(6) DEFAULT NULL,
  `suspension_reason` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`),
  UNIQUE KEY `public_id` (`public_id`),
  UNIQUE KEY `idx_organizations_public_id` (`public_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `organizations`
--

LOCK TABLES `organizations` WRITE;
/*!40000 ALTER TABLE `organizations` DISABLE KEYS */;
INSERT INTO `organizations` VALUES ('11111111-1111-4111-8111-111111111111','Kabwe Haulage Ltd','kabwe-haulage','metric','USD','UTC','YYYY-MM-DD','business','active',NULL,NULL,'2026-12-23 15:50:49.817206','2026-12-23 15:50:49.817206');
/*!40000 ALTER TABLE `organizations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `part_categories`
--

DROP TABLE IF EXISTS `part_categories`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `part_categories` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci,
  `description` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_part_categories_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `part_categories`
--

LOCK TABLES `part_categories` WRITE;
/*!40000 ALTER TABLE `part_categories` DISABLE KEYS */;
/*!40000 ALTER TABLE `part_categories` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `part_stocks`
--

DROP TABLE IF EXISTS `part_stocks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `part_stocks` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `quantity` decimal(18,4) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `inventory_location_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `part_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_part_stocks_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `part_stocks`
--

LOCK TABLES `part_stocks` WRITE;
/*!40000 ALTER TABLE `part_stocks` DISABLE KEYS */;
INSERT INTO `part_stocks` VALUES ('ffffffff-0003-4000-8000-000000000001',2.0000,'2026-12-23 15:50:49.834975','2026-12-23 15:50:49.834975','ffffffff-0001-4000-8000-000000000001','ffffffff-0002-4000-8000-000000000001','11111111-1111-4111-8111-111111111111');
/*!40000 ALTER TABLE `part_stocks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `parts`
--

DROP TABLE IF EXISTS `parts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `parts` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `part_number` text COLLATE utf8mb4_unicode_ci,
  `name` text COLLATE utf8mb4_unicode_ci,
  `description` text COLLATE utf8mb4_unicode_ci,
  `oem_part_number` text COLLATE utf8mb4_unicode_ci,
  `unit_cost` decimal(18,4) DEFAULT NULL,
  `unit_measurement` text COLLATE utf8mb4_unicode_ci,
  `manufacturer` text COLLATE utf8mb4_unicode_ci,
  `track_inventory` tinyint(1) DEFAULT NULL,
  `quantity_threshold` decimal(18,4) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `category_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `archived_at` datetime(6) DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_parts_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `parts`
--

LOCK TABLES `parts` WRITE;
/*!40000 ALTER TABLE `parts` DISABLE KEYS */;
INSERT INTO `parts` VALUES ('ffffffff-0002-4000-8000-000000000001','BP-Isuzu-NPR','Brake Pad Set',NULL,NULL,45.0000,NULL,NULL,1,4.0000,'2026-12-23 15:50:49.834581','2026-12-23 15:50:49.834581',NULL,NULL,'11111111-1111-4111-8111-111111111111'),('ffffffff-0002-4000-8000-000000000002','EO-15W40-5L','Engine Oil 15W40 (5L)',NULL,NULL,28.0000,NULL,NULL,1,6.0000,'2026-12-23 15:50:49.834581','2026-12-23 15:50:49.834581',NULL,NULL,'11111111-1111-4111-8111-111111111111');
/*!40000 ALTER TABLE `parts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `permissions`
--

DROP TABLE IF EXISTS `permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `permissions` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci,
  `label` text COLLATE utf8mb4_unicode_ci,
  `description` text COLLATE utf8mb4_unicode_ci,
  `group` text COLLATE utf8mb4_unicode_ci,
  `resource_module` text COLLATE utf8mb4_unicode_ci,
  `action_name` text COLLATE utf8mb4_unicode_ci,
  `active` tinyint(1) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `permissions`
--

LOCK TABLES `permissions` WRITE;
/*!40000 ALTER TABLE `permissions` DISABLE KEYS */;
INSERT INTO `permissions` VALUES ('77777777-0001-4000-8000-000000000001','create_vehicle','Create vehicle',NULL,NULL,NULL,NULL,1,'2026-12-23 15:50:49.821549','2026-12-23 15:50:49.821549'),('77777777-0001-4000-8000-000000000002','read_vehicle','View vehicles',NULL,NULL,NULL,NULL,1,'2026-12-23 15:50:49.821549','2026-12-23 15:50:49.821549'),('77777777-0001-4000-8000-000000000003','update_vehicle','Update vehicle',NULL,NULL,NULL,NULL,1,'2026-12-23 15:50:49.821549','2026-12-23 15:50:49.821549'),('77777777-0001-4000-8000-000000000004','destroy_vehicle','Delete vehicle',NULL,NULL,NULL,NULL,1,'2026-12-23 15:50:49.821549','2026-12-23 15:50:49.821549'),('77777777-0002-4000-8000-000000000001','create_work_order','Create work order',NULL,NULL,NULL,NULL,1,'2026-12-23 15:50:49.821549','2026-12-23 15:50:49.821549'),('77777777-0002-4000-8000-000000000002','read_work_order','View work orders',NULL,NULL,NULL,NULL,1,'2026-12-23 15:50:49.821549','2026-12-23 15:50:49.821549'),('77777777-0002-4000-8000-000000000003','update_work_order','Update work order',NULL,NULL,NULL,NULL,1,'2026-12-23 15:50:49.821549','2026-12-23 15:50:49.821549'),('77777777-0003-4000-8000-000000000001','create_issue','Report issue',NULL,NULL,NULL,NULL,1,'2026-12-23 15:50:49.821549','2026-12-23 15:50:49.821549'),('77777777-0003-4000-8000-000000000002','read_issue','View issues',NULL,NULL,NULL,NULL,1,'2026-12-23 15:50:49.821549','2026-12-23 15:50:49.821549'),('77777777-0004-4000-8000-000000000001','create_inspection','Submit inspection',NULL,NULL,NULL,NULL,1,'2026-12-23 15:50:49.821549','2026-12-23 15:50:49.821549'),('77777777-0004-4000-8000-000000000002','read_inspection','View inspections',NULL,NULL,NULL,NULL,1,'2026-12-23 15:50:49.821549','2026-12-23 15:50:49.821549'),('77777777-0005-4000-8000-000000000001','create_fuel_entry','Log fuel',NULL,NULL,NULL,NULL,1,'2026-12-23 15:50:49.821549','2026-12-23 15:50:49.821549'),('77777777-0005-4000-8000-000000000002','read_fuel_entry','View fuel entries',NULL,NULL,NULL,NULL,1,'2026-12-23 15:50:49.821549','2026-12-23 15:50:49.821549'),('77777777-0006-4000-8000-000000000001','manage_settings','Manage organization settings',NULL,NULL,NULL,NULL,1,'2026-12-23 15:50:49.821549','2026-12-23 15:50:49.821549');
/*!40000 ALTER TABLE `permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `platform_access_logs`
--

DROP TABLE IF EXISTS `platform_access_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `platform_access_logs` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `admin_user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_platform_access_logs_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `platform_access_logs`
--

LOCK TABLES `platform_access_logs` WRITE;
/*!40000 ALTER TABLE `platform_access_logs` DISABLE KEYS */;
/*!40000 ALTER TABLE `platform_access_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `renewal_types`
--

DROP TABLE IF EXISTS `renewal_types`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `renewal_types` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci,
  `description` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_renewal_types_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `renewal_types`
--

LOCK TABLES `renewal_types` WRITE;
/*!40000 ALTER TABLE `renewal_types` DISABLE KEYS */;
/*!40000 ALTER TABLE `renewal_types` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `role_permissions`
--

DROP TABLE IF EXISTS `role_permissions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `role_permissions` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `role_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `permission_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_role_permissions_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `role_permissions`
--

LOCK TABLES `role_permissions` WRITE;
/*!40000 ALTER TABLE `role_permissions` DISABLE KEYS */;
INSERT INTO `role_permissions` VALUES ('920900a2-fea5-11f1-a5e7-fc9d05266ca9','2026-12-23 15:50:49.822971','2026-12-23 15:50:49.822971','55555555-5555-4555-8555-555555555555','77777777-0001-4000-8000-000000000001','11111111-1111-4111-8111-111111111111'),('920903f5-fea5-11f1-a5e7-fc9d05266ca9','2026-12-23 15:50:49.822971','2026-12-23 15:50:49.822971','55555555-5555-4555-8555-555555555555','77777777-0001-4000-8000-000000000002','11111111-1111-4111-8111-111111111111'),('920904ca-fea5-11f1-a5e7-fc9d05266ca9','2026-12-23 15:50:49.822971','2026-12-23 15:50:49.822971','55555555-5555-4555-8555-555555555555','77777777-0001-4000-8000-000000000003','11111111-1111-4111-8111-111111111111'),('9209053d-fea5-11f1-a5e7-fc9d05266ca9','2026-12-23 15:50:49.822971','2026-12-23 15:50:49.822971','55555555-5555-4555-8555-555555555555','77777777-0001-4000-8000-000000000004','11111111-1111-4111-8111-111111111111'),('920905b3-fea5-11f1-a5e7-fc9d05266ca9','2026-12-23 15:50:49.822971','2026-12-23 15:50:49.822971','55555555-5555-4555-8555-555555555555','77777777-0002-4000-8000-000000000001','11111111-1111-4111-8111-111111111111'),('9209061c-fea5-11f1-a5e7-fc9d05266ca9','2026-12-23 15:50:49.822971','2026-12-23 15:50:49.822971','55555555-5555-4555-8555-555555555555','77777777-0002-4000-8000-000000000002','11111111-1111-4111-8111-111111111111'),('9209067b-fea5-11f1-a5e7-fc9d05266ca9','2026-12-23 15:50:49.822971','2026-12-23 15:50:49.822971','55555555-5555-4555-8555-555555555555','77777777-0002-4000-8000-000000000003','11111111-1111-4111-8111-111111111111'),('920906db-fea5-11f1-a5e7-fc9d05266ca9','2026-12-23 15:50:49.822971','2026-12-23 15:50:49.822971','55555555-5555-4555-8555-555555555555','77777777-0003-4000-8000-000000000001','11111111-1111-4111-8111-111111111111'),('92090735-fea5-11f1-a5e7-fc9d05266ca9','2026-12-23 15:50:49.822971','2026-12-23 15:50:49.822971','55555555-5555-4555-8555-555555555555','77777777-0003-4000-8000-000000000002','11111111-1111-4111-8111-111111111111'),('9209078d-fea5-11f1-a5e7-fc9d05266ca9','2026-12-23 15:50:49.822971','2026-12-23 15:50:49.822971','55555555-5555-4555-8555-555555555555','77777777-0004-4000-8000-000000000001','11111111-1111-4111-8111-111111111111'),('920907e5-fea5-11f1-a5e7-fc9d05266ca9','2026-12-23 15:50:49.822971','2026-12-23 15:50:49.822971','55555555-5555-4555-8555-555555555555','77777777-0004-4000-8000-000000000002','11111111-1111-4111-8111-111111111111'),('9209085f-fea5-11f1-a5e7-fc9d05266ca9','2026-12-23 15:50:49.822971','2026-12-23 15:50:49.822971','55555555-5555-4555-8555-555555555555','77777777-0005-4000-8000-000000000001','11111111-1111-4111-8111-111111111111'),('920908c0-fea5-11f1-a5e7-fc9d05266ca9','2026-12-23 15:50:49.822971','2026-12-23 15:50:49.822971','55555555-5555-4555-8555-555555555555','77777777-0005-4000-8000-000000000002','11111111-1111-4111-8111-111111111111'),('9209091e-fea5-11f1-a5e7-fc9d05266ca9','2026-12-23 15:50:49.822971','2026-12-23 15:50:49.822971','55555555-5555-4555-8555-555555555555','77777777-0006-4000-8000-000000000001','11111111-1111-4111-8111-111111111111');
/*!40000 ALTER TABLE `role_permissions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `roles`
--

DROP TABLE IF EXISTS `roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `roles` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci,
  `description` text COLLATE utf8mb4_unicode_ci,
  `is_system` tinyint(1) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_roles_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `roles`
--

LOCK TABLES `roles` WRITE;
/*!40000 ALTER TABLE `roles` DISABLE KEYS */;
INSERT INTO `roles` VALUES ('55555555-5555-4555-8555-555555555555','Admin','Full access to the organization',1,'2026-12-23 15:50:49.820605','2026-12-23 15:50:49.820605','11111111-1111-4111-8111-111111111111'),('55555555-5555-4555-8555-555555555556','Manager','Manage fleet operations',0,'2026-12-23 15:50:49.820605','2026-12-23 15:50:49.820605','11111111-1111-4111-8111-111111111111'),('55555555-5555-4555-8555-555555555557','Driver','Log fuel, inspections and issues',0,'2026-12-23 15:50:49.820605','2026-12-23 15:50:49.820605','11111111-1111-4111-8111-111111111111');
/*!40000 ALTER TABLE `roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `service_group_schedules`
--

DROP TABLE IF EXISTS `service_group_schedules`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `service_group_schedules` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mileage_interval` decimal(18,4) DEFAULT NULL,
  `time_interval` bigint DEFAULT NULL,
  `time_interval_unit` text COLLATE utf8mb4_unicode_ci,
  `mileage_threshold` decimal(18,4) DEFAULT NULL,
  `time_threshold_days` bigint DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `service_group_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `service_task_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_service_group_schedules_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `service_group_schedules`
--

LOCK TABLES `service_group_schedules` WRITE;
/*!40000 ALTER TABLE `service_group_schedules` DISABLE KEYS */;
/*!40000 ALTER TABLE `service_group_schedules` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `service_group_vehicles`
--

DROP TABLE IF EXISTS `service_group_vehicles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `service_group_vehicles` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `service_group_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_service_group_vehicles_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `service_group_vehicles`
--

LOCK TABLES `service_group_vehicles` WRITE;
/*!40000 ALTER TABLE `service_group_vehicles` DISABLE KEYS */;
/*!40000 ALTER TABLE `service_group_vehicles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `service_groups`
--

DROP TABLE IF EXISTS `service_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `service_groups` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci,
  `description` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_service_groups_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `service_groups`
--

LOCK TABLES `service_groups` WRITE;
/*!40000 ALTER TABLE `service_groups` DISABLE KEYS */;
/*!40000 ALTER TABLE `service_groups` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `service_reminders`
--

DROP TABLE IF EXISTS `service_reminders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `service_reminders` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `mileage_interval` decimal(18,4) DEFAULT NULL,
  `time_interval` bigint DEFAULT NULL,
  `time_interval_unit` text COLLATE utf8mb4_unicode_ci,
  `mileage_threshold` decimal(18,4) DEFAULT NULL,
  `time_threshold_days` bigint DEFAULT NULL,
  `last_completed_mileage` decimal(18,4) DEFAULT NULL,
  `last_completed_date` date DEFAULT NULL,
  `next_due_mileage` decimal(18,4) DEFAULT NULL,
  `next_due_date` date DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `service_task_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `service_group_schedule_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `archived_at` datetime(6) DEFAULT NULL,
  `owner_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_service_reminders_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `service_reminders`
--

LOCK TABLES `service_reminders` WRITE;
/*!40000 ALTER TABLE `service_reminders` DISABLE KEYS */;
/*!40000 ALTER TABLE `service_reminders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `service_tasks`
--

DROP TABLE IF EXISTS `service_tasks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `service_tasks` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci,
  `description` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_service_tasks_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `service_tasks`
--

LOCK TABLES `service_tasks` WRITE;
/*!40000 ALTER TABLE `service_tasks` DISABLE KEYS */;
/*!40000 ALTER TABLE `service_tasks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `taggings`
--

DROP TABLE IF EXISTS `taggings`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `taggings` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `tag_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `issue_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `work_order_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `part_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_taggings_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `taggings`
--

LOCK TABLES `taggings` WRITE;
/*!40000 ALTER TABLE `taggings` DISABLE KEYS */;
/*!40000 ALTER TABLE `taggings` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tags`
--

DROP TABLE IF EXISTS `tags`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tags` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `color` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_tags_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tags`
--

LOCK TABLES `tags` WRITE;
/*!40000 ALTER TABLE `tags` DISABLE KEYS */;
/*!40000 ALTER TABLE `tags` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tokens`
--

DROP TABLE IF EXISTS `tokens`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tokens` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `jti` text COLLATE utf8mb4_unicode_ci,
  `subject` text COLLATE utf8mb4_unicode_ci,
  `expires_at` datetime(6) DEFAULT NULL,
  `purpose` text COLLATE utf8mb4_unicode_ci,
  `extra_data` json DEFAULT NULL,
  `created_at` datetime(6) DEFAULT NULL,
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tokens`
--

LOCK TABLES `tokens` WRITE;
/*!40000 ALTER TABLE `tokens` DISABLE KEYS */;
/*!40000 ALTER TABLE `tokens` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_organizations`
--

DROP TABLE IF EXISTS `user_organizations`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_organizations` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id`),
  KEY `idx_user_organizations_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_organizations`
--

LOCK TABLES `user_organizations` WRITE;
/*!40000 ALTER TABLE `user_organizations` DISABLE KEYS */;
INSERT INTO `user_organizations` VALUES ('44444444-4444-4444-8444-444444444444','11111111-1111-4111-8111-111111111111','2026-12-23 15:50:49.820244','2026-12-23 15:50:49.820244','22222222-2222-4222-8222-222222222222','active');
/*!40000 ALTER TABLE `user_organizations` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_profiles`
--

DROP TABLE IF EXISTS `user_profiles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_profiles` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `first_name` text COLLATE utf8mb4_unicode_ci,
  `last_name` text COLLATE utf8mb4_unicode_ci,
  `other_name` text COLLATE utf8mb4_unicode_ci,
  `phone_number` text COLLATE utf8mb4_unicode_ci,
  `secondary_phone_number` text COLLATE utf8mb4_unicode_ci,
  `date_of_birth` date DEFAULT NULL,
  `address` text COLLATE utf8mb4_unicode_ci,
  `city` text COLLATE utf8mb4_unicode_ci,
  `state` text COLLATE utf8mb4_unicode_ci,
  `postal_code` text COLLATE utf8mb4_unicode_ci,
  `profile_photo` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user_profiles_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_profiles`
--

LOCK TABLES `user_profiles` WRITE;
/*!40000 ALTER TABLE `user_profiles` DISABLE KEYS */;
/*!40000 ALTER TABLE `user_profiles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `user_roles`
--

DROP TABLE IF EXISTS `user_roles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `user_roles` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_user_roles_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `user_roles`
--

LOCK TABLES `user_roles` WRITE;
/*!40000 ALTER TABLE `user_roles` DISABLE KEYS */;
INSERT INTO `user_roles` VALUES ('66666666-6666-4666-8666-666666666666','55555555-5555-4555-8555-555555555555','2026-12-23 15:50:49.821272','2026-12-23 15:50:49.821272','22222222-2222-4222-8222-222222222222','11111111-1111-4111-8111-111111111111');
/*!40000 ALTER TABLE `user_roles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `email` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `hashed_password` text COLLATE utf8mb4_unicode_ci,
  `confirmed_at` datetime(6) DEFAULT NULL,
  `is_super_admin` tinyint(1) DEFAULT NULL,
  `last_organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `username` text COLLATE utf8mb4_unicode_ci,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES ('22222222-2222-4222-8222-222222222222','manager@kabwehaulage.example','$2a$12$KIJcaA9JxqPCmloLUEsLe.9dr8zDm2qkUN9cbj.jBgOaK9HwyJlP.','2026-12-23 15:50:49.818957',0,NULL,'manager'),('33333333-3333-4333-8333-333333333333','admin@fleetms.example','$2a$12$KIJcaA9JxqPCmloLUEsLe.9dr8zDm2qkUN9cbj.jBgOaK9HwyJlP.','2026-12-23 15:50:49.818957',1,NULL,'admin');
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicle_assignments`
--

DROP TABLE IF EXISTS `vehicle_assignments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_assignments` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `start_datetime` datetime(6) DEFAULT NULL,
  `end_datetime` datetime(6) DEFAULT NULL,
  `start_mileage` decimal(18,4) DEFAULT NULL,
  `end_mileage` decimal(18,4) DEFAULT NULL,
  `comments` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `assignee_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `owner_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `driver_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vehicle_assignments_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicle_assignments`
--

LOCK TABLES `vehicle_assignments` WRITE;
/*!40000 ALTER TABLE `vehicle_assignments` DISABLE KEYS */;
/*!40000 ALTER TABLE `vehicle_assignments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicle_assignments_versions`
--

DROP TABLE IF EXISTS `vehicle_assignments_versions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_assignments_versions` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `version_action_type` text COLLATE utf8mb4_unicode_ci,
  `version_action_name` text COLLATE utf8mb4_unicode_ci,
  `version_source_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `changes` json DEFAULT NULL,
  `version_inserted_at` datetime(6) DEFAULT NULL,
  `version_updated_at` datetime(6) DEFAULT NULL,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vehicle_assignments_versions_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicle_assignments_versions`
--

LOCK TABLES `vehicle_assignments_versions` WRITE;
/*!40000 ALTER TABLE `vehicle_assignments_versions` DISABLE KEYS */;
/*!40000 ALTER TABLE `vehicle_assignments_versions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicle_documents`
--

DROP TABLE IF EXISTS `vehicle_documents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_documents` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `filename` text COLLATE utf8mb4_unicode_ci,
  `storage_key` text COLLATE utf8mb4_unicode_ci,
  `content_type` text COLLATE utf8mb4_unicode_ci,
  `byte_size` bigint DEFAULT NULL,
  `caption` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vehicle_documents_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicle_documents`
--

LOCK TABLES `vehicle_documents` WRITE;
/*!40000 ALTER TABLE `vehicle_documents` DISABLE KEYS */;
/*!40000 ALTER TABLE `vehicle_documents` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicle_groups`
--

DROP TABLE IF EXISTS `vehicle_groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_groups` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci,
  `description` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `archived_at` datetime(6) DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vehicle_groups_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicle_groups`
--

LOCK TABLES `vehicle_groups` WRITE;
/*!40000 ALTER TABLE `vehicle_groups` DISABLE KEYS */;
/*!40000 ALTER TABLE `vehicle_groups` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicle_makes`
--

DROP TABLE IF EXISTS `vehicle_makes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_makes` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vehicle_makes_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicle_makes`
--

LOCK TABLES `vehicle_makes` WRITE;
/*!40000 ALTER TABLE `vehicle_makes` DISABLE KEYS */;
/*!40000 ALTER TABLE `vehicle_makes` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicle_models`
--

DROP TABLE IF EXISTS `vehicle_models`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_models` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_make_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vehicle_models_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicle_models`
--

LOCK TABLES `vehicle_models` WRITE;
/*!40000 ALTER TABLE `vehicle_models` DISABLE KEYS */;
/*!40000 ALTER TABLE `vehicle_models` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicle_photos`
--

DROP TABLE IF EXISTS `vehicle_photos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_photos` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `image_key` text COLLATE utf8mb4_unicode_ci,
  `thumbnail_key` text COLLATE utf8mb4_unicode_ci,
  `caption` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vehicle_photos_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicle_photos`
--

LOCK TABLES `vehicle_photos` WRITE;
/*!40000 ALTER TABLE `vehicle_photos` DISABLE KEYS */;
/*!40000 ALTER TABLE `vehicle_photos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicle_renewals`
--

DROP TABLE IF EXISTS `vehicle_renewals`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_renewals` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `due_date` date DEFAULT NULL,
  `comments` text COLLATE utf8mb4_unicode_ci,
  `recurrence_interval` bigint DEFAULT NULL,
  `recurrence_unit` text COLLATE utf8mb4_unicode_ci,
  `notify_before` bigint DEFAULT NULL,
  `notify_before_unit` text COLLATE utf8mb4_unicode_ci,
  `notify_from_date` date DEFAULT NULL,
  `last_completed_date` date DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `renewal_type_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `archived_at` datetime(6) DEFAULT NULL,
  `owner_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vehicle_renewals_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicle_renewals`
--

LOCK TABLES `vehicle_renewals` WRITE;
/*!40000 ALTER TABLE `vehicle_renewals` DISABLE KEYS */;
/*!40000 ALTER TABLE `vehicle_renewals` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicle_specs`
--

DROP TABLE IF EXISTS `vehicle_specs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle_specs` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `engine_manufacturer` text COLLATE utf8mb4_unicode_ci,
  `engine_model` text COLLATE utf8mb4_unicode_ci,
  `engine_serial_number` text COLLATE utf8mb4_unicode_ci,
  `aspiration` text COLLATE utf8mb4_unicode_ci,
  `displacement` decimal(18,4) DEFAULT NULL,
  `cylinders` bigint DEFAULT NULL,
  `cylinder_bore` decimal(18,4) DEFAULT NULL,
  `valves_per_cylinder` bigint DEFAULT NULL,
  `compression_ratio` text COLLATE utf8mb4_unicode_ci,
  `piston_stroke` decimal(18,4) DEFAULT NULL,
  `power` decimal(18,4) DEFAULT NULL,
  `torque` decimal(18,4) DEFAULT NULL,
  `fuel_type` text COLLATE utf8mb4_unicode_ci,
  `fuel_delivery_type` text COLLATE utf8mb4_unicode_ci,
  `engine_configuration` text COLLATE utf8mb4_unicode_ci,
  `valve_train_design` text COLLATE utf8mb4_unicode_ci,
  `cooling_type` text COLLATE utf8mb4_unicode_ci,
  `oil_capacity` decimal(18,4) DEFAULT NULL,
  `oil_specification` text COLLATE utf8mb4_unicode_ci,
  `transmission_manufacturer` text COLLATE utf8mb4_unicode_ci,
  `transmission_model` text COLLATE utf8mb4_unicode_ci,
  `transmission_serial_number` text COLLATE utf8mb4_unicode_ci,
  `transmission_type` text COLLATE utf8mb4_unicode_ci,
  `number_of_gears` bigint DEFAULT NULL,
  `transmission_oil_capacity` decimal(18,4) DEFAULT NULL,
  `transmission_oil_specification` text COLLATE utf8mb4_unicode_ci,
  `drive_type` text COLLATE utf8mb4_unicode_ci,
  `axles` bigint DEFAULT NULL,
  `axle_configuration` text COLLATE utf8mb4_unicode_ci,
  `fuel_consumption_urban` decimal(18,4) DEFAULT NULL,
  `fuel_consumption_extra_urban` decimal(18,4) DEFAULT NULL,
  `fuel_consumption_combined` decimal(18,4) DEFAULT NULL,
  `co2_emission` decimal(18,4) DEFAULT NULL,
  `acceleration_0_to_100` decimal(18,4) DEFAULT NULL,
  `maximum_speed` decimal(18,4) DEFAULT NULL,
  `emission_standard` text COLLATE utf8mb4_unicode_ci,
  `length` decimal(18,4) DEFAULT NULL,
  `width` decimal(18,4) DEFAULT NULL,
  `height` decimal(18,4) DEFAULT NULL,
  `wheelbase` decimal(18,4) DEFAULT NULL,
  `brake_system_type` text COLLATE utf8mb4_unicode_ci,
  `front_brakes` text COLLATE utf8mb4_unicode_ci,
  `rear_brakes` text COLLATE utf8mb4_unicode_ci,
  `assisting_system` text COLLATE utf8mb4_unicode_ci,
  `front_tire_spec` text COLLATE utf8mb4_unicode_ci,
  `rear_tire_spec` text COLLATE utf8mb4_unicode_ci,
  `steering_side` text COLLATE utf8mb4_unicode_ci,
  `steering_type` text COLLATE utf8mb4_unicode_ci,
  `gross_weight` decimal(18,4) DEFAULT NULL,
  `net_weight` decimal(18,4) DEFAULT NULL,
  `max_payload` decimal(18,4) DEFAULT NULL,
  `towing_capacity` decimal(18,4) DEFAULT NULL,
  `fuel_tank_capacity` decimal(18,4) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vehicle_specs_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicle_specs`
--

LOCK TABLES `vehicle_specs` WRITE;
/*!40000 ALTER TABLE `vehicle_specs` DISABLE KEYS */;
/*!40000 ALTER TABLE `vehicle_specs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicles`
--

DROP TABLE IF EXISTS `vehicles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicles` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci,
  `model_code` text COLLATE utf8mb4_unicode_ci,
  `category` text COLLATE utf8mb4_unicode_ci,
  `type` text COLLATE utf8mb4_unicode_ci,
  `body_style` text COLLATE utf8mb4_unicode_ci,
  `status` text COLLATE utf8mb4_unicode_ci,
  `chassis_number` text COLLATE utf8mb4_unicode_ci,
  `license_plate` text COLLATE utf8mb4_unicode_ci,
  `vin` text COLLATE utf8mb4_unicode_ci,
  `year` bigint DEFAULT NULL,
  `color` text COLLATE utf8mb4_unicode_ci,
  `dealer_name` text COLLATE utf8mb4_unicode_ci,
  `base_price` decimal(18,4) DEFAULT NULL,
  `purchase_price` decimal(18,4) DEFAULT NULL,
  `purchase_date` date DEFAULT NULL,
  `mileage` decimal(18,4) DEFAULT NULL,
  `hours` decimal(18,4) DEFAULT NULL,
  `primary_image_key` text COLLATE utf8mb4_unicode_ci,
  `primary_thumbnail_key` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_model_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `vehicle_group_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `owner_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `warranty_provider` text COLLATE utf8mb4_unicode_ci,
  `warranty_expiration_date` date DEFAULT NULL,
  `warranty_notes` text COLLATE utf8mb4_unicode_ci,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vehicles_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicles`
--

LOCK TABLES `vehicles` WRITE;
/*!40000 ALTER TABLE `vehicles` DISABLE KEYS */;
INSERT INTO `vehicles` VALUES ('aaaaaaaa-0001-4000-8000-000000000001','Isuzu NPR','NPR-75','Truck','Light Duty',NULL,'Active',NULL,'KAB-101-A','JALNPR12345678901',2022,NULL,NULL,NULL,NULL,NULL,45200.0000,NULL,NULL,NULL,'2026-12-23 15:50:49.832608','2026-12-23 15:50:49.832608',NULL,NULL,'Demo vehicle',NULL,NULL,NULL,NULL,'11111111-1111-4111-8111-111111111111'),('aaaaaaaa-0002-4000-8000-000000000002','Hino 500','500-2628','Truck','Heavy Duty',NULL,'Maintenance',NULL,'KAB-202-B','JALHNO50098765432',2021,NULL,NULL,NULL,NULL,NULL,91800.0000,NULL,NULL,NULL,'2026-12-23 15:50:49.832608','2026-12-23 15:50:49.832608',NULL,NULL,'In for service',NULL,NULL,NULL,NULL,'11111111-1111-4111-8111-111111111111'),('aaaaaaaa-0003-4000-8000-000000000003','Toyota Hilux','GD6','Pickup','Light Duty',NULL,'Active',NULL,'KAB-303-C','JALHIL30311223344',2023,NULL,NULL,NULL,NULL,NULL,18750.0000,NULL,NULL,NULL,'2026-12-23 15:50:49.832608','2026-12-23 15:50:49.832608',NULL,NULL,NULL,NULL,NULL,NULL,NULL,'11111111-1111-4111-8111-111111111111');
/*!40000 ALTER TABLE `vehicles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vehicles_versions`
--

DROP TABLE IF EXISTS `vehicles_versions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicles_versions` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `version_action_type` text COLLATE utf8mb4_unicode_ci,
  `version_action_name` text COLLATE utf8mb4_unicode_ci,
  `version_source_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `changes` json DEFAULT NULL,
  `version_inserted_at` datetime(6) DEFAULT NULL,
  `version_updated_at` datetime(6) DEFAULT NULL,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vehicles_versions_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vehicles_versions`
--

LOCK TABLES `vehicles_versions` WRITE;
/*!40000 ALTER TABLE `vehicles_versions` DISABLE KEYS */;
/*!40000 ALTER TABLE `vehicles_versions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vendors`
--

DROP TABLE IF EXISTS `vendors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vendors` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `name` text COLLATE utf8mb4_unicode_ci,
  `contact_name` text COLLATE utf8mb4_unicode_ci,
  `email` text COLLATE utf8mb4_unicode_ci,
  `phone` text COLLATE utf8mb4_unicode_ci,
  `website` text COLLATE utf8mb4_unicode_ci,
  `address` text COLLATE utf8mb4_unicode_ci,
  `notes` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `archived_at` datetime(6) DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_vendors_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vendors`
--

LOCK TABLES `vendors` WRITE;
/*!40000 ALTER TABLE `vendors` DISABLE KEYS */;
/*!40000 ALTER TABLE `vendors` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `work_order_documents`
--

DROP TABLE IF EXISTS `work_order_documents`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `work_order_documents` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `filename` text COLLATE utf8mb4_unicode_ci,
  `storage_key` text COLLATE utf8mb4_unicode_ci,
  `content_type` text COLLATE utf8mb4_unicode_ci,
  `byte_size` bigint DEFAULT NULL,
  `caption` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `work_order_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_work_order_documents_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `work_order_documents`
--

LOCK TABLES `work_order_documents` WRITE;
/*!40000 ALTER TABLE `work_order_documents` DISABLE KEYS */;
/*!40000 ALTER TABLE `work_order_documents` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `work_order_photos`
--

DROP TABLE IF EXISTS `work_order_photos`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `work_order_photos` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `image_key` text COLLATE utf8mb4_unicode_ci,
  `thumbnail_key` text COLLATE utf8mb4_unicode_ci,
  `caption` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `work_order_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_work_order_photos_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `work_order_photos`
--

LOCK TABLES `work_order_photos` WRITE;
/*!40000 ALTER TABLE `work_order_photos` DISABLE KEYS */;
/*!40000 ALTER TABLE `work_order_photos` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `work_order_service_task_labor_items`
--

DROP TABLE IF EXISTS `work_order_service_task_labor_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `work_order_service_task_labor_items` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `labor_type` text COLLATE utf8mb4_unicode_ci,
  `description` text COLLATE utf8mb4_unicode_ci,
  `hours` decimal(18,4) DEFAULT NULL,
  `hourly_rate` decimal(18,4) DEFAULT NULL,
  `flat_cost` decimal(18,4) DEFAULT NULL,
  `subtotal` decimal(18,4) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vendor_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `work_order_service_task_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `technician_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_work_order_service_task_labor_items_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `work_order_service_task_labor_items`
--

LOCK TABLES `work_order_service_task_labor_items` WRITE;
/*!40000 ALTER TABLE `work_order_service_task_labor_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `work_order_service_task_labor_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `work_order_service_task_parts`
--

DROP TABLE IF EXISTS `work_order_service_task_parts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `work_order_service_task_parts` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `quantity` decimal(18,4) DEFAULT NULL,
  `unit_cost` decimal(18,4) DEFAULT NULL,
  `subtotal` decimal(18,4) DEFAULT NULL,
  `comments` text COLLATE utf8mb4_unicode_ci,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `work_order_service_task_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `part_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `inventory_location_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `part_name` text COLLATE utf8mb4_unicode_ci,
  `part_number` text COLLATE utf8mb4_unicode_ci,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_work_order_service_task_parts_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `work_order_service_task_parts`
--

LOCK TABLES `work_order_service_task_parts` WRITE;
/*!40000 ALTER TABLE `work_order_service_task_parts` DISABLE KEYS */;
/*!40000 ALTER TABLE `work_order_service_task_parts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `work_order_service_tasks`
--

DROP TABLE IF EXISTS `work_order_service_tasks`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `work_order_service_tasks` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `work_order_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `service_task_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `service_task_name_snapshot` text COLLATE utf8mb4_unicode_ci,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_work_order_service_tasks_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `work_order_service_tasks`
--

LOCK TABLES `work_order_service_tasks` WRITE;
/*!40000 ALTER TABLE `work_order_service_tasks` DISABLE KEYS */;
/*!40000 ALTER TABLE `work_order_service_tasks` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `work_orders`
--

DROP TABLE IF EXISTS `work_orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `work_orders` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `work_order_number` bigint DEFAULT NULL,
  `description` text COLLATE utf8mb4_unicode_ci,
  `comments` text COLLATE utf8mb4_unicode_ci,
  `mileage` decimal(18,4) DEFAULT NULL,
  `hours` decimal(18,4) DEFAULT NULL,
  `repair_category` text COLLATE utf8mb4_unicode_ci,
  `issued_at` datetime(6) DEFAULT NULL,
  `started_at` datetime(6) DEFAULT NULL,
  `completed_at` datetime(6) DEFAULT NULL,
  `inserted_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `status` text COLLATE utf8mb4_unicode_ci,
  `vehicle_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `issued_by_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `assigned_to_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `archived_at` datetime(6) DEFAULT NULL,
  `owner_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_work_orders_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `work_orders`
--

LOCK TABLES `work_orders` WRITE;
/*!40000 ALTER TABLE `work_orders` DISABLE KEYS */;
INSERT INTO `work_orders` VALUES ('cccccccc-0001-4000-8000-000000000001',1,'Brake pad replacement and oil change',NULL,91800.0000,NULL,'Scheduled Service','2026-12-23 15:50:49.833502','2026-12-23 07:58:08.655101',NULL,'2026-12-23 15:50:49.833502','2026-12-23 07:58:08.655619','In Progress','aaaaaaaa-0002-4000-8000-000000000002',NULL,NULL,NULL,NULL,'11111111-1111-4111-8111-111111111111');
/*!40000 ALTER TABLE `work_orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `work_orders_versions`
--

DROP TABLE IF EXISTS `work_orders_versions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `work_orders_versions` (
  `id` char(36) COLLATE utf8mb4_unicode_ci NOT NULL,
  `version_action_type` text COLLATE utf8mb4_unicode_ci,
  `version_action_name` text COLLATE utf8mb4_unicode_ci,
  `version_source_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `changes` json DEFAULT NULL,
  `version_inserted_at` datetime(6) DEFAULT NULL,
  `version_updated_at` datetime(6) DEFAULT NULL,
  `user_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `organization_id` char(36) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_work_orders_versions_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `work_orders_versions`
--

LOCK TABLES `work_orders_versions` WRITE;
/*!40000 ALTER TABLE `work_orders_versions` DISABLE KEYS */;
/*!40000 ALTER TABLE `work_orders_versions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'fleetms'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-25 14:43:50
