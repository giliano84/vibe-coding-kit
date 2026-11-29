# Project: <name>

Stack: Next.js (App Router, TypeScript), Supabase (Postgres, Auth, RLS), Vercel, GitHub.

## Commands
- `npm run dev` start locally, `npm run build` production build, `npm run lint`, `npx tsc --noEmit`
- Database: migrations live in `supabase/migrations/`; never edit the live database by hand.

## Claude Code commands
- Native `/plan` enters plan mode and does not edit files until you approve.
- Native `/code-review` is the default review (alias `/review`). For an extra read-only pass on secrets, RLS, and the Vercel build, use `/review-stack`.
- Native `/ship` (beta, needs Claude Code 2.1.330 or later) can commit, open a GitHub PR, review, and watch CI. Never force-push. After it opens a PR, check the Vercel preview.
- `/db-migrate` writes a Supabase migration with RLS enabled and explicit policies; it does not apply the migration.

## Rules
- Plan first for anything touching more than 2 files. Restate the goal and assumptions, list files to create or change, list Supabase changes (tables, RLS policies, migrations) separately, list how you will verify it (commands to run, pages to click), then wait for my approval before implementing.
- Every new table needs RLS enabled plus explicit policies.
- Secrets only in `.env.local` (git-ignored) and Vercel env vars. Never print, read or commit them.
- Only `NEXT_PUBLIC_` vars are safe for the browser. The Supabase service-role key is server-only.
- Small commits on a branch. Prefer native `/ship` to open a PR, or `gh pr create`; never push to main or force push.
- After UI changes, verify in the browser (Playwright MCP if enabled) before saying it is done.
- Explain what you did in plain language; I am learning.

## Visuals
- For a sketch before coding (architecture, user flow, a retro), use Claude Whiteboards on claude.ai or Claude Desktop, then come back here to build. Whiteboards is not available in the Claude Code terminal.
- For a diagram in the repo, write Mermaid in markdown. Do not add an Excalidraw MCP; it does not render in the terminal.
