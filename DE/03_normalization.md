# Normalization: UNF to 3NF / BCNF

## Example unnormalized record

Imagine storing a problem together with repeated tags, solution text, test cases, and every execution in one row:

| problem title | tags | solutions | test cases | submissions |
| --- | --- | --- | --- | --- |
| Two Sum Variant | Arrays, Hashing | code A; code B | input/output pairs | a growing list of verdicts |

This design stores repeating groups in cells. Updating a tag or a solution could require changing many rows, and a problem with no submissions might be hard to represent. These are update, insertion, and deletion anomalies.

## First Normal Form (1NF)

1NF requires each field to hold one value from its domain and each row to be identifiable. Split repeated tag names, solutions, test cases, and submissions into separate rows/tables rather than comma-separated lists:

- `problems` stores one problem per row.
- `solutions` stores one solution per row.
- `test_cases` stores one case per problem/case number.
- `submissions` stores one execution attempt per row.
- `tags` stores one tag per row.

JSON request/result fields in `submissions` are intentional snapshots, not lists used as relational keys. The high-use verdict/runtime fields are separate typed columns.

## Second Normal Form (2NF)

2NF requires 1NF and no non-key attribute to depend on only part of a composite candidate key.

`test_cases` uses `(problem_id, case_number)` as its composite primary key. `name`, `input`, and `expected` describe that particular case, so they depend on the whole pair. A case number by itself is not globally unique.

`problem_tags` uses `(problem_id, tag_id)` as its composite key. The association timestamp belongs to that exact pair; tag names are stored once in `tags`, not repeated on every relation row.

## Third Normal Form (3NF)

3NF requires 2NF and no non-key attribute to depend transitively on another non-key attribute. For example, the creator's email and handle are not copied into every problem row. `problems.created_by_id` references `users.id`; email/password/role remain in `users`, and display name/handle remain in `profiles`.

Other examples:

- Tag names and descriptions are in `tags`; `problem_tags` stores only the relation and timestamp.
- Solution code is in `solutions`; `submissions` references the solution instead of repeating its name and source in relational columns.
- Problem statement and difficulty are stored once in `problems`.

## Functional dependencies and highest normal form

The principal declared dependencies are:

- `users.id -> email, password_hash, role, created_at`; `email` is also unique.
- `profiles.id -> user_id, display_name, handle, bio, language`; `user_id` and `handle` are unique alternate keys.
- `problems.id -> title, slug, statement, difficulty, created_by_id, created_at`; `slug` is unique.
- `tags.id -> name, description, parent_id, created_at, updated_at`; `name` is unique (and a case-insensitive unique index also prevents case-only duplicates).
- `solutions.id -> problem_id, name, language, code`.
- `(test_cases.problem_id, test_cases.case_number) -> name, input, expected`.
- `submissions.id -> problem_id, solution_id, verdict, runtime_ms, memory_kib, request, result, created_at`.
- `(problem_tags.problem_id, problem_tags.tag_id) -> created_at`.

Under these declared candidate keys, each non-trivial determinant in the normalized relational tables is a candidate key, so the core tables satisfy BCNF (and therefore 3NF). This is a design assessment from the schema constraints, not a claim that every possible business rule is encoded as a database dependency.

## Deliberate semi-structured snapshot

`submissions.request` and `submissions.result` are JSONB because execution payloads can contain fields such as code, stdin, stdout, diagnostics, and metrics. The route also stores frequently queried `verdict`, `runtime_ms`, and `memory_kib` in typed columns. `server/src/routes/execution.routes.js` creates both the typed summary and JSON snapshots in one `submission.create()` call. Submissions are not edited through a general update route, reducing the chance of those copies drifting.

SQLite uses a generic `records.data` JSON text column for local history and workspace payloads. This is deliberately flexible; the allowlisted collection name and record validation are handled in `electron/database/db.js`. Stress runs and counterexamples are saved together in a SQLite transaction.

## Before and after summary

- **Before:** one wide problem record with repeating tag/solution/test/submission arrays would duplicate names and make a single relation update touch large records.
- **After:** stable entities have separate tables and FKs; `problem_tags` handles M:N; typed submission summaries coexist with JSONB execution snapshots for flexible details.

The snapshot payload is the deliberate denormalization. Core identity and relationship data remains normalized in PostgreSQL.
