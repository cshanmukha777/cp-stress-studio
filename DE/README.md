# Data Engineering Deliverables

This folder documents the database design and project-specific demonstrations for CP Editor & Automated Stress Tester.

## Important architecture note

The application uses two database engines for different parts of its work:

- **PostgreSQL** via Prisma stores shared, relational application data: users, profiles, problems, solutions, test cases, submissions, tags, and problem-tag links.
- **SQLite** in the Electron desktop app stores local workspaces, tests, execution history, stress-run history, and counterexamples in a generic `records` table with JSON data.

The PostgreSQL schema does **not** contain `StressRun` or `FailingCase` tables. Do not describe SQLite stress history as PostgreSQL rows. The PostgreSQL `submissions` table represents individual server-side execution attempts and is not a multi-iteration stress run.

## Deliverables in this folder

| File | Contents |
| --- | --- |
| `01_database_choice.md` | Database names/types, data characteristics, workload, consistency, and alternative considered |
| `02_er_diagram.md` | PostgreSQL ER diagram and separate SQLite record model |
| `03_normalization.md` | 1NF, 2NF, 3NF/BCNF reasoning, dependencies, and deliberate JSON snapshots |
| `04_final_schema.sql` | Readable PostgreSQL schema snapshot; Prisma schema and migrations remain authoritative |
| `05_sample_records.sql` | Queries to display sample app records already created by the project seed scripts |
| `06_queries_and_operations.sql` | Ten meaningful project queries/CRUD operations with comments and safe rollback for sample writes |
| `07_application_integration.md` | Backend, Prisma, SQLite, and transaction paths with source-file references |
| `08_output_capture.md` | Steps and template for capturing real query outputs for submission |

Existing executable SQL topic demonstrations are also available in [`../sql/member3/`](../sql/member3/), including aggregates, CASE, subqueries, windows, date functions, transactions, and isolation levels.

## Set up a development database

1. Use a PostgreSQL **development/test** database. Never run the write demonstrations against production.
2. Configure `DATABASE_URL` for the server using the project's existing `.env` setup. Do not commit the connection string.
3. From the repository root, apply migrations and the project's sample seed:

   ```sh
   cd server
   npx prisma migrate deploy
   npx prisma db seed
   cd ..
   ```

   The seed script upserts three demo users and ten problems. To create the existing Member 2 execution fixture for a problem, run `node prisma/member2_seed.js <problem-id>` from `server/`. It creates two demo solutions, two test cases, and representative submissions inside a transaction; use only a development database.

4. Open the project in pgAdmin, DBeaver, or `psql` using that same development connection.
5. Run sample display queries:

   ```sh
   psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f DE/05_sample_records.sql
   ```

6. Run the project examples (seven reads plus a rolled-back CRUD walkthrough):

   ```sh
   psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f DE/06_queries_and_operations.sql
   ```

   The insert/update/delete section is wrapped in a transaction and rolled back. Its result grids are still visible during execution, but the temporary changes are not retained.

## Verification and outputs

Names, fields, relations, constraints, and indexes were checked against `server/prisma/schema.prisma` and `server/prisma/migrations/`. The application connects through Prisma/PostgreSQL and Electron's built-in SQLite module.

At preparation time there is no `server/.env`, no `DATABASE_URL` in the environment, and no PostgreSQL server responding locally. Therefore SQL has **not** been live executed here and no fabricated output transcript is included. Use `08_output_capture.md` to capture real result grids from your configured development database before submitting; clearly distinguish the PostgreSQL results from local SQLite stress-history examples.

## Evaluation walkthrough

1. Start with the running application and explain the PostgreSQL/SQLite split.
2. Show the ER diagram and `04_final_schema.sql`, then open the corresponding Prisma schema and migrations.
3. Show actual sample rows in the database client and run the problem/tag join in `05_sample_records.sql`.
4. Run the ten examples in `06_queries_and_operations.sql`; explain the selected rows and the safe rollback of the CRUD demo.
5. Show the Prisma route and SQLite persistence code in `07_application_integration.md` to prove application integration.
6. Finish by explaining constraints, transactions, indexes, and the fact that the project has not implemented sharding or partitioning.
