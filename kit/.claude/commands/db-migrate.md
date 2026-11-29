---
description: Database session. Write a Supabase migration with RLS and plain-words comments. Do not apply it.
argument-hint: [what the change is]
disable-model-invocation: true
---
This command is for the database session, not Session 1.

Create a Supabase migration for: $ARGUMENTS

The Supabase CLI must be major version 3 (`npx supabase --version` starts with 3). `supabase db push --remote` uses the linked project.

1. Confirm the linked project is the dev one before you plan any apply step. Run `supabase projects list` and `supabase status`. The linked ref must be the dev project. If it matches the prod ref in `.claude/prod-ref`, stop.
2. Show me the planned tables and columns in plain words first, and wait for my OK.
3. Write a new SQL file in `supabase/migrations/` named `<timestamp>_<short_name>.sql`.
4. Follow the naming rules: tables plural snake_case, primary key `id` (uuid), foreign keys `<table>_id`, `created_at`/`updated_at` timestamps, `is_`/`has_` booleans.
5. Every new table must `enable row level security` and have explicit policies (usually: users read and change only their own rows, checked with `auth.uid()`).
6. Add a `comment on table` / `comment on column` with a plain-words description for every new table and column.
7. Keep it additive: add tables and columns; don't rename or drop in the same change.
8. Show me the SQL and explain each policy in plain language.
9. Do NOT apply it. After I approve, and only if step 1 still shows the dev project, the steps are:
   - `supabase db push --remote --dry-run` (`--remote` is the linked project, which must be dev)
   - `supabase db push --remote`
   - `supabase gen types typescript --remote > lib/database.types.ts`
   Never run these against the prod project. Prod gets migrations only from the GitHub Action after a merge.
