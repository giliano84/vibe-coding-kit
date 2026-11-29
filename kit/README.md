# Claude Code starter kit

Project-scoped add-ons for a Next.js + Supabase + Vercel + GitHub teaching stack. Copy this folder into a repo; do not install anything with `-g` or `--global`.

Requires Claude Code **2.1.330 or later** for native `/ship` (this box was tested on **2.1.332**).

## What you get by copying the kit

- `CLAUDE.md` — stack, commands, and rules, matching the Zero to Production setup guide. It starts with `@docs/app-spec.md` (the one-page plan) and overwrites any existing `CLAUDE.md`; copy the kit after scaffolding, and replace the `<name>` placeholder.
- `.claude/settings.json` — a read-only allow list, and deny rules for pushes to main, `gh pr merge`, `supabase db reset`, force-push, recursive `rm` and reading real `.env` files (`.env.example` stays readable). Plus hooks and the status line.
- `.claude/hooks/guard.sh` (v4), `format.sh`, `notify.sh` — best-effort PreToolUse guard, Prettier on edit, desktop/terminal notifications. The guard also blocks pushes to main and any command naming the prod ref, allows `cp .env.example .env.local` and `vercel env pull`, and blocks everything if `jq` is missing.
- `.claude/prod-ref` — put your **prod** Supabase project ref here so the guard blocks commands that name it.
- `.githooks/pre-push` — rejects pushes to main. Turn it on with `git config core.hooksPath .githooks`.
- `.claude/commands/review-stack.md`, `db-migrate.md`
- `.claude/agents/code-reviewer.md`, `test-runner.md`, `supabase-rls-auditor.md`
- `.claude/statusline.sh`

There is **no** kit `/ship` command. A file with that name would not load in an interactive session, because Claude Code reserves `/ship`. There is also no kit `/plan-files` command; the files / Supabase / RLS / verification checklist now lives in `CLAUDE.md`.

## Native commands vs kit commands

| You want | Use |
|---|---|
| Plan mode (no edits until you approve) | Native `/plan` (also Shift+Tab). Needs Claude Code’s built-in plan mode. |
| Default code review | Native `/code-review` (alias `/review`). Optional flags: `--fix`, `--comment`, effort levels, `ultra` for a cloud review. Also useful: native `/security-review` and `/simplify`. |
| Extra read-only pass for secrets, RLS, and the Vercel build | Kit `/review-stack` |
| Commit, open a GitHub PR, review, and watch CI | Native `/ship` (beta, Claude Code **2.1.330+**). Companion: `/steward` to watch without the first review. Never force-push. After the PR opens, check the Vercel preview. |
| Write a Supabase migration with RLS and `comment on` descriptions, and not apply it (applies to dev with `supabase db push --remote` after you approve) | Kit `/db-migrate` |

Do not add a project command named `/plan`, `/review`, or `/ship`. Those names clash with built-ins (`/review` is an alias of `/code-review`; `/ship` is reserved).

The kit’s `code-reviewer` subagent is an optional Must/Should/Nice teaching pass. It is not the default review path.

## Optional skill packs (project-scoped only)

These are **not** part of the default kit. If you install them, review scripts before running them, and never use `-g` or `--global`.

### Superpowers (optional) — the single planning pack

Use this for brainstorming and written plans. Do not install a second planning pack next to it.

Install project-scoped:

```bash
claude plugin marketplace add anthropics/claude-plugins-official --scope project
claude plugin install superpowers@claude-plugins-official --scope project
```

Teach only these two skills first:

- `/superpowers:brainstorming` — clarify the idea and write a design doc
- `/superpowers:writing-plans` — write a step-by-step plan to disk

Leave the rest of the plugin (TDD, worktrees, review, and so on) until students are comfortable with those two.

**Where files land:** the project only records enablement in `.claude/settings.json`. The plugin itself is downloaded to `~/.claude/plugins/` (usually `~/.claude/plugins/cache/`). That is true even with `--scope project`.

Accounts signed into claude.ai may already have `superpowers@synced`. If a project install of the same name is present, it takes precedence. Do not delete the synced copy unless you installed it yourself.

Cleanup:

```bash
claude plugin uninstall superpowers@claude-plugins-official --scope project
# If this project added the marketplace and nothing else needs it:
claude plugin marketplace remove claude-plugins-official
# Optional: remove the cached plugin copy if no other project uses it
rm -rf ~/.claude/plugins/cache/claude-plugins-official/superpowers
```

Also add `docs/superpowers/` and `.superpowers/` to `.gitignore` if you do not want those artifacts committed (or commit the docs and ignore `.superpowers/`).

### UI UX Pro Max (optional)

Install the **main skill only**. The CLI has no single-skill flag, so init, then delete the extras. `design` and `slides` shadow native `/design` and `/slides`.

```bash
npx -y ui-ux-pro-max-cli init --ai claude
rm -rf .claude/skills/banner-design \
       .claude/skills/brand \
       .claude/skills/design \
       .claude/skills/design-system \
       .claude/skills/slides \
       .claude/skills/ui-styling
```

Leave `.claude/skills/ui-ux-pro-max`. Do not run `uipro init --ai claude --global` or `npm install -g ui-ux-pro-max-cli`.

### code-review-and-quality (optional)

Not the default review path. Prefer native `/code-review`. To try the pack:

```bash
npx skills add addyosmani/agent-skills --skill code-review-and-quality -a claude-code -y
```

Skip that repo’s `/plugin install` route (it writes to the user cache).

### Graphify (optional, advanced)

A local AST knowledge graph you can query. It is **not** part of the default kit, and Claude Code 2.1.332 has no built-in equivalent (`/init`, auto-memory, Explore, and LSP are different). Use it when a student repo is large enough that a graph helps; a tiny starter app does not need it.

Install only in the project (no `-g`, no user-level config):

```bash
python3 -m venv .venv
.venv/bin/pip install 'graphifyy[sql]'   # [sql] indexes supabase/migrations
.venv/bin/graphify install --project
```

`graphify install --project` writes bare `graphify` into hook commands and `CLAUDE.md`. That fails unless the venv is on `PATH`. Patch both so they call the project binary:

1. In `.claude/settings.json`, change every Graphify hook command from `graphify hook-guard …` to `"$CLAUDE_PROJECT_DIR"/.venv/bin/graphify hook-guard …` (keep the existing `timeout` of 10). Leave the kit’s `guard.sh` / `format.sh` / `notify.sh` hooks in place.
2. In the Graphify section of `CLAUDE.md`, change `graphify query`, `path`, `explain`, `section`, and `update` to `.venv/bin/graphify …`.
3. Add a root `.graphifyignore` so skill packs and tool output are not indexed. gitignore alone is not enough, because tracked files under `.claude/skills/` still get scanned:

```
# Keep the graph about the student app, not tooling or generated output.
.claude/skills/
.claude/agents/
.claude/hooks/
.claude/commands/
.venv/
node_modules/
.next/
.vercel/
graphify-out/
docs/superpowers/
.superpowers/
.playwright-mcp/
test-results/
playwright-report/
```

4. Rebuild (AST-only, no API key). Use `--force` after adding ignore rules, because the graph will shrink:

```bash
.venv/bin/graphify update . --force
```

Re-running `graphify install --project` restores the bare `graphify` commands; re-apply steps 1–2. Add `.venv/` to `.gitignore`. Committing `graphify-out/` is optional; a later update rewrites `graph.json` in full.

## Visual tools (not in the kit)

- **Claude Whiteboards** (mention only): a shared board on claude.ai or Claude Desktop (paid plans, beta). Sketch architecture, a user flow, or a retro with Claude, then switch to Claude Code to build. It is not available in the Claude Code terminal. Board export is PNG (or ask Claude to turn the board into a doc or deck).
- **Excalidraw:** skipped. The official MCP does not render a diagram in the Claude Code terminal. For a diagram in the repo, write Mermaid in markdown.

## Platform notes

The hooks and status line are bash scripts that need `jq` (`brew install jq`, `winget install jqlang.jq`, or `apt-get install jq`). They haven't been tested on Windows or in Claude Code Desktop yet. The status line is a terminal feature, and `notify.sh` uses `osascript` (macOS) or `notify-send` (Linux), falling back to the terminal bell.

## Hook mocks

From this kit directory:

```bash
bash .claude/hooks/run-mocks.sh
```

The guard is best-effort, not a security boundary. A script file that reads `.env` internally is not caught; the explicit Read denies for real env files in `.claude/settings.json` (`.env`, `.env.local`, `.env.*.local`, `.env.production*`, `.env.development`) and `CLAUDE.md` still apply. `.env.example` stays readable.
