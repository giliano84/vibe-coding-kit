# Graphify retest (item 14d)

**When:** Saturday, Nov 28, 2026, 2:47 PM EST (America/New_York)
**CLI:** Claude Code 2.1.332, Haiku `claude -p`
**Repo:** the Round 3 test repo
**Result:** PASS. **Keep as an optional advanced extra**, not the default kit.

## Fixes (all project-scoped)

- `.graphifyignore` — excludes `.claude/skills/`, agents/hooks/commands, `.venv/`, `node_modules/`, `.next/`, `.vercel/`, `graphify-out/`, `.planning/`, `.playwright-mcp/`, test output, and `TEST-NOTES.md`. Needed because skill packs are git-tracked, so gitignore does not drop them from the graph.
- Hook commands in `.claude/settings.json` now call `"$CLAUDE_PROJECT_DIR"/.venv/bin/graphify hook-guard …` instead of bare `graphify`. Official `graphify install --project` still writes the bare command (by design).
- `CLAUDE.md` Graphify rules now tell the model to run `.venv/bin/graphify query|path|explain|section|update`.
- Installed `graphifyy[sql]` in the project `.venv` only, so `supabase/migrations` is indexed (`tree-sitter-sql` is not a default dependency).

## Rebuild

`./.venv/bin/graphify update . --force` (AST-only, no API). 3,075 nodes → 49 nodes, 2,964 nodes pruned from 151 newly-ignored files. God nodes are now package scripts / project config, not Tailwind/shadcn skill-pack generators. The graph includes `createClient()` and `public.posts`.

## Live test

Clean env, venv **not** on `PATH`, empty MCP config, `--allowedTools Bash,Read,Grep,Glob`. Workspace trust for this repo was set in `~/.claude.json` for the run.

- Cost: **$0.0053** (under the $0.10 cap). A first attempt failed on CLI flag parsing before any model call and was not billed.
- Hooks: `hook-guard search` ran twice and `hook-guard read` ran twice, all status 0, no `command not found`.
- Claude ran `.venv/bin/graphify query` first for `createClient` and the migration, then Read only those two files, and answered correctly: stub `createClient` in `src/app/supabase-client.ts`; `public.posts` with an open `"open posts"` policy and RLS not enabled.
- A user-level Superpowers SessionStart hook (from a parallel test, not disabled) also fired; this run appended a system prompt to ignore it. Plugin state was not changed.

## Native overlap (2.1.332)

No built-in AST knowledge graph. `/init`, auto-memory (`memory_paths.auto`), Explore, LSP, and `anthropic-skills:import-memory` are different. The project skill named `graphify` comes from `graphify install --project`, not from Claude Code.

## Outside the repo

- `~/.claude.json` project trust for the Round 3 test repo
- `~/.claude/projects/-workspace-cc-addons-test-round3/`
- `~/.cache/pip` grew by `tree-sitter-sql`
- No `~/.graphify`, no user-level Graphify install
