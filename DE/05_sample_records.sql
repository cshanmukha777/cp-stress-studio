-- Read-only sample-data display queries for the existing project seed data.
-- server/prisma/seed.js defines three @cpstudio.dev demo users and ten problems.
-- server/prisma/member2_seed.js can add execution fixtures to an existing
-- problem. These queries do not insert or alter records.

-- 1. Seeded accounts and their 1:1 profiles. Do not select password_hash.
SELECT u.id, u.email, u.role, p.display_name, p.handle
FROM public.users AS u
JOIN public.profiles AS p ON p.user_id = u.id
WHERE u.email IN (
    'admin@cpstudio.dev',
    'akriti@cpstudio.dev',
    'demo@cpstudio.dev'
)
ORDER BY u.id;

-- 2. The ten problems in the base Prisma seed. IDs depend on the database.
SELECT id, title, slug, difficulty, created_by_id, created_at
FROM public.problems
WHERE slug IN (
    'two-sum-variant', 'sort-the-array', 'max-subarray', 'prefix-sums',
    'binary-search-basics', 'shortest-path', 'connected-components',
    'knapsack', 'lis', 'segment-tree-queries'
)
ORDER BY slug;

-- 3. Tags attached to seeded/app-created problems. Empty is valid if no tags
-- have been created in this database yet.
SELECT p.title, t.name AS tag, t.parent_id
FROM public.problems AS p
JOIN public.problem_tags AS pt ON pt.problem_id = p.id
JOIN public.tags AS t ON t.id = pt.tag_id
ORDER BY p.title, t.name;

-- 4. Real server-side submissions, if any, with their related problem and
-- optional solution. The Member 2 fixture is created by its existing seeder.
SELECT p.title, s.id AS submission_id, sol.name AS solution_name,
       s.verdict, s.runtime_ms, s.memory_kib, s.created_at
FROM public.submissions AS s
JOIN public.problems AS p ON p.id = s.problem_id
LEFT JOIN public.solutions AS sol
  ON sol.problem_id = s.problem_id AND sol.id = s.solution_id
ORDER BY s.created_at DESC, s.id DESC
LIMIT 20;

-- Expected base-seed data: up to three listed demo accounts/profiles and the
-- ten listed seeded problem slugs. Existing databases may contain additional
-- app-created rows. No exact output is asserted because database IDs and
-- execution/tag rows vary per installation.
