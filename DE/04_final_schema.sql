-- Readable snapshot of the PostgreSQL schema assembled from the Prisma
-- migrations in server/prisma/migrations/. Prisma schema + migrations remain
-- the authoritative application schema. Run only on an empty throwaway DB.

CREATE TABLE public.users (
    id SERIAL PRIMARY KEY,
    email TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL DEFAULT 'student'
        CHECK (role IN ('student', 'admin')),
    created_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE public.profiles (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL UNIQUE,
    display_name TEXT NOT NULL,
    handle TEXT NOT NULL UNIQUE,
    bio TEXT,
    language TEXT NOT NULL DEFAULT 'cpp',
    CONSTRAINT profiles_user_id_fkey
        FOREIGN KEY (user_id) REFERENCES public.users(id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE public.problems (
    id SERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    slug TEXT NOT NULL UNIQUE,
    statement TEXT NOT NULL,
    difficulty INTEGER NOT NULL
        CHECK (difficulty BETWEEN 800 AND 3500),
    created_by_id INTEGER NOT NULL,
    created_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT problems_created_by_id_fkey
        FOREIGN KEY (created_by_id) REFERENCES public.users(id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE public.tags (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    description TEXT,
    parent_id INTEGER,
    created_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT tags_name_check
        CHECK (name = BTRIM(name) AND CHAR_LENGTH(name) BETWEEN 1 AND 50),
    CONSTRAINT tags_description_check
        CHECK (description IS NULL OR CHAR_LENGTH(description) <= 500),
    CONSTRAINT tags_not_own_parent_check
        CHECK (parent_id IS NULL OR parent_id <> id),
    CONSTRAINT tags_parent_id_fkey
        FOREIGN KEY (parent_id) REFERENCES public.tags(id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

CREATE UNIQUE INDEX tags_name_lower_key ON public.tags (LOWER(name));
CREATE INDEX tags_parent_id_idx ON public.tags (parent_id);

CREATE TABLE public.solutions (
    id SERIAL PRIMARY KEY,
    problem_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    language TEXT NOT NULL CHECK (language IN ('cpp', 'python', 'java')),
    code TEXT NOT NULL,
    CONSTRAINT solutions_problem_id_fkey
        FOREIGN KEY (problem_id) REFERENCES public.problems(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT solutions_problem_id_id_key UNIQUE (problem_id, id)
);

CREATE TABLE public.test_cases (
    problem_id INTEGER NOT NULL,
    case_number INTEGER NOT NULL CHECK (case_number > 0),
    name TEXT NOT NULL,
    input TEXT NOT NULL,
    expected TEXT NOT NULL,
    PRIMARY KEY (problem_id, case_number),
    CONSTRAINT test_cases_problem_id_fkey
        FOREIGN KEY (problem_id) REFERENCES public.problems(id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE public.submissions (
    id SERIAL PRIMARY KEY,
    problem_id INTEGER NOT NULL,
    solution_id INTEGER,
    verdict TEXT NOT NULL,
    runtime_ms DOUBLE PRECISION CHECK (runtime_ms >= 0),
    memory_kib INTEGER CHECK (memory_kib >= 0),
    request JSONB NOT NULL,
    result JSONB NOT NULL,
    created_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT submissions_problem_id_fkey
        FOREIGN KEY (problem_id) REFERENCES public.problems(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT submissions_problem_id_solution_id_fkey
        FOREIGN KEY (problem_id, solution_id)
        REFERENCES public.solutions(problem_id, id)
        ON DELETE NO ACTION ON UPDATE CASCADE
);

CREATE TABLE public.problem_tags (
    problem_id INTEGER NOT NULL,
    tag_id INTEGER NOT NULL,
    created_at TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (problem_id, tag_id),
    CONSTRAINT problem_tags_problem_id_fkey
        FOREIGN KEY (problem_id) REFERENCES public.problems(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT problem_tags_tag_id_fkey
        FOREIGN KEY (tag_id) REFERENCES public.tags(id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE INDEX problem_tags_tag_id_created_at_idx
    ON public.problem_tags (tag_id, created_at);
CREATE INDEX submissions_problem_id_created_at_idx
    ON public.submissions (problem_id, created_at);
CREATE INDEX submissions_problem_id_solution_id_idx
    ON public.submissions (problem_id, solution_id);

-- SQLite schema (created by electron/database/db.js), shown as documentation;
-- this is not PostgreSQL syntax and is not executable in this file:
-- records(id TEXT PRIMARY KEY, collection TEXT NOT NULL, workspace_id TEXT,
--   name TEXT NOT NULL, data TEXT NOT NULL, created_at TEXT NOT NULL,
--   updated_at TEXT NOT NULL)
-- indexes: records_collection(collection, updated_at), records_workspace(workspace_id)
