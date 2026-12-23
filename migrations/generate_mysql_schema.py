#!/usr/bin/env python3
"""Regenerate the MySQL DDL from the original Elixir/Ecto migrations.

The original Elixir implementation has been removed from this repository; this
script is kept for reference only. To re-run it, check out the original Elixir
repository and point `LEGACY_ROOT` at it (the directory containing
`priv/repo/migrations` and `priv/repo/tenant_migrations`).

The original application used PostgreSQL schema-per-tenant multitenancy. The
Spring Boot architecture uses a single MySQL database with row-level tenant
isolation (`organization_id` on every tenant-scoped table).

Usage:
    LEGACY_ROOT=/path/to/elixir-repo python migrations/generate_mysql_schema.py \
        > backend/src/main/resources/db/migration/V1__init_schema.sql
"""

import glob
import os
import re
import sys
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEGACY_ROOT = os.environ.get("LEGACY_ROOT", os.path.join(ROOT, "legacy"))
MIGRATIONS = sorted(
    glob.glob(os.path.join(LEGACY_ROOT, "priv/repo/migrations/*.exs"))
    + glob.glob(os.path.join(LEGACY_ROOT, "priv/repo/tenant_migrations/*.exs"))
)

# Tables that are global (platform-wide) rather than per-organization.
GLOBAL_TABLES = {
    "users",
    "organizations",
    "user_organizations",
    "permissions",
    "tokens",
    "api_keys",
    "client_profiles",
    "platform_access_logs",
    "fun_with_flags_toggles",
    "billing_plans",
    "oban_jobs",
}

TYPE_MAP = {
    "uuid": "CHAR(36)",
    "text": "TEXT",
    "string": "VARCHAR(255)",
    "citext": "VARCHAR(255)",
    "integer": "INT",
    "bigint": "BIGINT",
    "bigserial": "BIGINT AUTO_INCREMENT",
    "decimal": "DECIMAL(18,4)",
    "float": "DOUBLE",
    "boolean": "TINYINT(1)",
    "date": "DATE",
    "utc_datetime": "DATETIME(6)",
    "utc_datetime_usec": "DATETIME(6)",
    "naive_datetime": "DATETIME(6)",
    "money_with_currency": "DECIMAL(18,4)",
    "map": "JSON",
    "binary": "VARBINARY(512)",
    "array": "JSON",
}


def parse_schema():
    schema = defaultdict(dict)
    table_order = []
    def collect_columns(body, table):
        # Single-line typed columns: add :name, :type, ...
        for col in re.finditer(r"^\s*add :(\w+),\s*:(\w+)", body, re.M):
            schema[table][col.group(1)] = col.group(2)
        # Multi-line foreign keys: add :foo_id,\n     references(:foos, ...)
        for col in re.finditer(r"^\s*add :(\w+),\s*\n\s*references\(", body, re.M):
            schema[table][col.group(1)] = "uuid"

    for path in MIGRATIONS:
        source = open(path, encoding="utf-8").read()
        up = source.split("def up do")[-1].split("def down do")[0]
        pattern = re.compile(
            r"create table\(:(\w+)([^\n]*)\n(.*?)(?=^\s*end\s*$)", re.S | re.M
        )
        for match in pattern.finditer(up):
            table = match.group(1)
            if table not in schema:
                table_order.append(table)
            collect_columns(match.group(3), table)
        pattern = re.compile(
            r"alter table\(:(\w+)([^\n]*)\n(.*?)(?=^\s*end\s*$)", re.S | re.M
        )
        for match in pattern.finditer(up):
            table = match.group(1)
            if table not in schema:
                table_order.append(table)
            collect_columns(match.group(3), table)
            for col in re.finditer(r"^\s*remove :(\w+)", match.group(3), re.M):
                schema[table].pop(col.group(1), None)
    return schema, table_order


def mysql_type(ecto_type):
    return TYPE_MAP.get(ecto_type, "VARCHAR(255)")


def main():
    if not MIGRATIONS:
        sys.stderr.write(
            "No Ecto migration files found. Set LEGACY_ROOT to the original Elixir "
            "repository checkout (expected priv/repo/migrations/*.exs).\n"
        )
        sys.exit(1)
    schema, order = parse_schema()
    out = [
        "-- FleetMS MySQL schema, generated from the archived Ecto migrations.",
        "-- PostgreSQL schema-per-tenant -> single database with organization_id row filtering.",
        "-- Regenerate: python migrations/generate_mysql_schema.py > "
        "backend/src/main/resources/db/migration/V1__init_schema.sql",
        "",
        "CREATE TABLE IF NOT EXISTS organizations (",
        "  id CHAR(36) NOT NULL PRIMARY KEY,",
        "  name VARCHAR(255) NOT NULL,",
        "  public_id VARCHAR(64) NOT NULL UNIQUE,",
        "  unit_system VARCHAR(32) DEFAULT 'metric',",
        "  currency VARCHAR(8) DEFAULT 'USD',",
        "  timezone VARCHAR(64) DEFAULT 'UTC',",
        "  date_format VARCHAR(32) DEFAULT 'YYYY-MM-DD',",
        "  account_type VARCHAR(32) DEFAULT 'business',",
        "  status VARCHAR(32) DEFAULT 'active',",
        "  suspended_at DATETIME(6) NULL,",
        "  suspension_reason TEXT NULL,",
        "  inserted_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),",
        "  updated_at DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6) ON UPDATE CURRENT_TIMESTAMP(6)",
        ") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;",
        "",
    ]
    # organizations is already emitted above with the final column set.
    for table in order:
        if table == "organizations" or table in ("oban_jobs", "fun_with_flags_toggles"):
            continue
        cols = dict(schema[table])
        lines = []
        pk = cols.pop("id", "uuid")
        if pk == "bigserial":
            lines.append("  id BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY")
        else:
            lines.append("  id CHAR(36) NOT NULL PRIMARY KEY")
        if table not in GLOBAL_TABLES and "organization_id" not in cols:
            cols["organization_id"] = "uuid"
        for name, kind in cols.items():
            sql_type = mysql_type(kind)
            if name in ("inserted_at", "updated_at"):
                lines.append(f"  `{name}` DATETIME(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)")
            elif name == "email" and table in ("users", "invitations"):
                lines.append(f"  `{name}` VARCHAR(255) NOT NULL")
            else:
                lines.append(f"  `{name}` {sql_type} NULL")
        out.append(f"CREATE TABLE IF NOT EXISTS `{table}` (")
        out.append(",\n".join(lines))
        out.append(") ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;")
        out.append("")
        if table not in GLOBAL_TABLES or "organization_id" in schema[table]:
            out.append(
                f"CREATE INDEX `idx_{table}_org` ON `{table}` (`organization_id`);"
            )
            out.append("")
    out.append(
        "CREATE UNIQUE INDEX `idx_users_email` ON `users` (`email`);\n"
        "CREATE UNIQUE INDEX `idx_organizations_public_id` ON `organizations` (`public_id`);\n"
        "CREATE INDEX `idx_api_keys_hash` ON `api_keys` (`api_key_hash`);\n"
        "CREATE INDEX `idx_notifications_recipient` ON `notifications` (`recipient_id`, `read_at`);\n"
    )
    sys.stdout.write("\n".join(out))


if __name__ == "__main__":
    main()
