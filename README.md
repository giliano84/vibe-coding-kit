# Vibe Coding Kit

A project-scoped starter kit, catalog, and test record for teaching vibe coding with [Claude Code](https://docs.anthropic.com/en/docs/claude-code), GitHub, Supabase, and Vercel — including workflow automation for small and mid-size manufacturers.

This repository is a public snapshot of the teaching kit used in class. Everything in the default kit lives in the student repo, so cleanup is deleting files. Nothing is installed user-level or global.

The kit was tested with Claude Code **2.1.332** (native `/ship` needs **2.1.330 or later**).

## What's in this repo

| Path | What it is |
| --- | --- |
| [`kit/`](kit/) | The starter kit you copy into a project (`CLAUDE.md`, `.claude/` settings, hooks, commands, agents). See [`kit/README.md`](kit/README.md) and [`kit/CHANGELOG.md`](kit/CHANGELOG.md). |
| [`catalog/catalog.md`](catalog/catalog.md) | Export of the Claude Code catalog, grouped by status. A spreadsheet version is in [`catalog/catalog.csv`](catalog/catalog.csv). |
| [`catalog/shortlist.md`](catalog/shortlist.md) | Historical Nov 27, 2026 shortlist that started the tests. Later rounds changed some recommendations — use the kit and catalog as the current source of truth. |
| [`results/`](results/) | Cleaned write-ups of the hands-on tests (Rounds 1–5). |

Third-party skills, plugins, and MCP servers are credited by link. This repo does not vendor their code; you install them in a project when you need them.

## Quick start

Copy the kit into a throwaway repo or a new project **after** the app is scaffolded: `create-next-app` refuses a folder that already holds a `CLAUDE.md`. This overwrites any existing `CLAUDE.md`; the kit's version already carries the setup guide's rules (app spec import, Issues, naming, migrations, never touch prod).

```bash
cp -r kit/. .
git config core.hooksPath .githooks   # turns on the versioned pre-push hook (blocks pushes to main)
```

Before students use it:

1. Open `CLAUDE.md` and replace the `<name>` placeholder with the project name.
2. Accept the workspace trust dialog once. Hooks, the statusline, and `permissions.allow` stay inactive until then.
3. Make sure `jq` is installed (`brew install jq`, `winget install jqlang.jq` or `apt-get install jq`). Hook scripts need it. Without it, `guard.sh` blocks every command until it's installed (it fails closed).
4. Put your **prod** Supabase project ref (not secret) in `.claude/prod-ref`. `guard.sh` then blocks any command that names it.
5. Do **not** run Claude Code's `/statusline` command — that writes a script under `~/.claude/`. The kit already ships `kit/.claude/statusline.sh`.
6. Add MCP servers with `claude mcp add --scope project` (the default scope is `local`, which writes to `~/.claude.json`). There is no `.mcp.json` in the kit itself; students add entries for their own projects. See the default kit list below.

Then try the hook mocks from the copied kit:

```bash
bash .claude/hooks/run-mocks.sh
```

The PreToolUse guard is best-effort, not a security boundary. A script that reads `.env` internally is not caught; the explicit Read denies for real env files in `kit/.claude/settings.json` (`.env`, `.env.local`, `.env.*.local`, `.env.production*`, `.env.development`) and `CLAUDE.md` still apply. `.env.example` stays readable.

## Recommended default kit

Ship this to students (copy the kit, then add MCP entries with `--scope project`). Native `/code-review` and `/ship` are the default review and ship path.

1. `CLAUDE.md` (warn that it overwrites; replace `<name>`).
2. `.claude/settings.json` permissions and hooks. The allow list is read-only commands only; pushes to main, `gh pr merge`, `supabase db reset`, force-push and recursive `rm` are denied. Add more allow rules yourself once you're comfortable.
3. `.claude/hooks/guard.sh` (v4) plus `format.sh` and `notify.sh`, `.claude/prod-ref`, and the `.githooks/pre-push` hook.
4. The RLS auditor, plus the other two subagents (`code-reviewer` is an extra teaching pass, not the default review path).
5. Kit `/review-stack` and `/db-migrate`. Planning rules (files, Supabase/RLS, how to verify) live in `CLAUDE.md`. Do not add project commands named `/plan`, `/review`, or `/ship`.
6. Statusline and notifications.
7. Context7 MCP (no login): `claude mcp add --scope project context7 -- npx -y @upstash/context7-mcp`
8. Prettier as a project devDependency, plus the PostToolUse hook already in the kit.
9. `gh` as the GitHub default; optional read-only GitHub MCP with the literal `Bearer ${GITHUB_PAT}` in `.mcp.json` and the PAT only in the shell, never in a file.
10. Supabase MCP (optional, later): `https://mcp.supabase.com/mcp?read_only=true&project_ref=DEV_REF&features=database,docs`. Pin the **dev** project ref **before** the first login; never connect it to prod. The Supabase CLI stays the only write path (migrations, `db push --remote`, type generation, the prod migration Action). Even read-only, `execute_sql` can read every row, which is fine on dev with test users.
11. Vercel MCP at `https://mcp.vercel.com`, with a **read-tool allowlist** (write tools denied). During OAuth, consent the actual class project (or all projects).
12. Playwright MCP: `--isolated --headless`, project scope; gitignore `.playwright-mcp/`.

Install details and optional packs are in [`kit/README.md`](kit/README.md).

## Optional add-ons

Not part of the default kit. If you install them, stay project-scoped (no `-g` or `--global`), and review scripts once.

- **[Superpowers](https://github.com/obra/superpowers)** — the single planning pack (official marketplace, v7.0.2 in testing). Project scope:

  ```bash
  claude plugin marketplace add anthropics/claude-plugins-official --scope project
  claude plugin install superpowers@claude-plugins-official --scope project
  ```

  Teach only `/superpowers:brainstorming` and `/superpowers:writing-plans` first. Skills are namespaced (they do not shadow built-ins). Plugin files still land in `~/.claude/plugins/`. Accounts synced from [claude.ai](https://claude.ai) may already have it.

- **Claude Whiteboards** — mention in class, not in the kit. Native beta since Nov 10, 2026 on [claude.ai](https://claude.ai) / Desktop / Mobile; not available in Claude Code 2.1.332.

- **[UI UX Pro Max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill)** (core skill only). `npx -y ui-ux-pro-max-cli init --ai claude`, then delete `banner-design`, `brand`, `design`, `design-system`, `slides`, and `ui-styling`. The CLI has no single-skill flag. Those extras shadow native `/design` and `/slides`. Leave `.claude/skills/ui-ux-pro-max`.

- **[agent-skills](https://github.com/addyosmani/agent-skills) `code-review-and-quality`**. Native `/code-review` is the default review path. The pack is optional: `npx skills add addyosmani/agent-skills --skill code-review-and-quality -a claude-code -y`.

- **[Graphify](https://github.com/Graphify-Labs/graphify)** (advanced). Only for repos big enough to query; not in the default kit. Install `graphifyy[sql]` in the project's `.venv`, patch hooks to `"$CLAUDE_PROJECT_DIR"/.venv/bin/graphify` and `CLAUDE.md` to `.venv/bin/graphify`, and add a `.graphifyignore`. Re-running `graphify install --project` reverts the path fix. Setup steps are in [`kit/README.md`](kit/README.md).

## Native commands to know (Claude Code 2.1.332)

- `/code-review` — default review (aliases `/review` and `/ship:review`; supports `--fix` and `--comment`)
- `/review` — alias of `/code-review`; do not add a project command with this name
- `/ship` — beta, bundled since Nov 23, 2026, needs v2.1.330+; commits, pushes, opens a PR, reviews, and watches CI. There is no kit `/ship`.
- `/plan` — built-in plan mode; do not add a project command with this name. Stack plan rules live in `CLAUDE.md`.
- `/security-review`, `/simplify`, `/batch`, `/loop`, `/debug`, `/doctor`
- `/ultraplan` was removed in v2.1.222.

## Test results (summary)

Tested on a disposable machine with Claude Code 2.1.332 on Nov 27–28, 2026, America/New_York. All installs were project-scoped. Live `claude -p` runs used Haiku unless noted. Full write-ups are in [`results/`](results/).

- **Round 1 — passed.** `CLAUDE.md`, permissions, the PreToolUse guard (v3 then, 71/71 mocks; now v4, 96/96), slash commands, statusline, and notifications. Nothing leaked to `~`.
- **Round 2 — passed.** Supabase, Context7, Vercel, subagents, Prettier, and `gh` / optional GitHub MCP, including live MCP queries after auth and re-consent.
- **Round 3 — passed.** Playwright and the skill packs passed. Graphify was first partial, then retested **PASS** as an optional advanced extra.
- **Round 4 — complete, not in the kit.** Codex vs Claude as a separate checker on two planted-bug sets. Students only have Claude; the second-checker step is a second Claude session or native `/code-review`.
- **Round 5 — complete.** Superpowers won the planning head-to-head and is the single optional planning pack; planning-with-files is rejected (overlap). Kit commands are now `/review-stack` and `/db-migrate` only. Claude Whiteboards: mention in class, not in the kit. Excalidraw MCP: rejected (connected but rendered nothing in the terminal; use Mermaid).

| Item | Result |
| --- | --- |
| `CLAUDE.md` template | PASS |
| Project permissions | PASS |
| PreToolUse `guard.sh` (v4, 96/96) | PASS |
| Slash commands (`/review-stack`, `/db-migrate`) | PASS (later revision: `/plan-files` removed; rules moved into `CLAUDE.md`) |
| Statusline | PASS |
| Desktop notifications | PASS |
| Supabase MCP (read-only, project-scoped) | PASS |
| Context7 docs MCP | PASS |
| Vercel MCP | PASS |
| Subagents (`code-reviewer`, `test-runner`, `supabase-rls-auditor`) | PASS |
| PostToolUse Prettier hook | PASS |
| `gh` CLI + optional GitHub MCP | PASS |
| Playwright MCP | PASS |
| planning-with-files | PASS in earlier rounds; now rejected (overlaps Superpowers; keep one) |
| UI UX Pro Max | PASS (now optional; core skill only) |
| agent-skills (`code-review-and-quality`) | PASS (now optional; native `/code-review` is the default) |
| Graphify | PASS (now optional; advanced extra for repos big enough to query) |
| Superpowers (obra/superpowers v7.0.2) | PASS (now optional; single planning pack; $0.036 vs $0.046) |
| Claude Whiteboards | Mention in class, not in the kit (not available in Claude Code 2.1.332) |
| Excalidraw MCP | Rejected (connected but rendered nothing in the terminal; use Mermaid) |
| Codex cross-review | Rejected for the kit (students only have Claude; use a second Claude session or native `/code-review`) |

### Cost

All model calls in Rounds 1–3 were short Haiku `--print` sessions. **Total (Rounds 1–3): about $0.14.** Breakdown: Round 1 $0.03; Round 2 early $0.025; Round 2 MCP live tests $0.018; Round 3 plus end-to-end setup $0.052; final pinned Supabase + Vercel re-tests $0.010. No session was over $0.011 except where noted in the test notes. Rounds 4–5 were separate: Round 5 and its follow-up were about $0.10 each (Haiku). Round 4 Claude spend was $0.363, of which Sonnet alone was $0.28; Haiku-only would have been about $0.080.

## Skip, or offer only as an advanced extra

- **planning-with-files** — overlaps Superpowers; keep one planning pack (Superpowers).
- **Excalidraw MCP** — connected but rendered nothing in the terminal. Use Mermaid in markdown instead.
- **Codex cross-review** — not in the kit (students only have Claude). The separate-checker step is a second Claude session or native `/code-review`.
- **taste-skill** if UI UX Pro Max is already in the kit (pick one). This was a kit-default skip, not a quality failure, and it was not re-tested in Round 3.
- **Claude plugins / marketplaces** — even a "project" install drops files in `~/.claude/plugins/`. Superpowers is the exception we still recommend, with that caveat.
- `npx skills add -g` and `uipro init --global` — user-level.
- Any **write-mode Supabase MCP**, even briefly. Create projects in the Supabase dashboard. A write MCP's `apply_migration` changes the database without a migration file in the repo, so the repo and the database drift apart and the next `supabase db push` fails.
- `--permission-mode bypassPermissions` or `dontAsk` without an allowlist.

## Setup gotchas (teach these)

1. **Credentials file is shared.** `~/.claude/.credentials.json` holds both the Claude login and MCP logins. The first MCP OAuth in this test wiped the Claude login; later MCP logins did not. After any MCP login, run `claude auth status` and `claude mcp get`. If Claude is expired, re-login, then confirm MCP is still connected.
2. **Each MCP URL is a separate login.** Changing `features`, `read_only`, or `project_ref` makes the server show "Needs authentication". Pin `project_ref` from day one.
3. **`claude mcp login` times out in about five minutes.** When it exits, the localhost callback port closes and the browser shows a connection error. Leave the process running (for example in tmux) and finish the browser consent promptly. There is no timeout flag.
4. **Use a clean environment.** Inherited `CLAUDE_LOGIN_CODE`, a leftover `HOME`, or `XDG_CONFIG_HOME` can make `claude` or `gh` look logged out.
5. **Vercel consent is scoped to the project you pick.** A token granted for an old or deleted project cannot see a new one until you re-consent and choose the new project (or all projects). The grant is team read/write, so allowlist only read tools.
6. **GitHub MCP needs a PAT in the process only.** `.mcp.json` should keep the literal `Bearer ${GITHUB_PAT}`. Export it in that process, never write it to a file, and unset it afterwards. Also pass `--allowedTools` for the read calls.
7. **`list_projects` is not available** on Supabase with only `features=database,docs`. `list_tables` still needs a project ref. To discover refs, temporarily use `features=account,database,docs` (that requires its own login), then pin and go back to `database,docs`.
8. **`create_project` does not take or return a database password.** Supabase generates it server-side. Reset it in the dashboard if you need it. Do not store a guessed password.
9. **Stay project-scoped.** Always `claude mcp add --scope project`. Plugins still leak into `~/.claude/plugins/` — prefer files and `npx skills add` without `-g`.
10. **Graphify path fix can be overwritten.** After `graphify install --project`, point hooks at `"$CLAUDE_PROJECT_DIR"/.venv/bin/graphify` and `CLAUDE.md` at `.venv/bin/graphify`. Re-running install restores bare `graphify` (exit 127 unless the venv is on `PATH`). Add a `.graphifyignore` for skill packs, `.venv`, `node_modules`, `.next`, `graphify-out`, `.planning`, and `.playwright-mcp`.
11. **Don't use `dontAsk` / `bypassPermissions` as a shortcut.** Context7's first live call was denied under `dontAsk`. Prefer `--allowedTools` / `--disallowedTools`.

## Catalog

The catalog export in [`catalog/catalog.md`](catalog/catalog.md) was taken on Saturday, Nov 28, 2026 (America/New_York): **13 Adopted**, **5 Optional**, **11 To evaluate**, **10 Rejected** (39 rows). No benchmark scores were recorded.

Core kit items are Adopted. Optional: Superpowers (the planning pack), Claude Whiteboards (mention in class, not in the kit), UI UX Pro Max, agent-skills, and Graphify. planning-with-files, Excalidraw MCP, and Codex cross-review are Rejected for the kit; taste-skill remains a kit-default skip.

## Further reading (from an X post, not part of the tested kit)

Use the [Harness Engineering](https://x.com/choopyplug1/status/2088973320964215253) article as a teaching framework — it is outside reading, not something the kit was built on:

- A separate checker — don't let the same agent grade its own work.
- Approval before irreversible actions — pushes, deploys, and database migrations wait for a human; routine file reads and commits can run freely.
- Cost caps — set a token and dollar limit per run, and a retry limit, so a loop can't quietly burn money.
- A constraints file that grows from rejections — keep the lessons where every run loads them, and add one each time a checker rejects something.

In this kit that file is `CLAUDE.md`: Claude Code loads it every session, and a separate file isn't loaded unless you import it. Paste the lines you want into `CLAUDE.md`, or keep them in `CONSTRAINTS.md` and add `@CONSTRAINTS.md` to the top of `CLAUDE.md`:

```markdown
# CONSTRAINTS.md - read before every run
- Never disable a failing test. Stop and ask instead.
- Do not touch files outside the task's stated scope.
- Ask for approval before: git push, deploy, database migration, deleting files.
- Stop after 3 failed retries and explain what you tried.
- Every number you report must link to where it came from.
- When a reviewer rejects your work, add the lesson here.
```

## License

MIT. Copyright 2026 Sebastian Gili. Please confirm this copyright line before you publish the GitHub repo.

The starter kit files in `kit/` are part of this license. Third-party tools you install from their own repositories keep their own licenses (MIT and others, noted in the catalog).
