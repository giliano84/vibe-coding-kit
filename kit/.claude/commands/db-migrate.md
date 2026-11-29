---
description: Write a Supabase migration with RLS, review it, do not apply it
argument-hint: [what the change is]
disable-model-invocation: true
---
Create a Supabase migration for: $ARGUMENTS

1. Write a new SQL file in `supabase/migrations/` named `<timestamp>_<short_name>.sql`.
2. Every new table must `enable row level security` and include explicit policies.
3. Show me the SQL and explain each policy in plain language.
4. Do NOT apply it. Tell me to run `npx supabase db push` (or apply it on a branch) after I approve.
