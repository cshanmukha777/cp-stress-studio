# Query Output Capture Sheet

The deliverable asks for executed outputs. The current authoring environment has no `DATABASE_URL`, no `server/.env`, and no local PostgreSQL service responding, so real database result grids could not be captured here. This sheet is intentionally a checklist/template, not fabricated output.

## Capture steps

1. Connect pgAdmin/DBeaver/psql to your project's development database.
2. Apply the migrations and run `npx prisma db seed` from `server/`.
3. Optionally run `node prisma/member2_seed.js <existing-problem-id>` from `server/` to create the existing representative execution fixture. Use a development database only.
4. Run `DE/05_sample_records.sql` and capture its actual result grids.
5. Run `DE/06_queries_and_operations.sql`; capture the query results and command status messages. The last `ROLLBACK` removes the temporary CRUD demo data.
6. Save screenshots/output transcript in this folder, for example `DE/output/queries.png` or `DE/output/psql-transcript.txt`. Check that no credentials or private user data are visible.
7. Record the PostgreSQL version, whether the database was freshly seeded, and the date so outputs can be interpreted.

## Expected behavior (not a live transcript)

| Operation | Expected behavior after base seed / optional execution fixture |
| --- | --- |
| Seeded accounts query | Up to three seeded demo users joined to their profiles; IDs depend on database sequence state. |
| Seeded problems query | The ten seed slugs, if all were inserted; additional app-created rows are excluded by the slug filter. |
| Tag relationship query | One row per stored problem-tag link; may be empty until tags have been attached in the app. |
| Submission query | Saved server submissions only; may be empty until execution or the optional fixture is run. |
| Aggregate queries | One group per problem with submissions (or all problems for the LEFT JOIN query). Exact numbers depend on database contents. |
| EXISTS query | Problems with an actual saved failed/error verdict. Can be empty. |
| Temporary INSERT | Returns a generated slug if the seeded admin exists; otherwise inserts zero rows. |
| Temporary UPDATE | Shows difficulty 900 for the temporary row if the insert succeeded. |
| Temporary DELETE | Returns the temporary row; final rollback restores original database state. |

Fill in this capture record after running the scripts:

```text
Database: [development database name; do not include credentials]
PostgreSQL version: [version]
Seed state: [base seed / base seed + execution fixture / existing app data]
Executed at: [date/time]
Query 1: [row count and screenshot/transcript path]
Query 2: [row count and screenshot/transcript path]
...
Query 11: [command status and screenshot/transcript path]
```
