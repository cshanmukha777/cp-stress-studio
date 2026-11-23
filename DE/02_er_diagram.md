# ER Diagram and Data Model

The PostgreSQL ER diagram below matches `server/prisma/schema.prisma` and its migrations. Crow's-foot symbols show the relationships.

```mermaid
erDiagram
    USER ||--o| PROFILE : has
    USER ||--o{ PROBLEM : creates
    PROBLEM ||--o{ SOLUTION : has
    PROBLEM ||--o{ TEST_CASE : defines
    PROBLEM ||--o{ SUBMISSION : receives
    SOLUTION o|--o{ SUBMISSION : used_by
    PROBLEM ||--o{ PROBLEM_TAG : linked_by
    TAG ||--o{ PROBLEM_TAG : linked_by
    TAG o|--o{ TAG : parent_of

    USER {
        int id PK
        string email UK
        string password_hash
        string role
        timestamp created_at
    }
    PROFILE {
        int id PK
        int user_id FK_UK
        string display_name
        string handle UK
        string bio
        string language
    }
    PROBLEM {
        int id PK
        string title
        string slug UK
        string statement
        int difficulty
        int created_by_id FK
        timestamp created_at
    }
    SOLUTION {
        int id PK
        int problem_id FK
        string name
        string language
        string code
    }
    TEST_CASE {
        int problem_id PK_FK
        int case_number PK
        string name
        string input
        string expected
    }
    SUBMISSION {
        int id PK
        int problem_id FK
        int solution_id FK_NULL
        string verdict
        float runtime_ms
        int memory_kib
        jsonb request
        jsonb result
        timestamp created_at
    }
    TAG {
        int id PK
        string name UK
        string description
        int parent_id FK_NULL
        timestamp created_at
        timestamp updated_at
    }
    PROBLEM_TAG {
        int problem_id PK_FK
        int tag_id PK_FK
        timestamp created_at
    }
```

## Key and relationship notes

- `users.id`, `problems.id`, `solutions.id`, `submissions.id`, `tags.id`, and `profiles.id` are primary keys.
- `profiles.user_id` is both a foreign key and unique, enforcing one profile per user. `profiles.handle`, `users.email`, and `problems.slug` are unique alternate keys.
- `problem_tags` resolves the Problem–Tag M:N relationship with composite primary key `(problem_id, tag_id)`.
- `test_cases` has composite primary key `(problem_id, case_number)`, so case numbers are scoped to a problem.
- `submissions.solution_id` is nullable. Its composite FK `(problem_id, solution_id)` references `(problem_id, id)` in solutions, preventing a submission from selecting a solution belonging to another problem.
- `tags.parent_id` supports a tag hierarchy; deleting a parent sets children to root (`ON DELETE SET NULL`).

## Separate desktop SQLite model

Stress history is not another PostgreSQL entity. Electron's `electron/database/db.js` creates one SQLite `records` table:

| Column | Purpose |
| --- | --- |
| `id` | Text primary key (UUID for new records) |
| `collection` | `workspaces`, `tests`, `history`, or `counterexamples` |
| `workspace_id` | Optional workspace association |
| `name` | Human-readable record name |
| `data` | JSON text payload |
| `created_at`, `updated_at` | ISO timestamp text |

The `history` and `counterexamples` collections connect by `data.stressRunId` JSON field. The application enforces that a failing case belongs to an existing history row and writes the run plus its cases atomically. This is an application-level relation in SQLite, not a PostgreSQL foreign key.
