-- FleetMS MySQL schema, generated from the archived Ecto migrations.
-- PostgreSQL schema-per-tenant -> single database with organization_id row filtering.
-- Regenerate: python migrations/generate_mysql_schema.py > backend/src/main/resources/db/migration/V1__init_schema.sql

CREATE TABLE IF NOT EXISTS organizations (
  id CHAR(36) NOT NULL PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  public_id VARCHAR(64) NOT NULL UNIQUE,
  unit_system VARCHAR(32) DEFAULT 'metric',
  currency VARCHAR(8) DEFAULT 'USD',
  timezone VARCHAR(64) DEFAULT 'UTC',
  date_format VARCHAR(32) DEFAULT 'YYYY-MM-DD',
  account_type VARCHAR(32) DEFAULT 'business',
  status VARCHAR(32) DEFAULT 'active',
  suspended_at DATETIME(6) NULL,
  suspension_reason TEXT NULL,
  inserted_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `users` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `email` VARCHAR(255) NOT NULL,
  `hashed_password` TEXT NULL,
  `confirmed_at` DATETIME(6) NULL,
  `is_super_admin` TINYINT(1) NULL,
  `last_organization_id` CHAR(36) NULL,
  `username` TEXT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `tokens` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `jti` TEXT NULL,
  `subject` TEXT NULL,
  `expires_at` DATETIME(6) NULL,
  `purpose` TEXT NULL,
  `extra_data` JSON NULL,
  `created_at` DATETIME(6) NULL,
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `user_organizations` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `organization_id` CHAR(36) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `user_id` CHAR(36) NULL,
  `status` TEXT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_user_organizations_org` ON `user_organizations` (`organization_id`);

CREATE TABLE IF NOT EXISTS `permissions` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` TEXT NULL,
  `label` TEXT NULL,
  `description` TEXT NULL,
  `group` TEXT NULL,
  `resource_module` TEXT NULL,
  `action_name` TEXT NULL,
  `active` TINYINT(1) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `user_profiles` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `first_name` TEXT NULL,
  `last_name` TEXT NULL,
  `other_name` TEXT NULL,
  `phone_number` TEXT NULL,
  `secondary_phone_number` TEXT NULL,
  `date_of_birth` DATE NULL,
  `address` TEXT NULL,
  `city` TEXT NULL,
  `state` TEXT NULL,
  `postal_code` TEXT NULL,
  `profile_photo` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `user_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_user_profiles_org` ON `user_profiles` (`organization_id`);

CREATE TABLE IF NOT EXISTS `invitations` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `email` VARCHAR(255) NOT NULL,
  `role_id` CHAR(36) NULL,
  `status` TEXT NULL,
  `hashed_token` TEXT NULL,
  `expires_at` DATETIME(6) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` CHAR(36) NULL,
  `invited_by_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_invitations_org` ON `invitations` (`organization_id`);

CREATE TABLE IF NOT EXISTS `platform_access_logs` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `admin_user_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_platform_access_logs_org` ON `platform_access_logs` (`organization_id`);

CREATE TABLE IF NOT EXISTS `client_profiles` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `contact_name` TEXT NULL,
  `contact_email` TEXT NULL,
  `contact_phone` TEXT NULL,
  `address` TEXT NULL,
  `reg_number` TEXT NULL,
  `notes` TEXT NULL,
  `status` TEXT NULL,
  `verified_at` DATETIME(6) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` CHAR(36) NULL,
  `verified_by_id` CHAR(36) NULL,
  `owner_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_client_profiles_org` ON `client_profiles` (`organization_id`);

CREATE TABLE IF NOT EXISTS `api_keys` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `api_key_hash` VARBINARY(512) NULL,
  `expires_at` DATETIME(6) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `user_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `billing_subscriptions` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `status` TEXT NULL,
  `quantity` BIGINT NULL,
  `current_period_start` DATETIME(6) NULL,
  `current_period_end` DATETIME(6) NULL,
  `trial_end` DATETIME(6) NULL,
  `started_at` DATETIME(6) NULL,
  `canceled_at` DATETIME(6) NULL,
  `provider` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `plan_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_billing_subscriptions_org` ON `billing_subscriptions` (`organization_id`);

CREATE TABLE IF NOT EXISTS `billing_plans` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `code` TEXT NULL,
  `name` TEXT NULL,
  `description` TEXT NULL,
  `interval` TEXT NULL,
  `interval_count` BIGINT NULL,
  `price` DECIMAL(18,4) NULL,
  `price_per_vehicle` DECIMAL(18,4) NULL,
  `included_vehicles` BIGINT NULL,
  `max_vehicles` BIGINT NULL,
  `trial_days` BIGINT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `billing_payments` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `reference` TEXT NULL,
  `provider` TEXT NULL,
  `method` TEXT NULL,
  `status` TEXT NULL,
  `amount` DECIMAL(18,4) NULL,
  `provider_reference` TEXT NULL,
  `checkout_url` TEXT NULL,
  `instructions` JSON NULL,
  `customer_name` TEXT NULL,
  `customer_email` TEXT NULL,
  `customer_phone` TEXT NULL,
  `failure_reason` TEXT NULL,
  `raw_request` JSON NULL,
  `raw_response` JSON NULL,
  `paid_at` DATETIME(6) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `invoice_id` CHAR(36) NULL,
  `subscription_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_billing_payments_org` ON `billing_payments` (`organization_id`);

CREATE TABLE IF NOT EXISTS `billing_invoices` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `number` TEXT NULL,
  `status` TEXT NULL,
  `currency` TEXT NULL,
  `amount_due` DECIMAL(18,4) NULL,
  `amount_paid` DECIMAL(18,4) NULL,
  `description` TEXT NULL,
  `period_start` DATETIME(6) NULL,
  `period_end` DATETIME(6) NULL,
  `due_date` DATE NULL,
  `issued_at` DATETIME(6) NULL,
  `paid_at` DATETIME(6) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` CHAR(36) NULL,
  `subscription_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_billing_invoices_org` ON `billing_invoices` (`organization_id`);

CREATE TABLE IF NOT EXISTS `user_roles` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `role_id` CHAR(36) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `user_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_user_roles_org` ON `user_roles` (`organization_id`);

CREATE TABLE IF NOT EXISTS `roles` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` TEXT NULL,
  `description` TEXT NULL,
  `is_system` TINYINT(1) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_roles_org` ON `roles` (`organization_id`);

CREATE TABLE IF NOT EXISTS `role_permissions` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `role_id` CHAR(36) NULL,
  `permission_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_role_permissions_org` ON `role_permissions` (`organization_id`);

CREATE TABLE IF NOT EXISTS `vehicles` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` TEXT NULL,
  `model_code` TEXT NULL,
  `category` TEXT NULL,
  `type` TEXT NULL,
  `body_style` TEXT NULL,
  `status` TEXT NULL,
  `chassis_number` TEXT NULL,
  `license_plate` TEXT NULL,
  `vin` TEXT NULL,
  `year` BIGINT NULL,
  `color` TEXT NULL,
  `dealer_name` TEXT NULL,
  `base_price` DECIMAL(18,4) NULL,
  `purchase_price` DECIMAL(18,4) NULL,
  `purchase_date` DATE NULL,
  `mileage` DECIMAL(18,4) NULL,
  `hours` DECIMAL(18,4) NULL,
  `primary_image_key` TEXT NULL,
  `primary_thumbnail_key` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_model_id` CHAR(36) NULL,
  `vehicle_group_id` CHAR(36) NULL,
  `notes` TEXT NULL,
  `owner_id` CHAR(36) NULL,
  `warranty_provider` TEXT NULL,
  `warranty_expiration_date` DATE NULL,
  `warranty_notes` TEXT NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_vehicles_org` ON `vehicles` (`organization_id`);

CREATE TABLE IF NOT EXISTS `vehicle_photos` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `image_key` TEXT NULL,
  `thumbnail_key` TEXT NULL,
  `caption` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_vehicle_photos_org` ON `vehicle_photos` (`organization_id`);

CREATE TABLE IF NOT EXISTS `vehicle_models` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_make_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_vehicle_models_org` ON `vehicle_models` (`organization_id`);

CREATE TABLE IF NOT EXISTS `vehicle_makes` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_vehicle_makes_org` ON `vehicle_makes` (`organization_id`);

CREATE TABLE IF NOT EXISTS `vehicle_groups` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` TEXT NULL,
  `description` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `archived_at` DATETIME(6) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_vehicle_groups_org` ON `vehicle_groups` (`organization_id`);

CREATE TABLE IF NOT EXISTS `vehicle_documents` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `filename` TEXT NULL,
  `storage_key` TEXT NULL,
  `content_type` TEXT NULL,
  `byte_size` BIGINT NULL,
  `caption` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_vehicle_documents_org` ON `vehicle_documents` (`organization_id`);

CREATE TABLE IF NOT EXISTS `vehicle_specs` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `engine_manufacturer` TEXT NULL,
  `engine_model` TEXT NULL,
  `engine_serial_number` TEXT NULL,
  `aspiration` TEXT NULL,
  `displacement` DECIMAL(18,4) NULL,
  `cylinders` BIGINT NULL,
  `cylinder_bore` DECIMAL(18,4) NULL,
  `valves_per_cylinder` BIGINT NULL,
  `compression_ratio` TEXT NULL,
  `piston_stroke` DECIMAL(18,4) NULL,
  `power` DECIMAL(18,4) NULL,
  `torque` DECIMAL(18,4) NULL,
  `fuel_type` TEXT NULL,
  `fuel_delivery_type` TEXT NULL,
  `engine_configuration` TEXT NULL,
  `valve_train_design` TEXT NULL,
  `cooling_type` TEXT NULL,
  `oil_capacity` DECIMAL(18,4) NULL,
  `oil_specification` TEXT NULL,
  `transmission_manufacturer` TEXT NULL,
  `transmission_model` TEXT NULL,
  `transmission_serial_number` TEXT NULL,
  `transmission_type` TEXT NULL,
  `number_of_gears` BIGINT NULL,
  `transmission_oil_capacity` DECIMAL(18,4) NULL,
  `transmission_oil_specification` TEXT NULL,
  `drive_type` TEXT NULL,
  `axles` BIGINT NULL,
  `axle_configuration` TEXT NULL,
  `fuel_consumption_urban` DECIMAL(18,4) NULL,
  `fuel_consumption_extra_urban` DECIMAL(18,4) NULL,
  `fuel_consumption_combined` DECIMAL(18,4) NULL,
  `co2_emission` DECIMAL(18,4) NULL,
  `acceleration_0_to_100` DECIMAL(18,4) NULL,
  `maximum_speed` DECIMAL(18,4) NULL,
  `emission_standard` TEXT NULL,
  `length` DECIMAL(18,4) NULL,
  `width` DECIMAL(18,4) NULL,
  `height` DECIMAL(18,4) NULL,
  `wheelbase` DECIMAL(18,4) NULL,
  `brake_system_type` TEXT NULL,
  `front_brakes` TEXT NULL,
  `rear_brakes` TEXT NULL,
  `assisting_system` TEXT NULL,
  `front_tire_spec` TEXT NULL,
  `rear_tire_spec` TEXT NULL,
  `steering_side` TEXT NULL,
  `steering_type` TEXT NULL,
  `gross_weight` DECIMAL(18,4) NULL,
  `net_weight` DECIMAL(18,4) NULL,
  `max_payload` DECIMAL(18,4) NULL,
  `towing_capacity` DECIMAL(18,4) NULL,
  `fuel_tank_capacity` DECIMAL(18,4) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_vehicle_specs_org` ON `vehicle_specs` (`organization_id`);

CREATE TABLE IF NOT EXISTS `issues` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `issue_number` BIGINT NULL,
  `title` TEXT NULL,
  `description` TEXT NULL,
  `priority` TEXT NULL,
  `reported_at` DATETIME(6) NULL,
  `due_date` DATE NULL,
  `mileage` DECIMAL(18,4) NULL,
  `hours` DECIMAL(18,4) NULL,
  `resolved_at` DATETIME(6) NULL,
  `closed_at` DATETIME(6) NULL,
  `resolve_comments` TEXT NULL,
  `close_comments` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `status` TEXT NULL,
  `vehicle_id` CHAR(36) NULL,
  `reported_by_id` CHAR(36) NULL,
  `assigned_to_id` CHAR(36) NULL,
  `work_order_id` CHAR(36) NULL,
  `archived_at` DATETIME(6) NULL,
  `owner_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_issues_org` ON `issues` (`organization_id`);

CREATE TABLE IF NOT EXISTS `issue_photos` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `image_key` TEXT NULL,
  `thumbnail_key` TEXT NULL,
  `caption` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `issue_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_issue_photos_org` ON `issue_photos` (`organization_id`);

CREATE TABLE IF NOT EXISTS `issue_documents` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `filename` TEXT NULL,
  `storage_key` TEXT NULL,
  `content_type` TEXT NULL,
  `byte_size` BIGINT NULL,
  `caption` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `issue_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_issue_documents_org` ON `issue_documents` (`organization_id`);

CREATE TABLE IF NOT EXISTS `vehicle_assignments` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `start_datetime` DATETIME(6) NULL,
  `end_datetime` DATETIME(6) NULL,
  `start_mileage` DECIMAL(18,4) NULL,
  `end_mileage` DECIMAL(18,4) NULL,
  `comments` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_id` CHAR(36) NULL,
  `assignee_id` CHAR(36) NULL,
  `owner_id` CHAR(36) NULL,
  `driver_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_vehicle_assignments_org` ON `vehicle_assignments` (`organization_id`);

CREATE TABLE IF NOT EXISTS `vehicle_renewals` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `due_date` DATE NULL,
  `comments` TEXT NULL,
  `recurrence_interval` BIGINT NULL,
  `recurrence_unit` TEXT NULL,
  `notify_before` BIGINT NULL,
  `notify_before_unit` TEXT NULL,
  `notify_from_date` DATE NULL,
  `last_completed_date` DATE NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `renewal_type_id` CHAR(36) NULL,
  `vehicle_id` CHAR(36) NULL,
  `archived_at` DATETIME(6) NULL,
  `owner_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_vehicle_renewals_org` ON `vehicle_renewals` (`organization_id`);

CREATE TABLE IF NOT EXISTS `renewal_types` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` TEXT NULL,
  `description` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_renewal_types_org` ON `renewal_types` (`organization_id`);

CREATE TABLE IF NOT EXISTS `notifications` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `type` TEXT NULL,
  `title` TEXT NULL,
  `body` TEXT NULL,
  `path` TEXT NULL,
  `read_at` DATETIME(6) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `recipient_id` CHAR(36) NULL,
  `actor_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_notifications_org` ON `notifications` (`organization_id`);

CREATE TABLE IF NOT EXISTS `fuel_entries` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `odometer` DECIMAL(18,4) NULL,
  `refueled_at` DATETIME(6) NULL,
  `quantity` DECIMAL(18,4) NULL,
  `cost` DECIMAL(18,4) NULL,
  `fuel_type` TEXT NULL,
  `payment_method` TEXT NULL,
  `location` TEXT NULL,
  `notes` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_id` CHAR(36) NULL,
  `refueled_by_id` CHAR(36) NULL,
  `archived_at` DATETIME(6) NULL,
  `owner_id` CHAR(36) NULL,
  `receipt_image_key` TEXT NULL,
  `receipt_thumbnail_key` TEXT NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_fuel_entries_org` ON `fuel_entries` (`organization_id`);

CREATE TABLE IF NOT EXISTS `parts` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `part_number` TEXT NULL,
  `name` TEXT NULL,
  `description` TEXT NULL,
  `oem_part_number` TEXT NULL,
  `unit_cost` DECIMAL(18,4) NULL,
  `unit_measurement` TEXT NULL,
  `manufacturer` TEXT NULL,
  `track_inventory` TINYINT(1) NULL,
  `quantity_threshold` DECIMAL(18,4) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `category_id` CHAR(36) NULL,
  `archived_at` DATETIME(6) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_parts_org` ON `parts` (`organization_id`);

CREATE TABLE IF NOT EXISTS `part_categories` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` TEXT NULL,
  `description` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_part_categories_org` ON `part_categories` (`organization_id`);

CREATE TABLE IF NOT EXISTS `part_stocks` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `quantity` DECIMAL(18,4) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `inventory_location_id` CHAR(36) NULL,
  `part_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_part_stocks_org` ON `part_stocks` (`organization_id`);

CREATE TABLE IF NOT EXISTS `inventory_locations` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` TEXT NULL,
  `description` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `archived_at` DATETIME(6) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_inventory_locations_org` ON `inventory_locations` (`organization_id`);

CREATE TABLE IF NOT EXISTS `service_tasks` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` TEXT NULL,
  `description` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_service_tasks_org` ON `service_tasks` (`organization_id`);

CREATE TABLE IF NOT EXISTS `work_orders` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `work_order_number` BIGINT NULL,
  `description` TEXT NULL,
  `comments` TEXT NULL,
  `mileage` DECIMAL(18,4) NULL,
  `hours` DECIMAL(18,4) NULL,
  `repair_category` TEXT NULL,
  `issued_at` DATETIME(6) NULL,
  `started_at` DATETIME(6) NULL,
  `completed_at` DATETIME(6) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `status` TEXT NULL,
  `vehicle_id` CHAR(36) NULL,
  `issued_by_id` CHAR(36) NULL,
  `assigned_to_id` CHAR(36) NULL,
  `archived_at` DATETIME(6) NULL,
  `owner_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_work_orders_org` ON `work_orders` (`organization_id`);

CREATE TABLE IF NOT EXISTS `work_order_service_tasks` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `work_order_id` CHAR(36) NULL,
  `service_task_id` CHAR(36) NULL,
  `service_task_name_snapshot` TEXT NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_work_order_service_tasks_org` ON `work_order_service_tasks` (`organization_id`);

CREATE TABLE IF NOT EXISTS `work_order_service_task_parts` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `quantity` DECIMAL(18,4) NULL,
  `unit_cost` DECIMAL(18,4) NULL,
  `subtotal` DECIMAL(18,4) NULL,
  `comments` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `work_order_service_task_id` CHAR(36) NULL,
  `part_id` CHAR(36) NULL,
  `inventory_location_id` CHAR(36) NULL,
  `part_name` TEXT NULL,
  `part_number` TEXT NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_work_order_service_task_parts_org` ON `work_order_service_task_parts` (`organization_id`);

CREATE TABLE IF NOT EXISTS `work_order_service_task_labor_items` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `labor_type` TEXT NULL,
  `description` TEXT NULL,
  `hours` DECIMAL(18,4) NULL,
  `hourly_rate` DECIMAL(18,4) NULL,
  `flat_cost` DECIMAL(18,4) NULL,
  `subtotal` DECIMAL(18,4) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vendor_id` CHAR(36) NULL,
  `work_order_service_task_id` CHAR(36) NULL,
  `technician_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_work_order_service_task_labor_items_org` ON `work_order_service_task_labor_items` (`organization_id`);

CREATE TABLE IF NOT EXISTS `vendors` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` TEXT NULL,
  `contact_name` TEXT NULL,
  `email` TEXT NULL,
  `phone` TEXT NULL,
  `website` TEXT NULL,
  `address` TEXT NULL,
  `notes` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `archived_at` DATETIME(6) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_vendors_org` ON `vendors` (`organization_id`);

CREATE TABLE IF NOT EXISTS `service_reminders` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `mileage_interval` DECIMAL(18,4) NULL,
  `time_interval` BIGINT NULL,
  `time_interval_unit` TEXT NULL,
  `mileage_threshold` DECIMAL(18,4) NULL,
  `time_threshold_days` BIGINT NULL,
  `last_completed_mileage` DECIMAL(18,4) NULL,
  `last_completed_date` DATE NULL,
  `next_due_mileage` DECIMAL(18,4) NULL,
  `next_due_date` DATE NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_id` CHAR(36) NULL,
  `service_task_id` CHAR(36) NULL,
  `service_group_schedule_id` CHAR(36) NULL,
  `archived_at` DATETIME(6) NULL,
  `owner_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_service_reminders_org` ON `service_reminders` (`organization_id`);

CREATE TABLE IF NOT EXISTS `service_groups` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` TEXT NULL,
  `description` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_service_groups_org` ON `service_groups` (`organization_id`);

CREATE TABLE IF NOT EXISTS `service_group_vehicles` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `service_group_id` CHAR(36) NULL,
  `vehicle_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_service_group_vehicles_org` ON `service_group_vehicles` (`organization_id`);

CREATE TABLE IF NOT EXISTS `service_group_schedules` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `mileage_interval` DECIMAL(18,4) NULL,
  `time_interval` BIGINT NULL,
  `time_interval_unit` TEXT NULL,
  `mileage_threshold` DECIMAL(18,4) NULL,
  `time_threshold_days` BIGINT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `service_group_id` CHAR(36) NULL,
  `service_task_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_service_group_schedules_org` ON `service_group_schedules` (`organization_id`);

CREATE TABLE IF NOT EXISTS `work_order_documents` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `filename` TEXT NULL,
  `storage_key` TEXT NULL,
  `content_type` TEXT NULL,
  `byte_size` BIGINT NULL,
  `caption` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `work_order_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_work_order_documents_org` ON `work_order_documents` (`organization_id`);

CREATE TABLE IF NOT EXISTS `work_order_photos` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `image_key` TEXT NULL,
  `thumbnail_key` TEXT NULL,
  `caption` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `work_order_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_work_order_photos_org` ON `work_order_photos` (`organization_id`);

CREATE TABLE IF NOT EXISTS `inspection_form_versions` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `version_number` BIGINT NULL,
  `schema` JSON NULL,
  `published_at` DATETIME(6) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `inspection_form_id` CHAR(36) NULL,
  `published_by_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_inspection_form_versions_org` ON `inspection_form_versions` (`organization_id`);

CREATE TABLE IF NOT EXISTS `inspection_forms` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `title` TEXT NULL,
  `description` TEXT NULL,
  `status` TEXT NULL,
  `draft_schema` JSON NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_inspection_forms_org` ON `inspection_forms` (`organization_id`);

CREATE TABLE IF NOT EXISTS `inspections` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `status` TEXT NULL,
  `result` TEXT NULL,
  `submitted_at` DATETIME(6) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `vehicle_id` CHAR(36) NULL,
  `inspection_form_version_id` CHAR(36) NULL,
  `inspection_form_id` CHAR(36) NULL,
  `submitted_by_id` CHAR(36) NULL,
  `workflows_ran_at` DATETIME(6) NULL,
  `archived_at` DATETIME(6) NULL,
  `owner_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_inspections_org` ON `inspections` (`organization_id`);

CREATE TABLE IF NOT EXISTS `inspection_failures` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `item_id` TEXT NULL,
  `item_label` TEXT NULL,
  `value_snapshot` TEXT NULL,
  `comment` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `inspection_id` CHAR(36) NULL,
  `issue_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_inspection_failures_org` ON `inspection_failures` (`organization_id`);

CREATE TABLE IF NOT EXISTS `inspection_assignments` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `due_on` DATE NULL,
  `completed_at` DATETIME(6) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `schedule_id` CHAR(36) NULL,
  `vehicle_id` CHAR(36) NULL,
  `inspection_form_id` CHAR(36) NULL,
  `assigned_to_id` CHAR(36) NULL,
  `inspection_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_inspection_assignments_org` ON `inspection_assignments` (`organization_id`);

CREATE TABLE IF NOT EXISTS `inspection_schedules` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` TEXT NULL,
  `interval_days` BIGINT NULL,
  `start_date` DATE NULL,
  `active` TINYINT(1) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `inspection_form_id` CHAR(36) NULL,
  `vehicle_id` CHAR(36) NULL,
  `assigned_to_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_inspection_schedules_org` ON `inspection_schedules` (`organization_id`);

CREATE TABLE IF NOT EXISTS `comments` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `body` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `author_id` CHAR(36) NULL,
  `issue_id` CHAR(36) NULL,
  `work_order_id` CHAR(36) NULL,
  `vehicle_id` CHAR(36) NULL,
  `inspection_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_comments_org` ON `comments` (`organization_id`);

CREATE TABLE IF NOT EXISTS `issues_versions` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `version_action_type` TEXT NULL,
  `version_action_name` TEXT NULL,
  `version_source_id` CHAR(36) NULL,
  `changes` JSON NULL,
  `version_inserted_at` DATETIME(6) NULL,
  `version_updated_at` DATETIME(6) NULL,
  `user_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_issues_versions_org` ON `issues_versions` (`organization_id`);

CREATE TABLE IF NOT EXISTS `work_orders_versions` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `version_action_type` TEXT NULL,
  `version_action_name` TEXT NULL,
  `version_source_id` CHAR(36) NULL,
  `changes` JSON NULL,
  `version_inserted_at` DATETIME(6) NULL,
  `version_updated_at` DATETIME(6) NULL,
  `user_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_work_orders_versions_org` ON `work_orders_versions` (`organization_id`);

CREATE TABLE IF NOT EXISTS `vehicle_assignments_versions` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `version_action_type` TEXT NULL,
  `version_action_name` TEXT NULL,
  `version_source_id` CHAR(36) NULL,
  `changes` JSON NULL,
  `version_inserted_at` DATETIME(6) NULL,
  `version_updated_at` DATETIME(6) NULL,
  `user_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_vehicle_assignments_versions_org` ON `vehicle_assignments_versions` (`organization_id`);

CREATE TABLE IF NOT EXISTS `vehicles_versions` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `version_action_type` TEXT NULL,
  `version_action_name` TEXT NULL,
  `version_source_id` CHAR(36) NULL,
  `changes` JSON NULL,
  `version_inserted_at` DATETIME(6) NULL,
  `version_updated_at` DATETIME(6) NULL,
  `user_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_vehicles_versions_org` ON `vehicles_versions` (`organization_id`);

CREATE TABLE IF NOT EXISTS `taggings` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `tag_id` CHAR(36) NULL,
  `issue_id` CHAR(36) NULL,
  `work_order_id` CHAR(36) NULL,
  `vehicle_id` CHAR(36) NULL,
  `part_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_taggings_org` ON `taggings` (`organization_id`);

CREATE TABLE IF NOT EXISTS `tags` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` VARCHAR(255) NULL,
  `color` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_tags_org` ON `tags` (`organization_id`);

CREATE TABLE IF NOT EXISTS `issue_watchers` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `issue_id` CHAR(36) NULL,
  `user_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_issue_watchers_org` ON `issue_watchers` (`organization_id`);

CREATE TABLE IF NOT EXISTS `expenses` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `expense_date` DATE NULL,
  `category` TEXT NULL,
  `amount` DECIMAL(18,4) NULL,
  `description` TEXT NULL,
  `odometer` DECIMAL(18,4) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `archived_at` DATETIME(6) NULL,
  `owner_id` CHAR(36) NULL,
  `vehicle_id` CHAR(36) NULL,
  `vendor_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_expenses_org` ON `expenses` (`organization_id`);

CREATE TABLE IF NOT EXISTS `drivers` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `first_name` TEXT NULL,
  `last_name` TEXT NULL,
  `status` TEXT NULL,
  `phone` TEXT NULL,
  `email` TEXT NULL,
  `license_number` TEXT NULL,
  `license_class` TEXT NULL,
  `license_expiry` DATE NULL,
  `notes` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `archived_at` DATETIME(6) NULL,
  `owner_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_drivers_org` ON `drivers` (`organization_id`);

CREATE TABLE IF NOT EXISTS `contacts` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` TEXT NULL,
  `company` TEXT NULL,
  `title` TEXT NULL,
  `contact_type` TEXT NULL,
  `phone` TEXT NULL,
  `email` TEXT NULL,
  `notes` TEXT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `archived_at` DATETIME(6) NULL,
  `owner_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_contacts_org` ON `contacts` (`organization_id`);

CREATE TABLE IF NOT EXISTS `notification_preferences` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `issues` TINYINT(1) NULL,
  `comments` TINYINT(1) NULL,
  `inspections` TINYINT(1) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `user_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_notification_preferences_org` ON `notification_preferences` (`organization_id`);

CREATE UNIQUE INDEX `idx_users_email` ON `users` (`email`);
CREATE UNIQUE INDEX `idx_organizations_public_id` ON `organizations` (`public_id`);
CREATE INDEX `idx_api_keys_hash` ON `api_keys` (`api_key_hash`);
CREATE INDEX `idx_notifications_recipient` ON `notifications` (`recipient_id`, `read_at`);
