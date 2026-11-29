---
description: Write a Supabase migration with RLS and plain-words comments, show it, do not apply it
argument-hint: [what the change is]
disable-model-invocation: true
---
Create a Supabase migration for: $ARGUMENTS

1. Show me the planned tables and columns in plain words first, and wait for my OK.
2. Write a new SQL file in `supabase/migrations/` named `<timestamp>_<short_name>.sql`.
3. Follow the naming rules in CLAUDE.md: tables plural snake_case, primary key `id` (uuid), foreign keys `<table>_id`, `created_at`/`updated_at` timestamps, `is_`/`has_` booleans.
4. Every new table must `enable row level security` and have explicit policies (usually: users read and change only their own rows, checked with `auth.uid()`).
5. Add a `comment on table` / `comment on column` with a plain-words description for every new table and column.
6. Keep it additive: add tables and columns; don't rename or drop in the same change.
7. Show me the SQL and explain each policy in plain language.
8. Do NOT apply it. After I approve, the steps are:
   - `supabase db push --remote --dry-run` (`--remote` is the linked project, which is dev)
   - `supabase db push --remote`
   - `supabase gen types typescript --remote > lib/database.types.ts`
   Never run these against the prod project. Prod gets migrations only from the GitHub Action after a merge.
