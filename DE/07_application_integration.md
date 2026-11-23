# Database and Application Integration

## PostgreSQL path

The server loads `DATABASE_URL` and constructs a Prisma client in `server/src/db/prisma.js`. `server/prisma/schema.prisma` defines models and maps camelCase properties to snake_case PostgreSQL fields. The SQL migrations under `server/prisma/migrations/` create the actual tables, constraints, and indexes.

Examples of application-to-database operations:

- `server/src/routes/problem.routes.js` filters, sorts, and paginates `problems` with Prisma `findMany` and `count`.
- `server/src/routes/tag.routes.js` creates/updates/deletes tags and reads tag-to-problem relations.
- `server/src/routes/problem-tags.routes.js` creates/reads/deletes `ProblemTag` rows. Replacing a problem's tags uses a Prisma interactive transaction: delete old relations, create the requested relations, then read back the result.
- `server/src/routes/execution.routes.js` runs code, then saves a `Submission` with `problemId`, optional `solutionId`, verdict/runtime/memory, and request/result JSON.
- `server/src/db/member2.js` lists the latest 100 submissions for a problem and wraps related operations in Prisma transactions.

One transaction example is removing a solution: `solutions.remove` in `server/src/db/member2.js` first sets matching submissions' nullable `solutionId` to null, then deletes the solution, in one `$transaction` call. If either step fails, PostgreSQL rolls back both.

## SQLite path

Electron initializes SQLite through Node's `node:sqlite` in `electron/database/db.js`. It creates `records` and the `records_collection` and `records_workspace` indexes. Collection names are allowlisted in code.

`persistStressRun` starts `BEGIN IMMEDIATE`, saves one history record, saves each counterexample linked by `data.stressRunId`, and commits. If any save fails it runs `ROLLBACK`, preventing a partial run/counterexample set. `PRAGMA journal_mode=WAL` and a 5-second busy timeout support local read/write concurrency.

## How to demonstrate integration

1. In the app, open a problem and show an existing solution/test-case or tag relationship.
2. Perform one application write (for example, attach a tag or save a solution) in a development environment.
3. Query `problems`/`problem_tags`/`tags` or `solutions` in pgAdmin and show the persisted row.
4. Execute code and show the new `submissions` row with its problem, verdict, and runtime.
5. Run a stress test in Electron and show History and a counterexample in the app's Records panel. Explain this record is in the local SQLite database, not PostgreSQL.
6. If you can access the SQLite file using an approved SQLite client, inspect its `records` rows. Do not copy private source code or secrets into the recording.

The code examples above are implementation evidence. The recording should show the actual database connected in your environment; do not imply that a query was run if it was not.
