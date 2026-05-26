---
paths:
  - "**/migrations/**"
  - "**/migrate/**"
  - "**/db/migrate/**"
  - "**/alembic/**"
  - "**/alembic/versions/**"
  - "**/prisma/migrations/**"
  - "**/drizzle/**"
  - "**/knex/migrations/**"
  - "**/sequelize/migrations/**"
  - "**/typeorm/migrations/**"
---

# Database Migrations

- **Never modify an existing migration.** Always create a new one. Existing migrations may have already run in production.
- Every migration must be reversible. Implement both `up` and `down` / `upgrade` and `downgrade`.
- Adding a column to a large table: make it nullable first (or provide a server-side default), backfill in a separate step, then add the NOT NULL constraint. Never add a NOT NULL column with a migration-time default to a large table — it locks the table.
- Dropping a column: deploy code that ignores the column first, then drop it in a separate migration.
- Renaming a column or table: add the new name, deploy code that works with both, then drop the old name. Never rename in a single migration with live traffic.
- Index migrations: `CREATE INDEX CONCURRENTLY` (Postgres) to avoid table locks. Not all ORMs support this automatically.
- Never use `CASCADE DELETE` in migrations without an explicit team review — data loss is permanent.
- Run `EXPLAIN ANALYZE` on queries that accompany a new index to verify it's being used.
