#!/usr/bin/env python3
"""Migrate FleetMS data from PostgreSQL (schema-per-tenant) to MySQL (row-level tenant).

The old Phoenix/Ash application kept each organization in its own PostgreSQL
schema. The Spring Boot architecture stores all organizations in one MySQL
database and isolates them with `organization_id` on every tenant-scoped table.

Install dependencies:
    pip install psycopg2-binary pymysql

Usage:
    python migrations/pg_to_mysql.py \
        --pg "host=localhost dbname=fleetms user=postgres password=..." \
        --mysql-host 127.0.0.1 --mysql-user root --mysql-password ... --mysql-db fleetms \
        --schema-org-map 'org_schema=kabwe-haulage'

Use --dry-run to print the execution plan without writing any rows.
"""

import argparse
import json
import sys
from decimal import Decimal

GLOBAL_TABLES = {
    "users", "organizations", "user_organizations", "permissions", "tokens",
    "api_keys", "client_profiles", "platform_access_logs", "billing_plans",
}

# Type conversions from PostgreSQL driver values to MySQL-compatible values.
def normalize(value):
    if value is None:
        return None
    if isinstance(value, (dict, list)):
        return json.dumps(value, ensure_ascii=False)
    if isinstance(value, Decimal):
        return float(value)
    if isinstance(value, bytes):
        return value.hex()
    return value


def fetch_columns_pg(cur, schema, table):
    cur.execute(
        "SELECT column_name FROM information_schema.columns "
        "WHERE table_schema = %s AND table_name = %s ORDER BY ordinal_position",
        (schema, table),
    )
    return [r[0] for r in cur.fetchall()]


def fetch_columns_mysql(cur, table):
    cur.execute(
        "SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS "
        "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = %s",
        (table,),
    )
    return {r[0] for r in cur.fetchall()}


def copy_table(pg_cur, mysql_cur, pg_schema, table, org_id=None, dry_run=False, batch_size=500):
    pg_cols = fetch_columns_pg(pg_cur, pg_schema, table)
    if not pg_cols:
        return 0
    mysql_cols = fetch_columns_mysql(mysql_cur, table)
    if not mysql_cols:
        print(f"  SKIP {pg_schema}.{table}: no MySQL table", file=sys.stderr)
        return 0

    cols = [c for c in pg_cols if c in mysql_cols]
    if org_id and "organization_id" in mysql_cols and "organization_id" not in cols:
        cols.append("organization_id")

    quoted = ", ".join(f"`{c}`" for c in cols)
    placeholders = ", ".join(["%s"] * len(cols))
    sql = f"INSERT IGNORE INTO `{table}` ({quoted}) VALUES ({placeholders})"
    pg_cur.execute(f'SELECT {", ".join(pg_cols)} FROM "{pg_schema}"."{table}"')

    copied = 0
    while True:
        rows = pg_cur.fetchmany(batch_size)
        if not rows:
            break
        params = []
        for row in rows:
            values = dict(zip(pg_cols, row))
            params.append(tuple(normalize(values.get(c)) if c != "organization_id" else org_id
                                for c in cols))
        if not dry_run:
            mysql_cur.executemany(sql, params)
        copied += len(params)
    return copied


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pg", required=True, help="psycopg2 connection string")
    parser.add_argument("--mysql-host", default="127.0.0.1")
    parser.add_argument("--mysql-port", type=int, default=3306)
    parser.add_argument("--mysql-user", default="root")
    parser.add_argument("--mysql-password", default="")
    parser.add_argument("--mysql-db", default="fleetms")
    parser.add_argument("--schema-org-map", default="",
                        help="Comma-separated schema=public_id pairs for non-standard tenant schemas")
    parser.add_argument("--batch-size", type=int, default=500)
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    import psycopg2
    import pymysql

    schema_map = dict(item.split("=", 1) for item in args.schema_org_map.split(",") if "=" in item)
    org_ids = {}  # public_id -> organization id

    with psycopg2.connect(args.pg) as pg, pymysql.connect(
        host=args.mysql_host, port=args.mysql_port, user=args.mysql_user,
        password=args.mysql_password, database=args.mysql_db, charset="utf8mb4"
    ) as mysql:
        pg_cur = pg.cursor()
        mysql_cur = mysql.cursor()

        # 1) Global tables from public schema.
        pg_cur.execute("SELECT table_name FROM information_schema.tables "
                       "WHERE table_schema = 'public' AND table_type = 'BASE TABLE'")
        public_tables = [r[0] for r in pg_cur.fetchall()]
        for table in public_tables:
            if table in GLOBAL_TABLES and not table.startswith("flyway"):
                n = copy_table(pg_cur, mysql_cur, "public", table, dry_run=args.dry_run,
                               batch_size=args.batch_size)
                print(f"public.{table}: {n} rows")

        # 2) Remember each organization's public_id -> MySQL id mapping.
        mysql_cur.execute("SELECT id, public_id FROM organizations")
        for org_id, public_id in mysql_cur.fetchall():
            org_ids[public_id] = org_id

        # 3) Per-tenant schemas -> row-level organization_id.
        pg_cur.execute("SELECT schema_name FROM information_schema.schemata "
                       "WHERE schema_name NOT IN ('public', 'information_schema') "
                       "AND schema_name NOT LIKE 'pg_%'")
        schemas = [r[0] for r in pg_cur.fetchall()]
        for schema in schemas:
            public_id = schema_map.get(schema, schema)
            org_id = org_ids.get(public_id)
            if not org_id:
                print(f"  SKIP schema {schema}: no matching organization (public_id={public_id})",
                      file=sys.stderr)
                continue
            pg_cur.execute("SELECT table_name FROM information_schema.tables "
                           "WHERE table_schema = %s AND table_type = 'BASE TABLE'", (schema,))
            tables = [r[0] for r in pg_cur.fetchall()]
            for table in tables:
                if table.startswith("flyway") or table in GLOBAL_TABLES:
                    continue
                n = copy_table(pg_cur, mysql_cur, schema, table, org_id=org_id,
                               dry_run=args.dry_run, batch_size=args.batch_size)
                print(f"{schema}.{table} -> organization_id={org_id}: {n} rows")

        if not args.dry_run:
            mysql.commit()
        print("Migration complete." + (" (dry run)" if args.dry_run else ""))


if __name__ == "__main__":
    main()
