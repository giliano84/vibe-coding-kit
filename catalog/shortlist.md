> **Historical snapshot (November 27, 2026).** This was the original 14-item shortlist used to design and test the kit. Later rounds changed some recommendations: Superpowers is now the single optional planning pack, planning-with-files is rejected, the kit slash command is `/review-stack` (planning rules live in `CLAUDE.md`; prod migrations run from a GitHub Action), and several skill packs moved to optional. For current guidance, start with the root [README](../README.md), [kit/README.md](../kit/README.md), and [catalog.md](catalog.md).

# Claude Code add-ons for vibe coding: project-scoped shortlist (Nov 27, 2026)

Audience: Sebastian's vibe coding students (Claude Code + GitHub + Supabase + Vercel). Tester: the test machine.
**Hard rule: everything lives in the repo. Cleanup = delete files.**

## How this was verified
- Docs read this session: code.claude.com (mcp, settings, hooks-guide, statusline, skills, sub-agents, permissions, discover-plugins), Supabase MCP docs, Vercel MCP docs, GitHub MCP server docs, plus READMEs of each repo.
- Commands actually run on the box with Claude Code **2.1.332** in a scratch project and a throwaway `HOME=/tmp/fh` (so I could see what leaks outside the repo): `claude mcp add --scope project ...` (all 5 MCP servers), `claude plugin marketplace add/install/uninstall --scope project`, `npx skills add ... -a claude-code -y`, `npx ui-ux-pro-max-cli init --ai claude`, `graphify install --project`. Hook, statusline and permission snippets were tested as shell scripts with mock JSON (guard blocks/allows correctly; statusline prints correctly; settings.json is valid JSON).
- **Not verified** (needs a logged-in interactive session): OAuth flows for Supabase/Vercel, that slash commands/agents appear in the live UI (`claude agents --json` returned `[]` in my non-interactive, untrusted scratch dir, so that proves nothing), Windows commands.
- A ready-to-copy kit with items 1-3, 6, 7, 9-11 is at [`kit/`](../kit/). Copy into a throwaway repo: `cp -r kit/. .`

## Global caveats (read once)
1. **Default scope is NOT project.** `claude mcp add` without `--scope project` defaults to `local`, which writes to `~/.claude.json` (verified in `--help`: `-s, --scope <scope> (default: "local")`). Always pass `--scope project` (writes `.mcp.json`).
2. First run in a repo: accept the **workspace trust dialog**, and approve each `.mcp.json` server (`claude mcp list` shows `⏸ Pending approval` until you do). Hooks, `statusLine`, and `permissions.allow` do nothing until trust is accepted.
3. OAuth MCP servers (Supabase, Vercel) store their login token in Claude Code's own credential store, outside the repo. Unavoidable. Cleanup: `/mcp` in a session, select the server, clear authentication.
4. Even a project-scoped plugin install downloads files to `~/.claude/plugins/` (verified). Only the *enablement* is in the repo. Superpowers is the one plugin this list recommends; see `kit/README.md` for cleanup. Prefer plain files or `npx skills add` (no `-g`) for everything else.
5. Caches in `~/.npm`, `~/.cache/ms-playwright`, `~/.claude.json` (a small state file Claude Code creates regardless) are acceptable.
6. Hook scripts need `jq` (`apt-get install jq` / `brew install jq`) and `chmod +x`.
7. Test in a throwaway repo or branch (`git switch -c addon-test`); the cleanup line deletes `CLAUDE.md`.

---

## The ranked shortlist

### 1. CLAUDE.md template for Next.js + Supabase + Vercel
- **Does:** persistent project rules Claude reads every session (stack, commands, RLS rule, secrets rule, plan-first).
- **Why it helps:** biggest quality gain per minute; students stop re-explaining the stack and stop leaking secrets.
- **Install:** file `./CLAUDE.md` (project instructions location per memory docs):
```markdown
# Project: <name>
Stack: Next.js (App Router, TypeScript), Supabase (Postgres, Auth, RLS), Vercel, GitHub.
## Commands
- `npm run dev`, `npm run build`, `npm run lint`, `npx tsc --noEmit`
- Migrations live in `supabase/migrations/`; never edit the live database by hand.
## Rules
- Plan first for anything touching more than 2 files; wait for my approval.
- Every new table needs RLS enabled plus explicit policies.
- Secrets only in `.env.local` (git-ignored) and Vercel env vars. Never print, read or commit them.
- Only `NEXT_PUBLIC_` vars are safe for the browser. Supabase service-role key is server-only.
- Small commits on a branch, PR with `gh pr create`; never push to main or force push.
- After UI changes, verify in the browser (Playwright MCP if enabled) before saying done.
- Explain what you did in plain language; I am learning.
```
- **Cleanup:** `rm CLAUDE.md`

### 2. Permissions allowlist/denylist in `.claude/settings.json`
- **Does:** pre-approves safe commands (tests, git status/diff/add/commit, `gh pr`), hard-denies reading `.env*` and force-push / `rm -rf`.
- **Why:** fewer approval prompts for beginners without handing over the keys. Deny rules apply even before trust.
- **Install:** `.claude/settings.json` (syntax verified in permissions docs: `Read(./.env)`, `Bash(cmd *)`):
```json
{
  "permissions": {
    "allow": ["Bash(npm run *)", "Bash(npm test *)", "Bash(npx tsc *)", "Bash(git status *)", "Bash(git diff *)", "Bash(git log *)", "Bash(git add *)", "Bash(git commit *)", "Bash(gh pr *)", "Bash(gh issue *)"],
    "deny": ["Read(./.env)", "Read(./.env.*)", "Read(./secrets/**)", "Bash(git push --force *)", "Bash(rm -rf *)"]
  }
}
```
- Note: a `Read` deny blocks Claude's file tools, not `cat .env` in Bash. Item 3 covers that.
- **Cleanup:** `rm .claude/settings.json` (or remove the `permissions` key)

### 3. PreToolUse guard hook (blocks dangerous Bash)
- **Does:** blocks `rm -rf`, force push, `git reset --hard`/`git clean -f`, `cat/grep/... .env`, `DROP DATABASE`, `supabase db reset`, `curl | sh`. Exit code 2 sends the reason back to Claude. A `deny` from a PreToolUse hook holds even in bypass mode (hooks guide).
- **Why:** the one safety net that actually protects students from a bad vibe-coded command. Tested: all patterns block, `npm run build`, `git push origin main`, `cat .env.example`, `rm file.txt` pass.
- **Install:** `.claude/hooks/guard.sh` (`chmod +x`) plus the hook entry. Script is in the kit; core is:
```bash
#!/bin/bash
INPUT=$(cat); CMD=$(echo "$INPUT" | jq -r '.tool_input.command // empty')
block() { echo "Blocked by guard.sh: $1" >&2; exit 2; }
echo "$CMD" | grep -Eq '(^|[;&|[:space:]])rm[[:space:]]+(-[a-zA-Z]*r[a-zA-Z]*f|-[a-zA-Z]*f[a-zA-Z]*r|--recursive)' && block "recursive rm"
echo "$CMD" | grep -Eq 'git[[:space:]]+push[^;&|]*(--force|[[:space:]]-f([[:space:]]|$))' && block "force push"
echo "$CMD" | grep -Eq 'git[[:space:]]+(reset[[:space:]]+--hard|clean[[:space:]]+-[a-zA-Z]*f)' && block "destructive git"
echo "$CMD" | grep -Eq '(cat|less|more|head|tail|bat|grep|rg|source|cp|mv|scp)[^;&|]*[[:space:]/]\.env([^a-zA-Z]|$)' && ! echo "$CMD" | grep -Eq '\.env\.(example|sample)' && block "reading .env"
echo "$CMD" | grep -Eqi 'drop[[:space:]]+(database|schema)|supabase[[:space:]]+db[[:space:]]+reset|truncate[[:space:]]+table' && block "destructive database command"
echo "$CMD" | grep -Eq '(curl|wget)[^|]*\|[[:space:]]*(sudo[[:space:]]+)?(ba)?sh' && block "pipe-to-shell"
exit 0
```
```json
{ "hooks": { "PreToolUse": [ { "matcher": "Bash", "hooks": [ { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/guard.sh" } ] } ] } }
```
- Regex guard is best-effort, not a security boundary (obfuscated commands can slip by).
- **Cleanup:** `rm -rf .claude/hooks` and remove the `hooks` key

### 4. Supabase MCP, project-scoped + read-only
- **Does:** official hosted server (`https://mcp.supabase.com/mcp`): list tables/migrations, run SQL, advisors (security/perf), generate TS types, logs, docs search.
- **Why:** Claude sees the real schema instead of guessing; `get_advisors` catches missing RLS. `project_ref` disables account-level tools; `read_only=true` runs SQL as a read-only Postgres user.
- **Install (verified, writes `.mcp.json`; quote the URL because of `&`):**
```bash
claude mcp add --scope project --transport http supabase "https://mcp.supabase.com/mcp?project_ref=<PROJECT_REF>&read_only=true&features=database,docs"
```
  Then in an interactive `claude`: `/mcp` → supabase → Authenticate (browser; pick the org with the project). `features=database,docs` is the docs' own example; other group names (e.g. debugging, development) are not confirmed as lowercase param values, so add them only after checking the docs' configuration panel. Use a dev/branch project, never production, for students.
  Resulting `.mcp.json` entry: `{"mcpServers":{"supabase":{"type":"http","url":"https://mcp.supabase.com/mcp?project_ref=<PROJECT_REF>&read_only=true&features=database,docs"}}}`
- Note: `read_only=true` blocks `apply_migration`; for a migration round, let Claude write SQL files (item 6 `/db-migrate`) and apply with the CLI.
- **Cleanup:** `claude mcp remove supabase --scope project` (or delete `.mcp.json`), then clear auth in `/mcp`.

### 5. Context7 docs MCP
- **Does:** pulls current library docs (Next.js, Supabase, etc.) into the prompt on request ("use context7").
- **Why:** stops hallucinated/outdated APIs, the #1 vibe-coding failure with fast-moving Next.js/Supabase versions.
- **Install (verified writes `.mcp.json`; npm package `@upstash/context7-mcp` v4.9.1, Node >= 20.18.1):**
```bash
claude mcp add --scope project context7 -- npx -y @upstash/context7-mcp
```
  Works without a key (lower rate limits). Optional keyed remote variant from the README: `claude mcp add --scope project --transport http context7 https://mcp.context7.com/mcp -H 'Authorization: Bearer ${CONTEXT7_API_KEY}'` (export the key in your shell; single quotes keep `${...}` literal in the file).
- **Do NOT use `npx ctx7 setup`**: it does OAuth + generates a key and installs a skill, with no project-scope flag documented (unverified where it writes).
- **Cleanup:** `claude mcp remove context7 --scope project`

### 6. Custom slash commands: /review-stack, /db-migrate
- **Does:** three prompt templates in `.claude/commands/*.md` (still supported; docs say commands were merged into skills and old files keep working). `$ARGUMENTS` is the text typed after the command.
- **Why:** stack-specific extras next to Claude Code 2.1.332 built-ins. Native `/plan` is plan mode; native `/code-review` (alias `/review`) is the default review; native `/ship` (beta, 2.1.330+) commits, opens a PR, reviews, and can watch CI. The kit does **not** ship a `/ship` command (that name is reserved in interactive sessions). After native `/ship` opens a PR, check the Vercel preview.
- **Install:** files in the kit `.claude/commands/`: `/review-stack` (extra read-only Must/Should/Nice pass for secrets, RLS, and the Vercel build), `/db-migrate` (writes `supabase/migrations/*.sql` with RLS, does not apply). The files / Supabase / RLS / verification checklist now lives in `CLAUDE.md`, next to native `/plan`. Do not name project commands `/plan`, `/review`, or `/ship`. There is no kit `/plan-files`.
- **Cleanup:** `rm -rf .claude/commands`

### 7. Subagents: code-reviewer, test-runner, supabase-rls-auditor
- **Does:** isolated specialists in `.claude/agents/*.md` (frontmatter `name`, `description`, `tools`, `model` verified in sub-agents docs). Read-only tools for reviewer/auditor; test-runner uses `model: haiku` to be cheap.
- **Why:** keeps noisy test output out of the main context; RLS auditor teaches the single most important Supabase habit.
- **Install:** files in the kit `.claude/agents/`. Example:
```markdown
---
name: supabase-rls-auditor
description: Audits Supabase SQL migrations and schema for missing row level security, over-broad policies and exposed service keys. Use when database or auth code changes.
tools: Read, Grep, Glob
model: inherit
---
Audit `supabase/migrations/**` and code using `createClient`. Flag tables without `enable row level security`, policies with `using (true)`, missing `auth.uid()` checks, public storage buckets, and the service-role key in client code or `NEXT_PUBLIC_*`. Report file:line plus a suggested policy. Never edit files.
```
  Invoke by asking: "use the supabase-rls-auditor agent". Native `/code-review` is the default review path; the kit `code-reviewer` subagent is an optional Must/Should/Nice extra pass, not a replacement. The `code-review-and-quality` pack is optional (item 14).
- **Cleanup:** `rm -rf .claude/agents`

### 8. Playwright MCP (UI verification)
- **Does:** Microsoft's browser-automation MCP: Claude opens your local/preview URL, clicks, reads the page, screenshots.
- **Why:** closes the vibe-coding loop: Claude can check its own UI instead of "should work now".
- **Install (verified writes `.mcp.json`; `@playwright/mcp` v0.0.86, Node >= 20):**
```bash
claude mcp add --scope project playwright -- npx @playwright/mcp@latest --isolated
```
  `--isolated` keeps the browser profile in memory (no profile written to disk); add `--headless` for no window. Both flags verified in the README flag table. If the browser binary is missing, run `npx playwright install chromium` (caches to `~/.cache/ms-playwright`; I did not verify whether the MCP auto-installs).
- **Cleanup:** `claude mcp remove playwright --scope project`

### 9. Statusline: model, folder, git branch, context %, session cost
- **Does:** `[Opus] myapp (feature-x) | ctx 12% | $0.43` via a script in the repo.
- **Why:** students see cost and context filling up, and which branch they're on, at a glance.
- **Install:** `.claude/statusline.sh` (`chmod +x`, in the kit) + settings. Fields used (`model.display_name`, `workspace.current_dir`, `context_window.used_percentage`, `cost.total_cost_usd`) are from the statusline docs; script tested with mock JSON.
```json
{ "statusLine": { "type": "command", "command": "bash \"$(git rev-parse --show-toplevel)/.claude/statusline.sh\"" } }
```
  **Do NOT use the `/statusline` command**: docs say it writes the script into `~/.claude/` (user-level). I used `git rev-parse` because the docs don't confirm `$CLAUDE_PROJECT_DIR` is set for statusline commands. Blank statusline = trust dialog not accepted yet (`claude --debug` logs `Status line command skipped`).
- **Cleanup:** `rm .claude/statusline.sh` and remove the `statusLine` key

### 10. Stop / Notification hook (desktop ping)
- **Does:** notifies when Claude finishes (`Stop`) or waits for permission/idle (`Notification`, matchers `permission_prompt`, `idle_prompt` per docs).
- **Why:** students stop staring at the terminal.
- **Install:** `.claude/hooks/notify.sh` (macOS `osascript`, Linux `notify-send`, else terminal bell; kit) + settings:
```json
{ "hooks": {
  "Stop": [ { "hooks": [ { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/notify.sh \"Claude finished\"" } ] } ],
  "Notification": [ { "matcher": "permission_prompt|idle_prompt", "hooks": [ { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/notify.sh" } ] } ]
} }
```
  Linux needs `libnotify-bin`; headless servers/containers have no notification daemon (docs). Windows not covered (docs give a PowerShell variant; untested). Merge into the same `hooks` object as item 3, don't duplicate the key.
- **Cleanup:** remove the two hook entries, `rm .claude/hooks/notify.sh`

### 11. PostToolUse auto-format with project-local Prettier
- **Does:** runs Prettier on every file Claude edits/writes.
- **Why:** consistent diffs, fewer lint failures before a native `/ship` or a PR. Prettier is a **project devDependency**, no global install.
- **Install:**
```bash
npm i -D prettier
```
  `.claude/hooks/format.sh` (kit; silently skips if prettier isn't installed):
```bash
#!/bin/bash
f=$(jq -r '.tool_input.file_path // empty'); [ -n "$f" ] || exit 0
P="${CLAUDE_PROJECT_DIR:-.}/node_modules/.bin/prettier"; [ -x "$P" ] && "$P" --write --ignore-unknown "$f" >/dev/null 2>&1; exit 0
```
```json
{ "hooks": { "PostToolUse": [ { "matcher": "Edit|Write", "hooks": [ { "type": "command", "command": "\"$CLAUDE_PROJECT_DIR\"/.claude/hooks/format.sh" } ] } ] } }
```
  (The docs' own one-liner uses `npx prettier`, which also works but may download on first use.)
- **Cleanup:** `npm rm prettier`, remove the hook entry, `rm .claude/hooks/format.sh`

### 12. Vercel MCP (official remote)
- **Does:** `https://mcp.vercel.com`: search Vercel docs, list projects/deployments, read deployment logs, web analytics.
- **Why:** "why did my deploy fail?" answered from real build logs. OAuth; access = your Vercel user permissions, so it's less safe than Supabase read-only: use a student/test team.
- **Install (verified writes `.mcp.json`):**
```bash
claude mcp add --scope project --transport http vercel https://mcp.vercel.com
```
  Then `/mcp` → vercel → Authenticate. **Do NOT use** the docs' Quick Setup `npx add-mcp https://mcp.vercel.com -g` (global); its project form would be `npx add-mcp https://mcp.vercel.com` without `-g` (not tested; prefer the native command above).
- Alternative needing no MCP: `npx vercel@latest docs search "<query>"` (no login, docs say).
- **Cleanup:** `claude mcp remove vercel --scope project`; clear auth in `/mcp`.

### 13. GitHub: `gh` CLI (default) or GitHub MCP read-only (optional)
- **Does:** PRs/issues/Actions from Claude.
- **Why:** for students, `gh` is already allow-listed in item 2 and needs no MCP; native `/ship` uses it. The MCP adds structured issue/PR/Actions reading.
- **Install (optional MCP, verified writes `.mcp.json`; read-only endpoint `/mcp/readonly` from the server docs):**
```bash
export GITHUB_PAT=<fine-grained token, repo-scoped>   # in your shell, never in the repo
claude mcp add --scope project --transport http github https://api.githubcopilot.com/mcp/readonly -H 'Authorization: Bearer ${GITHUB_PAT}'
```
  I confirmed the file keeps `${GITHUB_PAT}` literal, so the token is not committed. Whether Claude Code expands it in `headers` at runtime follows the MCP docs' `${VAR}` rule; not exercised against the live server.
- **Cleanup:** `claude mcp remove github --scope project`

### 14. Optional project-scoped skill packs (not in the default kit)
All of these stay **optional**. Superpowers is a plugin (project-scoped install; files still land in `~/.claude/plugins/`). The other packs use `npx skills add` **without `-g`**, which copies into `./.claude/skills/<name>` and writes `./skills-lock.json` only. Prefer native `/code-review` over `code-review-and-quality`. Claude Whiteboards is a mention only (claude.ai / Desktop; not the terminal). Skip Excalidraw in Claude Code; use Mermaid in markdown.
| Pack | Exact command | Notes |
|---|---|---|
| Superpowers (optional; the single planning pack) | `claude plugin marketplace add anthropics/claude-plugins-official --scope project` then `claude plugin install superpowers@claude-plugins-official --scope project` | Teach `/superpowers:brainstorming` and `/superpowers:writing-plans` first. Enablement is in the project; plugin files still land in `~/.claude/plugins/` (cleanup in `kit/README.md`). May already be present as `superpowers@synced` from claude.ai. Do not install a second planning pack next to it. |
| UI UX Pro Max (optional; design intelligence for student app UI) | `npx -y ui-ux-pro-max-cli init --ai claude` then delete extras (see notes) | The CLI has no single-skill flag. After init, keep only `.claude/skills/ui-ux-pro-max` and delete `banner-design`, `brand`, `design`, `design-system`, `slides`, and `ui-styling`. `design` and `slides` shadow native `/design` and `/slides`. Do NOT run `uipro init --ai claude --global`. (README suggests `npm install -g` for the CLI; npx avoids that.) |
| addyosmani/agent-skills (`code-review-and-quality`, optional only) | `npx skills add addyosmani/agent-skills --skill code-review-and-quality -a claude-code -y` (also `spec-driven-development`, `test-driven-development`) | Not the default review path; prefer native `/code-review`. Same CLI I tested; skill names from README, not individually run. Skip its `/plugin install` route (user-cache). |
- taste-skill (pick **either** it or UI UX Pro Max): `npx skills add https://github.com/Leonxlnx/taste-skill --skill design-taste-frontend -a claude-code -y` (verified project-scoped; needs Node 22+ and Chrome/Chromium; scanner showed Gen "Critical Risk", Snyk "Med Risk": review first).
- **Cleanup:** Superpowers: `claude plugin uninstall superpowers@claude-plugins-official --scope project` (and the cache steps in `kit/README.md`). Other packs: `npx skills remove <name>` or `rm -rf .claude/skills/<name> skills-lock.json`.

---

## Flagged: inherently writes to `~` or not fully project-scoped
| Item | Problem | Project-scoped alternative / verdict |
|---|---|---|
| `npx skills add ... -g` | `-g` = user-level (`--help` confirms) | Drop `-g`; default is project (verified) |
| `claude mcp add` (no `--scope`) | default `local` → `~/.claude.json` | Always `--scope project` |
| `/plugin install x` and `claude plugin install x` | default scope is **user** → `~/.claude/settings.json` | `claude plugin marketplace add <repo> --scope project` then `claude plugin install <plugin>@<marketplace> --scope project` writes `extraKnownMarketplaces` + `enabledPlugins` into `.claude/settings.json` (verified with `commit-commands@claude-plugins-official`). Plugin files still land in `~/.claude/plugins/`. Teammates must run the install once per clone. `plugin install --marketplace <src>` declares the marketplace in **user** settings even with `--scope project`: avoid. Uninstall: `claude plugin uninstall <p>@<m> --scope project` (leaves `extraKnownMarketplaces`; deleting `.claude/settings.json` clears it). |
| `/statusline` command | writes script to `~/.claude/` | Item 9 |
| `npx ctx7 setup`, `npx add-mcp ... -g` | user-level | Items 5, 12 |
| **rtk** (rtk-ai/rtk) | needs the `rtk` binary installed on the machine (brew / install script); `rtk init -g` patches the global hook. Quick-start docs say `rtk init` (no `-g`) is "CLAUDE.md instructions, no hook" for one project. | Skip for the classroom test. Not fully project-scoped; 60-90% saving is its own claim. |
| **claude-mem** | memory lives in `~/.claude-mem`, installer registers plugin/worker, opt-in cloud sync and default-on analytics | Not project-scopable. Skip. |
| **Graphify** (`graphifyy`) | CLI is a user-level tool (`uv tool install graphifyy`). `graphify install --project` (verified) writes `.claude/skills/graphify/`, `CLAUDE.md`, `.claude/CLAUDE.md` and PreToolUse hooks that call a bare `graphify` command | Partially OK: `python3 -m venv .venv && ./.venv/bin/pip install graphifyy && ./.venv/bin/graphify install --project`, and launch Claude with `PATH="$PWD/.venv/bin:$PATH" claude` or the hooks will error. Test last; code parsing is local (tree-sitter) per README. Cleanup `rm -rf .venv graphify-out .claude CLAUDE.md`. |
| Docs' bash-log hook example | logs to `~/.claude/bash.log` | Don't copy it |

## Suggested test order
**Round 1: safety and workflow, 30 min, zero accounts needed.** Items 1, 2, 3, 6, 9, 10 (copy the kit). Pass criteria: `cat .env` and `git push --force` are blocked with the hook message; CLAUDE.md plan-first rule lists files, Supabase/RLS, and how to verify, then waits for approval; statusline shows branch and cost; a notification fires on Stop.
**Round 2: connect to the real stack.** Items 4 (Supabase read-only, dev project), 5 (Context7), 12 (Vercel), then 7 (subagents), 11 (Prettier), 13 (`gh` first, GitHub MCP optional). Pass: "list my tables and tell me which lack RLS" works; "use context7" fixes a Next.js API question; "why did my last Vercel deploy fail?" reads logs.
**Round 3: heavier / optional.** Item 8 (Playwright verifies a UI change), then item 14 packs one at a time (Superpowers, then UI UX Pro Max *or* taste-skill, then agent-skills), then Graphify on a larger codebase. Watch context cost: `/context` after each.

## One-command cleanup (run at the repo root)
```bash
rm -rf .mcp.json .claude CLAUDE.md skills-lock.json task_plan.md findings.md progress.md .venv graphify-out && npm rm prettier 2>/dev/null; true
```
Then, because these are outside the repo: `claude mcp remove <name> --scope local` for any server accidentally added without `--scope project` (check `claude mcp list`); clear OAuth for supabase/vercel via `/mcp`; if a plugin was ever installed: `claude plugin uninstall <p>@<m> --scope project` and `claude plugin marketplace remove <m>`. Optional: `rm -rf ~/.cache/ms-playwright` if Playwright browsers were installed.
