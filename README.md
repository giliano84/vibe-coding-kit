# Vibe Coding Kit

A project-scoped starter kit, catalog, and test record for building your own app with [Claude Code](https://docs.anthropic.com/en/docs/claude-code), GitHub, Supabase, and Vercel — including workflow automation for small and mid-size manufacturers.

This repository is a public snapshot of the kit. Everything in the default kit lives in your project's repo, so cleanup is deleting files. Nothing is installed user-level or global.

The everyday loop is six steps: [CHEATSHEET.md](CHEATSHEET.md). You don't write the code. You hand Claude a diagram or a brainstorm, approve the plan, let Claude build and try it, then merge when the GitHub check is green.

The kit was tested with Claude Code **2.1.332** (native `/ship` needs **2.1.330 or later**. The guard's fail-closed `"onFailure": "block"` needs **2.1.295 or later**).

## What's in this repo

| Path | What it is |
| --- | --- |
| [CHEATSHEET.md](CHEATSHEET.md) | The everyday loop: six steps, one page. |
| [`kit/`](kit/) | The starter kit you copy into a project. Setup is in [`kit/README.md`](kit/README.md). |
| [`instructor/`](instructor/) | Mock suite, kit changelog, and optional packs. Not copied into your project. |
| [`catalog/catalog.md`](catalog/catalog.md) | Export of the Claude Code catalog, grouped by status. A spreadsheet version is in [`catalog/catalog.csv`](catalog/catalog.csv). |
| [`catalog/shortlist.md`](catalog/shortlist.md) | Historical Nov 27, 2026 shortlist that started the tests. Later rounds changed some recommendations — use the kit and catalog as the current source of truth. |
| [`results/`](results/) | Cleaned write-ups of the hands-on tests (Rounds 1–5). |

Third-party skills, plugins, and MCP servers are credited by link. This repo does not vendor their code; you install them in a project when you need them.

## Quick start

Read [CHEATSHEET.md](CHEATSHEET.md) first. Step 4 of the setup guide has Claude copy the kit for you. By hand, copy it **after** the app is scaffolded: `create-next-app` refuses a folder that already holds a `CLAUDE.md`. This overwrites any existing `CLAUDE.md`. Leave out the kit's `README.md`, `docs/app-spec.md` (unless you have no plan yet) and `.github/` (the guide adds the workflows in Steps 6 and 7). Full setup is in [`kit/README.md`](kit/README.md). The short version, from your project folder:

```bash
git clone --depth 1 https://github.com/giliano84/vibe-coding-kit ../vibe-coding-kit-tmp
cp -r ../vibe-coding-kit-tmp/kit/.claude ../vibe-coding-kit-tmp/kit/.githooks ../vibe-coding-kit-tmp/kit/.mcp.json ../vibe-coding-kit-tmp/kit/CLAUDE.md .
git config core.hooksPath .githooks
```

1. Replace `<name>` in `CLAUDE.md` (and in `docs/app-spec.md` if you copied the template).
2. Accept the workspace trust dialog once, then approve the Context7 MCP server in `.mcp.json`.
3. Install `jq`. Without it, the guard blocks every command.
4. Turn on **GitHub branch protection** for `main` and require the **`ci`** and **`db-check`** checks from `kit/.github/workflows/ci.yml`. GitHub enforces it for free only on a **public** repo. On a private repo (the guide's default) the Free plan doesn't enforce it. The guard and the pre-push hook are a speed bump, not a lock.
5. Use the Supabase CLI from Step 2 of the setup guide. The workflows pin version `3.4.0`; set that pin to the version `supabase --version` prints, and never use `latest`.
6. Put the prod Supabase ref in `.claude/prod-ref`. Dev migrations use `supabase db push --remote` (dry run first) only when `supabase projects list` and `supabase status` show the linked project is dev. Prod migrations run from `migrate-prod.yml` after a merge. Before merging that workflow, you set the secret in your own terminal (`gh secret set SUPABASE_PROD_DB_URL`). Claude never sets or sees it. Details are in [`kit/README.md`](kit/README.md).
7. For planning, use `/model fable` and then `/effort high` (or `/effort xhigh`). Switch back with `/model` before the build. Details and the gateway form `/model claude-fable-5-2` are in [`kit/README.md`](kit/README.md).

The default kit adds one pinned, project-scoped MCP server with no login: Context7 (library docs). Playwright MCP is optional. Supabase MCP is optional, later, read-only, and pinned to the dev project. Vercel MCP is not part of the kit.

To check the guard, run the mock suite from this repo, not from your project:

```bash
bash instructor/run-mocks.sh
```

## Recommended default kit

This is what you copy into your project. Its only MCP server is Context7, in `.mcp.json`. Native `/code-review` remains available. Your day-to-day path is the cheat sheet, not a pile of commands.

1. `CLAUDE.md` (it overwrites; replace `<name>`), plus the `docs/app-spec.md` template if you have no plan yet.
2. `.claude/settings.json`. Routine writes are allowed (`git add`, `git commit`, `git push origin HEAD` on a non-main branch, `git switch -c`, `npm run`, `gh pr create`), plus the Context7 tools. `gh api` asks. Claude can't edit `.mcp.json`. Pushes to `main` are denied by exact name, so `main-menu` is allowed. `Edit` rules block changes to `.claude/**` and `.githooks/**`.
3. `.claude/hooks/guard.sh` (speed bump, fail closed) and `notify.sh`, `.claude/prod-ref`, and `.githooks/pre-push` (on after `git config core.hooksPath .githooks`).
4. The RLS auditor only. `code-reviewer` and `test-runner` are gone. Lint, typecheck, and tests are a `CLAUDE.md` rule, part of `/review-stack`, and the `ci` check.
5. `/review-stack` (checks and a browser smoke test). Do not add project commands named `/plan`, `/review`, or `/ship`. There is no migration slash command.
6. Status line and notifications.
7. `.mcp.json`: Context7 (`@upstash/context7-mcp@4.9.1`) for current library docs.
8. `.github/workflows/ci.yml` (`ci` and `db-check`) and `.github/workflows/migrate-prod.yml`, added later in the guide's Steps 6 and 7. Branch protection on public `main` must require `ci` and `db-check`.
9. The Supabase CLI from the guide's Step 2, with the workflows pinned to the same version (`3.4.0` in the kit).

Optional packs (Superpowers, UI UX Pro Max, code-review-and-quality, Graphify, Playwright MCP) are in [`instructor/optional-packs.md`](instructor/optional-packs.md). Supabase MCP, if used at all, comes later: read-only, dev project only, `read_only=true` and `project_ref` set before the first login. Vercel MCP is not part of the kit. The browser check uses Claude Code's own browser or Chrome (`claude --chrome`), otherwise `npx playwright`. Playwright MCP is optional, for terminal-only sessions or logged-out testing.

## Optional add-ons

Not needed to start. Install steps are in [`instructor/optional-packs.md`](instructor/optional-packs.md).

- **[Superpowers](https://github.com/obra/superpowers)** — the single optional planning pack. Start with `/superpowers:brainstorming` and `/superpowers:writing-plans`.
- **Claude Whiteboards** — worth knowing about, not in the kit. Not available in the Claude Code terminal.
- **[UI UX Pro Max](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill)** — core skill only.
- **[agent-skills](https://github.com/addyosmani/agent-skills) `code-review-and-quality`** — optional. Native `/code-review` is the review path. Do not install a project skill or command named `code-review`. In a terminal session, that name replaces the native command.
- **[Graphify](https://github.com/Graphify-Labs/graphify)** — advanced, only for a repo big enough to query.
- **[Playwright MCP](https://github.com/microsoft/playwright-mcp)** — a headless browser for terminal-only sessions or logged-out testing. Claude Code's own browser covers the default path.

## Native commands to know (Claude Code 2.1.332)

- `/code-review` — default review (aliases `/review` and `/ship:review`; supports `--fix` and `--comment`). Do not add a project skill or command with this name. In a terminal session, it replaces the built-in.
- `/review` — alias of `/code-review`; do not add a project command with this name
- `/ship` — beta, bundled since Nov 23, 2026, needs v2.1.330+; commits, pushes, opens a PR, reviews, and watches CI. There is no kit `/ship`.
- `/plan` — built-in plan mode; do not add a project command with this name. Stack plan rules live in `CLAUDE.md`.
- `/security-review`, `/simplify`, `/batch`, `/loop`, `/debug`, `/doctor`
- `/ultraplan` was removed in v2.1.222.

## Test results (summary)

Tested on a disposable machine with Claude Code 2.1.332 on Nov 27–28, 2026, America/New_York. All installs were project-scoped. Live `claude -p` runs used Haiku unless noted. Full write-ups are in [`results/`](results/). The table below is that record. The kit on disk has since dropped `format.sh`, `code-reviewer`, and `test-runner`. The guard mocks now live at `instructor/run-mocks.sh`.

- **Round 1 — passed.** `CLAUDE.md`, permissions, the PreToolUse guard (v3 then, 71/71 mocks; now v4, 195/195), slash commands, statusline, and notifications. Nothing leaked to `~`.
- **Round 2 — passed.** Supabase, Context7, Vercel, subagents, Prettier, and `gh` / optional GitHub MCP, including live MCP queries after auth and re-consent.
- **Round 3 — passed.** Playwright and the skill packs passed. Graphify was first partial, then retested **PASS** as an optional advanced extra.
- **Round 4 — complete, not in the kit.** Codex vs Claude as a separate checker on two planted-bug sets. The kit assumes you only have Claude; the second-checker step is a second Claude session or native `/code-review`.
- **Round 5 — complete.** Superpowers won the planning head-to-head and is the single optional planning pack; planning-with-files is rejected (overlap). The kit slash command that remains is `/review-stack`. Claude Whiteboards: worth knowing about, not in the kit. Excalidraw MCP: rejected (connected but rendered nothing in the terminal; use Mermaid).
- **Round 6 — complete, not in the kit.** The last 11 To evaluate catalog rows: 9 rejected; teach and Anatomy are optional, outside the kit. Details are in [`catalog/catalog.md`](catalog/catalog.md).

| Item | Result |
| --- | --- |
| `CLAUDE.md` template | PASS |
| Project permissions | PASS |
| PreToolUse `guard.sh` (v4, 195/195) | PASS |
| Slash command (`/review-stack`) | PASS (later revision: `/plan-files` removed; rules moved into `CLAUDE.md`. The migration slash command was removed; prod migrations run from the GitHub Action.) |
| Statusline | PASS |
| Desktop notifications | PASS |
| Supabase MCP (read-only, project-scoped) | PASS |
| Context7 docs MCP | PASS |
| Vercel MCP | PASS |
| Subagents (`code-reviewer`, `test-runner`, `supabase-rls-auditor`) | PASS |
| PostToolUse Prettier hook | PASS |
| `gh` CLI + optional GitHub MCP | PASS |
| Playwright MCP | PASS (now optional; Claude Code's own browser covers the default path) |
| planning-with-files | PASS in earlier rounds; now rejected (overlaps Superpowers; keep one) |
| UI UX Pro Max | PASS (now optional; core skill only) |
| agent-skills (`code-review-and-quality`) | PASS (now optional; native `/code-review` is the default) |
| Graphify | PASS (now optional; advanced extra for repos big enough to query) |
| Superpowers (obra/superpowers v7.0.2) | PASS (now optional; single planning pack; $0.036 vs $0.046) |
| Claude Whiteboards | Worth knowing about, not in the kit (not available in Claude Code 2.1.332) |
| Excalidraw MCP | Rejected (connected but rendered nothing in the terminal; use Mermaid) |
| Codex cross-review | Rejected for the kit (the kit assumes you only have Claude; use a second Claude session or native `/code-review`) |

### Cost

All model calls in Rounds 1–3 were short Haiku `--print` sessions. **Total (Rounds 1–3): about $0.14.** Breakdown: Round 1 $0.03; Round 2 early $0.025; Round 2 MCP live tests $0.018; Round 3 plus end-to-end setup $0.052; final pinned Supabase + Vercel re-tests $0.010. No session was over $0.011 except where noted in the test notes. Rounds 4–5 were separate: Round 5 and its follow-up were about $0.10 each (Haiku). Round 4 Claude spend was $0.363, of which Sonnet alone was $0.28; Haiku-only would have been about $0.080.

## Skip, or offer only as an advanced extra

- **planning-with-files** — overlaps Superpowers; keep one planning pack (Superpowers).
- **Excalidraw MCP** — connected but rendered nothing in the terminal. Use Mermaid in markdown instead.
- **Codex cross-review** — not in the kit (the kit assumes you only have Claude). The separate-checker step is a second Claude session or native `/code-review`.
- **taste-skill** if UI UX Pro Max is already in the kit (pick one). This was a kit-default skip, not a quality failure, and it was not re-tested in Round 3.
- **Claude plugins / marketplaces** — even a "project" install drops files in `~/.claude/plugins/`. Superpowers is the exception we still recommend, with that caveat.
- `npx skills add -g` and `uipro init --global` — user-level.
- Any **write-mode Supabase MCP**, even briefly. Create projects in the Supabase dashboard. A write MCP's `apply_migration` changes the database without a migration file in the repo, so the repo and the database drift apart and the next `supabase db push` fails.
- `--permission-mode bypassPermissions` or `dontAsk` without an allowlist.

## Setup gotchas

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

The catalog export in [`catalog/catalog.md`](catalog/catalog.md) was updated Dec 9, 2026 (America/New_York): **12 Adopted**, **9 Optional**, **2 To evaluate**, **29 Rejected** (52 rows). Six safety-watch entries from Sk8 (rated Dec 3) were added, and three more on Dec 9. Safety ratings: 3 Safe, 1 Caution, 6 Avoid. They are not kit verdicts. No new benchmark scores were recorded.

Core kit items are Adopted. Optional adds Supabase MCP (read-only, dev project, for later) and Playwright MCP next to Superpowers, Claude Whiteboards, UI UX Pro Max, agent-skills, and Graphify, plus teach (a separate learning repo) and Anatomy (for demos), which stay outside the kit. Vercel MCP is Rejected for this kit. planning-with-files, Excalidraw MCP, and Codex cross-review stay Rejected; taste-skill remains a kit-default skip.

## Further reading (from an X post, not part of the tested kit)

Use the [Harness Engineering](https://x.com/choopyplug1/status/2088973320964215253) article as a framework — it is outside reading, not something the kit was built on:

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
