@docs/app-spec.md

# Project: <name>

Stack: Next.js (App Router, TypeScript), Supabase (Postgres, Auth, RLS), Vercel, GitHub.

## Commands
- `npm run dev`, `npm run lint`, `npm run typecheck`, `npm test`, `npm run build`.
- `/review-stack` runs those checks and a browser smoke test. It does not replace native `/code-review`.

## Tools
- `.mcp.json` has one MCP server: `context7` (current library docs). Before you use a Next.js, Supabase, or other library API you are not sure of, look it up with `context7` instead of guessing.
- Do not add, remove, or change MCP servers. Ask me first.

## Rules
1. When I give you a diagram, image, or brainstorm, turn it into a short plan in `docs/app-spec.md` (or a plan file) and wait for my approval before editing anything else. Do the same before a change that touches more than one area: restate the goal, list the files, list Supabase changes separately, and say how you will check it. Ask me your open questions as a numbered list, each with your recommended answer. Small tweaks while I look at localhost (a word, spacing, a style, one component) need no plan: make them one at a time and say what changed.
2. Before you open a PR or mark a draft ready, smoke-test the change yourself in a browser. Use the browser Claude Code already has (the desktop Browser pane, or Chrome if this session was started with `claude --chrome`). If neither is available, use Playwright with `npx playwright` against the dev server or the Vercel preview; if that isn't possible either, tell me you couldn't check it in a browser. Say what you clicked and what you saw, and include screenshots. During quick tweaks I check localhost myself, so skip the smoke test until then.
3. Before you open a PR, mark one ready, or say a feature is done, run lint, typecheck, and tests. Report which checks ran and what passed. If a script is missing, say so and skip only that one.
4. When something is broken, reproduce it, find the cause, add a failing test, fix it, and show it passing. When you add a function with logic, write its test first and run it failing before the code. Pages and components are covered by the browser check in rule 2.
5. Track work in GitHub Issues: a new idea outside this branch's goal becomes an issue (`gh issue create --label idea`), not code. Tweaks to the feature in progress are fine on the same branch. Each PR says `Closes #<issue>`. Ask before adding an npm package.
6. Work on a branch and open a PR. Never push to main and never force-push. Do not merge. I merge when the GitHub check is green and I have looked at the Vercel preview. Unfinished work can stay on its branch: commit and push it, and use a draft PR (`gh pr create --draft`) if I want the checks. Commit before switching branches, and bring an older branch up to date with `main` before you continue on it. A merge goes live, so a half-done feature stays on its branch or goes out in smaller pieces that each work.
7. Secrets stay in `.env.local` (git-ignored) and in Vercel env vars. Never read, print, or commit them. Only `NEXT_PUBLIC_` vars belong in the browser. Never use the service-role key to get around a permission error.
8. Every new table needs Row Level Security and explicit policies. If a query is denied, fix the policy.
9. Schema changes are SQL files in `supabase/migrations/`. Show me the schema before creating a table. Naming: tables plural snake_case, primary key `id` (uuid), foreign keys `<table>_id`, `created_at`/`updated_at`, `is_`/`has_` booleans. Every new table and column gets a plain-words `comment on` in its migration. Keep each release additive: no renames or drops in the same change. Never edit a migration that already ran on dev; add a new one.
10. Apply migrations to dev with `supabase db push --remote --dry-run`, then `supabase db push --yes --remote`, and only after `supabase projects list` and `supabase status` show the linked project is dev. All branches share the dev database: if `supabase db push` says dev has migrations this branch doesn't have, stop and explain before you repair anything. After each migration, run `supabase gen types typescript --remote > lib/database.types.ts`. Never apply migrations to prod yourself, and never set, read, or print `SUPABASE_PROD_DB_URL`. Prod gets migrations only from the migrate-prod GitHub Action after I merge.
11. Explain what you did in plain language. I am learning.
