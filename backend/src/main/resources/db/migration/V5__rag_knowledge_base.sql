CREATE TABLE IF NOT EXISTS `knowledge_bases` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `name` VARCHAR(255) NOT NULL,
  `description` TEXT NULL,
  `embedding_model` VARCHAR(128) NOT NULL,
  `embedding_dimension` INT NOT NULL,
  `chunk_size` INT NOT NULL DEFAULT 800,
  `chunk_overlap` INT NOT NULL DEFAULT 100,
  `status` VARCHAR(32) NOT NULL DEFAULT 'active',
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `archived_at` DATETIME(6) NULL,
  `created_by` CHAR(36) NULL,
  `organization_id` CHAR(36) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_knowledge_bases_org` ON `knowledge_bases` (`organization_id`);

CREATE TABLE IF NOT EXISTS `documents` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `knowledge_base_id` CHAR(36) NOT NULL,
  `file_name` VARCHAR(255) NOT NULL,
  `file_key` VARCHAR(512) NULL,
  `mime_type` VARCHAR(128) NULL,
  `file_size` BIGINT NULL,
  `status` VARCHAR(32) NOT NULL DEFAULT 'pending',
  `error_message` TEXT NULL,
  `chunk_count` INT NOT NULL DEFAULT 0,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `archived_at` DATETIME(6) NULL,
  `uploaded_by` CHAR(36) NULL,
  `organization_id` CHAR(36) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_documents_org_kb` ON `documents` (`organization_id`, `knowledge_base_id`);

CREATE TABLE IF NOT EXISTS `document_chunks` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `document_id` CHAR(36) NOT NULL,
  `knowledge_base_id` CHAR(36) NOT NULL,
  `chunk_index` INT NOT NULL,
  `content` MEDIUMTEXT NOT NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` CHAR(36) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_chunks_org_doc` ON `document_chunks` (`organization_id`, `document_id`);

CREATE TABLE IF NOT EXISTS `qa_sessions` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `knowledge_base_id` CHAR(36) NOT NULL,
  `title` VARCHAR(255) NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `updated_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `archived_at` DATETIME(6) NULL,
  `user_id` CHAR(36) NULL,
  `organization_id` CHAR(36) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_qa_sessions_org_kb` ON `qa_sessions` (`organization_id`, `knowledge_base_id`);

CREATE TABLE IF NOT EXISTS `qa_messages` (
  id CHAR(36) NOT NULL PRIMARY KEY,
  `session_id` CHAR(36) NOT NULL,
  `role` VARCHAR(16) NOT NULL,
  `content` MEDIUMTEXT NOT NULL,
  `citations` JSON NULL,
  `inserted_at` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  `organization_id` CHAR(36) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE INDEX `idx_qa_messages_org_session` ON `qa_messages` (`organization_id`, `session_id`, `inserted_at`);
