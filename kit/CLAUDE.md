@docs/app-spec.md

# Project: <name>

Stack: Next.js (App Router, TypeScript) from the Supabase starter, Supabase (Postgres, Auth, RLS), Vercel, GitHub.

## Commands
- `npm run dev`, `npm run lint`, `npm run typecheck`, `npm test`. Vercel builds every PR, so CI doesn't run `next build`.
- Schema changes are migrations in `supabase/migrations/`, applied to dev with `supabase db push --remote` (dry run first). After each migration run `supabase gen types typescript --remote > lib/database.types.ts`.
- Before I merge, run native `/code-review` on the PR if your version has it.
- `/db-migrate` writes a migration and does not apply it. `/review-stack` is an extra read-only pass on secrets, RLS and the Vercel build.

## Rules
- Plan first for anything touching more than 2 files: restate the goal, list files to change, list Supabase changes separately, say how you'll verify (commands, pages to click), then wait for my approval.
- Never push to main. Work on a branch and open a PR with `gh pr create`. Never merge; I review and merge. Never force-push.
- Track work in GitHub Issues: a new idea becomes an issue (`gh issue create --label idea`), not code. Each PR says `Closes #<issue>`.
- Never run commands against the prod database. Prod gets migrations only from the GitHub Action after a merge.
- Every new table gets Row Level Security with explicit policies. If a query returns nothing or "permission denied", find the missing policy; never use the secret (service role) key to get around it.
- Every new table and column gets a plain-words `comment on` in its migration. Naming: tables plural snake_case, primary key `id` (uuid), foreign keys `<table>_id`, `created_at`/`updated_at`, `is_`/`has_` booleans.
- Show me the schema before creating a table. Ask before adding an npm package. Keep migrations additive.
- Secrets live only in `.env.local` (git-ignored) and Vercel env vars. Never read, print or commit them. Only `NEXT_PUBLIC_` vars reach the browser; never put a secret in one.
- After UI changes, check the page in the browser before saying it's done.
- When a bug teaches something about this project, add one line about it here.
- Explain what you did in plain language; I am learning.
