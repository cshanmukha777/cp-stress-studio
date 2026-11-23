# Database Selection and Justification

## Chosen storage

CP Editor & Automated Stress Tester intentionally uses a hybrid design:

1. **PostgreSQL** is the shared relational database for the Express server. Prisma models map to PostgreSQL tables.
2. **SQLite** is the local database for the Electron desktop editor's workspaces, saved tests, run history, stress history, and counterexamples.

PostgreSQL is relational. Its central entities have stable fields and foreign-key relationships. `request` and `result` in `submissions` are JSONB snapshots, so a few attributes are semi-structured while searchable summary fields stay typed columns. SQLite's `records.data` column stores JSON text for local record payloads.

## Why this fits the project

The server data is highly connected:

- A user has one profile and can create multiple problems.
- A problem has solutions, test cases, and submissions.
- Problems and tags are many-to-many through `problem_tags`.
- A submission may refer to a solution belonging to that same problem.

PostgreSQL foreign keys, unique constraints, check constraints, joins, and transactions fit these requirements. SQLite fits desktop-local history because it is embedded and needs no separate local database server. This separation also means PostgreSQL and SQLite do not share a distributed transaction; each operation is atomic only within its own database.

## Read and write patterns

Common PostgreSQL reads include:

- Search and paginate problems by title, difficulty, or creation time.
- Load a problem with its solutions/test cases and tags.
- List a problem's recent submissions (the current API returns at most 100).
- Aggregate submissions by problem, verdict, date, or runtime for analytics.

Writes include profile/problem/tag updates, problem-tag relation changes, solution/test-case edits, and a submission after execution. The desktop writes one history row and zero or more counterexample rows per stress run.

The committed seed source defines three demo users and ten problems. That is the project's sample data, not a measured production dataset. For a class-project estimate, expect tens of users and possibly thousands of execution records over time; this is a planning estimate, not a benchmark. Stress runs can add many local counterexample records and JSON payloads.

## Consistency and transactions

The relational records need strong consistency: a tag link must not refer to a missing problem or tag, and a submission's solution must belong to the selected problem. PostgreSQL constraints enforce these rules. Multi-row writes use Prisma transactions. SQLite wraps a stress run plus its failing cases in `BEGIN IMMEDIATE` / `COMMIT`, rolling everything back if a record fails to save.

## Alternative considered

MongoDB could store flexible problem and run documents, but for the shared catalog it would move the many-to-many relation, ownership checks, and referential rules into application code. PostgreSQL keeps these relationships explicit and queryable. SQLite is still used for local desktop history, where an embedded file is appropriate. The team has not published a comparative load benchmark; this is a design comparison based on application requirements.

## Scaling limits

There is no sharding or PostgreSQL table partitioning today. At substantially higher traffic, execution CPU/compilation is likely to bottleneck early: the server caps active executions at two per process. The local SQLite history is also not centrally shared across desktop installations. Next steps would be an execution queue/worker pool, query-plan review with `EXPLAIN (ANALYZE, BUFFERS)` on representative development data, connection-pool monitoring, and retention/partitioning evaluation for a large append-only submissions table. Add indexes only when measured query patterns justify their write and storage cost.
