# Claude Code add-on testing — final results

**For:** Sebastian Gili (vibe-coding teaching stack: Claude Code, GitHub, Supabase, Vercel)  
**When:** Saturday, Nov 28, 2026 (America/New_York)  
**Where:** throwaway test repos for Rounds 1–3, not Sebastian's laptop  
**Source kit:** [`kit/`](../kit/) (plus [catalog/shortlist.md](../catalog/shortlist.md))

All installs were project-scoped. Live `claude -p` runs used Haiku. No secrets are printed here.

---

## Pass / partial / fail

| # | Add-on | Result | One-line note |
|---|---|---|---|
| 1 | `CLAUDE.md` template | PASS | Loaded in live sessions; gives stack, commands, and teaching rules (plan first, RLS, no secrets). Overwrites any existing `CLAUDE.md` — try it in a throwaway repo first. |
| 2 | Project permissions (`.claude/settings.json`) | PASS | Allow/deny lists work. Deny now includes `Bash(git push -f *)` and `Bash(rm -fr *)` as well as `--force` / `-rf`. |
| 3 | PreToolUse `guard.sh` | PASS | Kit v3 blocks `rm -r`/`-fr`/`-rf`, `git -C … push -f`, quoted `.env`, `sed`/`awk`, and interpreter one-liners (`python3 -c`, `node -e`, …). Mock suite **71/71**. Still best-effort: a script file that reads `.env` internally is not caught. |
| 6 | Slash commands (`/plan`, `/review`, `/ship`, `/db-migrate`) | PASS | Well-formed markdown prompts in `.claude/commands/`. `/plan` is read-only; `/ship` and `/db-migrate` use `disable-model-invocation`. |
| 9 | Statusline | PASS | Shows model, dir, branch, context %, session cost from mock JSON. |
| 10 | Desktop notifications | PASS | `notify.sh` is executable; falls back to a terminal bell when `osascript` / `notify-send` are missing. |
| 4 | Supabase MCP (read-only, project-scoped) | PASS | End-to-end on a fresh project: pin `project_ref` in the URL, `read_only=true`, `features=database,docs`. Live `list_tables` / extensions / migrations on `cc-addons-lab` (`[redacted-project-ref]`, us-east-1, `ACTIVE_HEALTHY`). Public schema is empty; auth has 27 managed tables. |
| 5 | Context7 docs MCP | PASS | No account. Resolved `/vercel/next.js` and queried App Router docs. Avoid `--permission-mode dontAsk` without an allowlist (first try was denied). |
| 12 | Vercel MCP | PASS | After re-consent scoped to `cc-addons-lab`, Claude Code MCP can list the project and its READY production deployment (`[redacted-deployment-id]`, commit `556b1ed`). Always allowlist read tools: the OAuth grant is read/write and the server exposes 280+ tools. |
| 7 | Subagents (code-reviewer, test-runner, supabase-rls-auditor) | PASS | Auditor caught the fixture's missing RLS and `using (true)` policy; test-runner ran stub npm scripts; reviewer returned Must/Should/Nice. |
| 11 | PostToolUse Prettier hook | PASS | After a messy Write, the hook formatted `src/app/pretty-test.ts`. Prettier is a project `devDependency`. |
| 13 | `gh` CLI + optional GitHub MCP | PASS | `gh` as `[redacted GitHub user]`. GitHub MCP (`/mcp/readonly`) works with `GITHUB_PAT` only in the process environment (never written to a file). Live: listed `[redacted private GitHub repo]` (private), commits, and `.gitignore`. Needs `--allowedTools` or the call is permission-denied. |
| 8 | Playwright MCP | PASS | `claude mcp add --scope project … --isolated --headless`. Live: opened a local page, clicked a button, read "PLAYWRIGHT-OK". Creates `.playwright-mcp/` in the repo (gitignore it). Browser cache may land in `~/.cache/ms-playwright`. |
| 14a | Skill pack: planning-with-files | PASS (later dropped) | Historical test still stands. After a Nov 28 head-to-head with Superpowers, it was **removed from the kit** so students keep one planning pack. Details: `results/round5-explore/NOTES.md`. |
| 14b | Skill pack: UI UX Pro Max | PASS | `npx -y ui-ux-pro-max-cli init --ai claude` (not `--global`). Seven skills, ~3.6 MB for the main one, only under `.claude/`. Live: returned a usable design-system recommendation. Pick this *or* taste-skill, not both. |
| 14c | Skill pack: code-review-and-quality | PASS | From addyosmani/agent-skills, same CLI, no `-g`. Live: correctly flagged the RLS gaps in the fixture. Scanner: Safe / Med Risk. |
| 14d | Graphify | PASS | Retested Nov 28, 2:47 PM EST (America/New_York). **Keep as an optional advanced extra**, not the default kit. After project-scoped fixes (venv hook path, `.graphifyignore`, `graphifyy[sql]`, `CLAUDE.md` uses `.venv/bin/graphify`), a rebuild went from 3,075 skill-pack-heavy nodes to 49 app-focused nodes including `public.posts`. Live Haiku session: hooks fired (status 0, no `command not found` even with the venv off `PATH`); Claude ran `.venv/bin/graphify query` first and answered correctly. No native 2.1.332 equivalent. Setup steps: `kit/README.md`. Transcript: `results/round3-graphify-retest/`. ~$0.0053. |

| 14e | Superpowers plugin (obra/superpowers v7.0.2) | PASS | Project-scoped install works. Live head-to-head Nov 28 vs planning-with-files (comments + RLS on a lab fixture, Haiku, ~$0.08): design doc + plan under `docs/superpowers/` resumed in a new session. **The single optional planning pack.** Teach `/superpowers:brainstorming` and `/superpowers:writing-plans` first. Plugin files land in `~/.claude/plugins/`; may already be `superpowers@synced` from claude.ai. Notes: `results/round5-explore/NOTES.md`. |
---

## Recommended kit

Updated Nov 28, 2026 (America/New_York) after the Superpowers vs planning-with-files head-to-head and the Whiteboards / Excalidraw review. The pass/fail table above is the historical test record (the original kit `/plan`, `/review`, and `/ship` were what Round 1 ran; `/plan-files` was later folded into `CLAUDE.md`). The default kit on disk is the set below. Details: `kit/README.md`, `kit/CHANGELOG.md`, `results/NATIVE-OVERLAP.md`, and `results/round5-explore/NOTES.md`.

Updated Nov 29, 2026 (America/New_York) after Round 6: the 11 queued catalog items were closed (2 Optional outside the kit, 9 Rejected). Counts are now 13 Adopted, 8 Optional, 0 To evaluate, and 21 Rejected.

Updated Nov 29, 2026 (America/New_York) after Round 7: CloakBrowser was tested and Rejected. Counts are now 12 Adopted, 9 Optional, 0 To evaluate, and 22 Rejected.

Updated Dec 9, 2026 (America/New_York): six safety-watch entries from Sk8 (rated Dec 3, 2026) and three more (rated Dec 9, 2026) were added to the catalog; they are not kit verdicts. Counts are now 12 Adopted, 9 Optional, 2 To evaluate, and 29 Rejected. Safety ratings: 3 Safe, 1 Caution, 6 Avoid.

**Ship to students as the default kit** (copy from `kit/`, then add MCP entries with `--scope project`):

1. `CLAUDE.md` (warn that it overwrites; replace the `<name>` placeholder).
2. `.claude/settings.json` permissions + hooks (including the `-f` / `-fr` deny entries).
3. `.claude/hooks/guard.sh` (v3) and `format.sh` / `notify.sh`.
4. Kit slash command `/review-stack`. Teach native `/plan` (plan mode), native `/code-review` as the **default review** (alias `/review`), and native `/ship` (beta, Claude Code 2.1.330+) to commit, open a PR, review, and watch CI. After `/ship` opens a PR, check the Vercel preview. There is no kit `/ship` and no kit `/plan-files`; the files / Supabase / RLS / verification checklist is in `CLAUDE.md`. Prod migrations run from the migrate-prod GitHub Action, not from a slash command.
5. Subagents: `test-runner`, `supabase-rls-auditor`, and optional `code-reviewer` (a short Must/Should/Nice extra pass — not a substitute for `/code-review`).
6. Statusline + notifications.
7. Context7 MCP (no login).
8. Prettier as a project devDependency + the PostToolUse hook.
9. `gh` as the GitHub default; optional read-only GitHub MCP with `Bearer ${GITHUB_PAT}` and the PAT only in the shell.
10. Supabase MCP: `https://mcp.supabase.com/mcp?read_only=true&project_ref=THEIR_REF&features=database,docs`. Pin the ref **before** the first login.
11. Vercel MCP at `https://mcp.vercel.com`, with a **read-tool allowlist** (and write tools denied). During OAuth, consent the actual class project (or all projects).
12. Playwright MCP: `--isolated --headless`, project scope; gitignore `.playwright-mcp/`.

**Optional, not default** (install **without** `-g` / `--global`; review scripts once and don't run them blindly):

- **Superpowers** — the single optional planning pack. `claude plugin marketplace add anthropics/claude-plugins-official --scope project` then `claude plugin install superpowers@claude-plugins-official --scope project`. Teach only `/superpowers:brainstorming` and `/superpowers:writing-plans` first. Plugin files land in `~/.claude/plugins/` even at project scope; cleanup is in `kit/README.md`. May already be synced via claude.ai as `superpowers@synced`. Do not install planning-with-files next to it.
- **UI UX Pro Max** — `npx -y ui-ux-pro-max-cli init --ai claude`, then delete the extras that ship with it: `banner-design`, `brand`, `design`, `design-system`, `slides`, `ui-styling`. Keep only `.claude/skills/ui-ux-pro-max`. The `design` and `slides` extras shadow native `/design` and `/slides`.
- **code-review-and-quality** — optional complement only. Prefer native `/code-review`. `npx skills add addyosmani/agent-skills --skill code-review-and-quality -a claude-code -y`
- **Graphify** (advanced) — local AST knowledge graph. Install in a project `.venv` (`pip install 'graphifyy[sql]'` + `graphify install --project`), then patch hooks to `"$CLAUDE_PROJECT_DIR"/.venv/bin/graphify`, patch `CLAUDE.md` commands to `.venv/bin/graphify`, add a `.graphifyignore`, and run `.venv/bin/graphify update . --force`. Exact steps are in `kit/README.md`. Not useful on a tiny starter app; skip unless the repo is large enough to query. Re-running `install --project` restores bare `graphify` commands and the patches must be re-applied.

**Skip, or offer only as an advanced extra:**

- **taste-skill** if UI UX Pro Max is already in the kit (pick one).
- A project command named `/plan`, `/review`, or `/ship` — those clash with 2.1.332 built-ins (`/ship` is reserved in interactive sessions).
- **Claude plugins / marketplaces**, except Superpowers as documented above — even a "project" install drops files in `~/.claude/plugins/`.
- **`npx skills add -g`** and **`uipro init --global`** — user-level.
- A standing **supabase-admin** (write) MCP in the student repo. Use it only briefly to create a project, then `claude mcp logout` / `remove` and go back to read-only.
- `--permission-mode bypassPermissions` or `dontAsk` without an allowlist.

The mock suite lives at `kit/.claude/hooks/run-mocks.sh` (and `kit/.claude/hooks/run-mocks.sh`). Kit changes are in `kit/CHANGELOG.md`.

**Visuals, not in the kit:** Claude Whiteboards is a mention-only teaching tip (claude.ai or Claude Desktop; sketch, then build in Claude Code; it is not in the terminal). Excalidraw is skipped: the official MCP does not render in the Claude Code terminal; use Mermaid in markdown for diagrams in the repo.

---

## Setup gotchas (teach these)

1. **Credentials file is shared.** `~/.claude/.credentials.json` holds both the Claude Max login (`claudeAiOauth`) and MCP tokens (`mcpOAuth`). The first MCP OAuth in this test **wiped** the Claude login; later MCP logins did not. After any MCP login, run `claude auth status` and `claude mcp get`. If Claude is expired, re-login, then confirm MCP is still connected.

2. **Each MCP URL is a separate login.** Changing `features`, `read_only`, or `project_ref` makes `claude mcp get` show "Needs authentication". Pin `project_ref` from day one. Do not add the `account` feature later unless you are willing to re-consent.

3. **`claude mcp login` times out in about five minutes.** When it exits, the localhost callback port closes and the browser shows `ERR_CONNECTION_REFUSED`. Leave the process running in tmux, and finish the browser consent promptly. There is no timeout flag. Use `--no-browser` or a `BROWSER` wrapper that logs the URL rather than opening a window, if you need to copy the authorize link.

4. **Use a clean environment.** Inherited `CLAUDE_LOGIN_CODE`, a leftover `HOME`, or `XDG_CONFIG_HOME` can make `claude` or `gh` look logged out. A small `env -i HOME=…` wrapper (see `round2-results/oauth/clean-env.sh`) avoids that.

5. **Vercel consent is scoped to the project you pick.** A token granted for an old/deleted project cannot see a new one (`list_projects` returns 0) until you re-consent (`prompt=consent`) and choose the new project (or all projects). The grant is team **read/write**, so whitelist only read tools (`list_teams`, `list_projects`, `get_project`, `list_deployments`, `get_deployment`, `list_deployment_events`, `get_runtime_logs`, `get_team`).

6. **GitHub MCP needs a PAT in the process only.** `.mcp.json` should keep the literal `Bearer ${GITHUB_PAT}`. Export `GITHUB_PAT=$(gh auth token)` in that process, never write it to a file, and unset it afterwards. Also pass `--allowedTools` for the read calls.

7. **`list_projects` is not available** on Supabase with only `features=database,docs`. `list_tables` still needs a 20-character lowercase ref. To discover refs, temporarily use `features=account,database,docs` (that requires its own login), then pin and go back to `database,docs`.

8. **`create_project` does not take or return a database password.** Supabase generates it server-side. Reset it in the dashboard if you need it. Do not store a guessed password.

9. **Stay project-scoped.** Always `claude mcp add --scope project`. Plugins still write into `~/.claude/plugins/` even with `--scope project`. Superpowers is the one plugin in the optional kit; uninstall it and remove the cache when you clean up (see `kit/README.md`). Prefer files and `npx skills add` without `-g` for everything else.

10. **Graphify’s official project install still writes a bare `graphify` command.** Hooks exit 127 unless the venv is on `PATH`. Point hook commands at `"$CLAUDE_PROJECT_DIR"/.venv/bin/graphify` and `CLAUDE.md` at `.venv/bin/graphify`. Add a `.graphifyignore` (skill packs are often git-tracked, so gitignore will not exclude them). Use `graphifyy[sql]` if you want `supabase/migrations` in the graph. Re-apply the path patches after any `graphify install --project`.

11. **Don't use `dontAsk` / `bypassPermissions` as a shortcut.** Context7's first live call was denied under `dontAsk`. Prefer `--allowedTools` / `--disallowedTools`.

12. **Don't name kit commands `/plan`, `/review`, or `/ship`.** On Claude Code 2.1.332 those are native: `/plan` is plan mode, `/review` is an alias of `/code-review`, and `/ship` (beta, 2.1.330+) is reserved in interactive sessions. Use the kit's `/review-stack` and the plan-first checklist in `CLAUDE.md`. Prod migrations run from the GitHub Action, not from a slash command. After native `/ship` opens a PR, check the Vercel preview.

---

## Cost

All model calls were short Haiku `--print` sessions.

| Period | Approx. USD |
|---|---|
| Round 1 (commands, hooks, live guard) | $0.03 |
| Round 2 early (Context7, subagents, Prettier) | $0.025 |
| Round 2 MCP live tests, inventory, project creation | $0.018 |
| Round 3 (Playwright, three skill packs, Graphify) plus end-to-end setup | $0.052 |
| Final pinned Supabase + Vercel re-tests | $0.010 |
| Graphify retest (ignore file, hook path, live Haiku query) | $0.0053 |
| Round 5 (Superpowers, Whiteboards research, Excalidraw, head-to-head) | about $0.20 |
| **Total (Rounds 1–5)** | **about $0.35** |

No session was over $0.011 except where noted in `TEST-NOTES.md`.

---

## Cleanup list

Remove or restore these when the test is over. Do not print token values.

### Accounts (the fresh TEST resources)

- GitHub: private repo `[redacted private GitHub repo]` ([redacted private GitHub repo]).
- Vercel: project `cc-addons-lab` (`[redacted-vercel-project-id]`) in team `[redacted-vercel-team]` (`[redacted-vercel-team-id]`), plus deployment `[redacted-deployment-id]` and aliases (`[redacted-vercel-alias]`, `[redacted-vercel-alias]`, `[redacted-vercel-alias]`).
- Supabase: project `cc-addons-lab`, ref `[redacted-project-ref]`, org "[redacted Supabase org]" (`[redacted-org-id]`), region us-east-1.

### On the box home directory

- `~/.claude/.credentials.json` — still holds the Claude Max login, the **pinned** Supabase MCP token, and the Vercel MCP token (the two stale Supabase tokens were removed). To drop only the MCP logins later, `claude mcp logout supabase` and `claude mcp logout vercel` (that will not remove `claudeAiOauth`). Or leave the file if Sebastian wants to keep those test logins.
- `~/.claude.json` — has workspace trust for the Round 2 test repo and the Round 3 test repo. Delete those project keys only.
- `~/.claude/settings.json` — `enabledMcpjsonServers` may still list `context7`, `supabase`, `vercel`, `github`. Restore from `round2-results/oauth/user-settings.json.before` if you want theme/tui only.
- `~/.claude/backups/` — `.claude.json` backups from this morning.
- `~/.claude/projects/-workspace-cc-addons-test-round2/` and `~/.claude/projects/-workspace-cc-addons-test-round3/` — safe to delete those folders only.
- `~/.config/gh/` — existing `[redacted GitHub user]` login; leave it unless you want `gh auth logout`.
- Caches (optional): `~/.npm/_npx` (skills, ui-ux-pro-max-cli, @playwright/mcp), `~/.cache/pip`, `~/.cache/ms-playwright` (Playwright browsers; may have pre-existed).

### Throwaway trees on the box

- the Round 1 test repo
- the Round 2 test repo (uncommitted local changes: pinned `.mcp.json`, `TEST-NOTES.md`; not pushed)
- the Round 3 test repo (Playwright, skill packs, `.venv`, `graphify-out`, `.graphifyignore`, `.planning`, `.playwright-mcp`, `skills-lock.json`)
- `results/round3-graphify-retest/` (live Haiku transcript, hook debug, notes)
- the Round 2 captures (not in this repo) (OAuth URL logs, live session transcripts)
- `local test-fix copies (the kit has the final files)/` (guard v3 + mock suite; the same files were copied into the kit)
- `results/FINAL-RESULTS.md` (this file)
- `/tmp/cc-round2-auth-home/` if it is still present (no credentials copy was found there)

Tmux sessions from this work have been killed. No `/tmp/.cred-backup-*` files should remain.

---

## Pointers

- Detailed running notes: `results/round1/TEST-NOTES.md` and `results/round2/TEST-NOTES.md`
- Graphify retest notes: `results/round3-graphify-retest/NOTES.md`
- Kit changelog: `kit/CHANGELOG.md`
- Original shortlist: `catalog/shortlist.md`
