-- Eleven project-specific PostgreSQL query/CRUD examples.
-- Run on the development database after `npx prisma db seed`.
-- Queries 1-7 are read-only. Queries 8-11 use a unique temporary problem row
-- inside a transaction and end with ROLLBACK; no sample problem is retained.

-- 1 / SELECT with filtering and sorting: harder problems first.
SELECT id, title, slug, difficulty
FROM public.problems
WHERE difficulty >= 1200
ORDER BY difficulty DESC, title ASC
LIMIT 10;

-- 2 / JOIN: problem author account and profile.
SELECT p.title, p.slug, u.email, pr.handle
FROM public.problems AS p
JOIN public.users AS u ON u.id = p.created_by_id
LEFT JOIN public.profiles AS pr ON pr.user_id = u.id
ORDER BY p.title
LIMIT 20;

-- 3 / JOIN across the M:N Problem-Tag relationship.
SELECT p.title, t.name AS tag
FROM public.problems AS p
JOIN public.problem_tags AS pt ON pt.problem_id = p.id
JOIN public.tags AS t ON t.id = pt.tag_id
ORDER BY p.title, t.name;

-- 4 / JOIN recent execution attempts to their problem and optional solution.
SELECT p.title, s.id AS submission_id, s.verdict, s.runtime_ms,
       sol.name AS solution_name, s.created_at
FROM public.submissions AS s
JOIN public.problems AS p ON p.id = s.problem_id
LEFT JOIN public.solutions AS sol
  ON sol.problem_id = s.problem_id AND sol.id = s.solution_id
ORDER BY s.created_at DESC, s.id DESC
LIMIT 20;

-- 5 / Aggregate functions: attempt count and average measured runtime by problem.
SELECT p.id, p.title, COUNT(s.id) AS submission_count,
       COUNT(s.runtime_ms) AS measured_runtime_count,
       AVG(s.runtime_ms) AS average_runtime_ms,
       MIN(s.runtime_ms) AS fastest_runtime_ms,
       MAX(s.runtime_ms) AS slowest_runtime_ms
FROM public.problems AS p
LEFT JOIN public.submissions AS s ON s.problem_id = p.id
GROUP BY p.id, p.title
ORDER BY submission_count DESC, p.id;

-- 6 / GROUP BY + HAVING: problems with at least two persisted submissions.
SELECT p.title, COUNT(s.id) AS submission_count
FROM public.problems AS p
JOIN public.submissions AS s ON s.problem_id = p.id
GROUP BY p.id, p.title
HAVING COUNT(s.id) >= 2
ORDER BY submission_count DESC, p.title;

-- 7 / EXISTS subquery: problems with a saved wrong-answer or runtime/error verdict.
SELECT p.id, p.title
FROM public.problems AS p
WHERE EXISTS (
    SELECT 1
    FROM public.submissions AS s
    WHERE s.problem_id = p.id
      AND s.verdict IN ('WA', 'TLE', 'RE', 'CE', 'MLE', 'OLE')
)
ORDER BY p.title;

-- CRUD demonstration. Uses a generated slug and the known seed admin account.
-- Temporary helper table records the generated slug between statements.
-- Transaction is intentionally rolled back at the end to leave app data intact.
BEGIN;
CREATE TEMP TABLE de_query_demo_key (slug TEXT PRIMARY KEY) ON COMMIT DROP;

-- 8 / INSERT: add a temporary example problem owned by the seeded admin.
WITH inserted AS (
    INSERT INTO public.problems (title, slug, statement, difficulty, created_by_id)
    SELECT 'DE Query Demo',
           'de-viva-demo-' || txid_current()::text,
           'Temporary row for the DE CRUD walkthrough.',
           800,
           u.id
    FROM public.users AS u
    WHERE u.email = 'admin@cpstudio.dev'
    RETURNING slug
)
INSERT INTO de_query_demo_key (slug)
SELECT slug FROM inserted
RETURNING slug;

-- 9 / SELECT: verify the inserted row (ID is database generated).
SELECT p.id, p.title, p.slug, p.difficulty
FROM public.problems AS p
JOIN de_query_demo_key AS k ON k.slug = p.slug;

-- 10 / UPDATE: change only the temporary demo problem.
UPDATE public.problems AS p
SET difficulty = 900
FROM de_query_demo_key AS k
WHERE p.slug = k.slug
RETURNING p.id, p.title, p.difficulty;

-- 11 / DELETE: remove only the temporary demo problem inside this transaction.
DELETE FROM public.problems AS p
USING de_query_demo_key AS k
WHERE p.slug = k.slug
RETURNING p.id, p.title, p.slug;

-- Undo INSERT, SELECT-visible state, UPDATE, DELETE, and helper table.
ROLLBACK;

-- If the seed admin is missing, INSERT returns zero rows; run the project seed
-- on a development database first. Do not replace this with a production user.
