> **Superseded.** This file is a stale copy of the Round 2 notes (it even opens with a Round 2 title). Use `results/round2/TEST-NOTES.md` as the current Round 2 write-up. This copy was left in the Round 3 Graphify reference repo and is not the Round 3 record — see `results/round3-graphify-retest/NOTES.md` and `results/FINAL-RESULTS.md`.
>
> Left in place for history; do not treat it as the latest test log.

# Round 2 Claude Code add-on test notes

Date: Saturday, Nov 28, 2026, 7:52–8:00 AM America/New_York
Tester: the test machine, on the shared box (not Sebastian's personal machine)
Claude Code: 2.1.332 at `claude` on PATH
Fixture: the Round 2 test repo (git repo, branch `addon-test`, updated kit copy plus a messy TS file and an RLS-gap migration)
Logs: the Round 2 captures (not in this repo)

Related kit patch (approved separately): `.claude/hooks/guard.sh` in `kit/` was replaced with the Round 1 tightened script; original saved as `guard.sh.orig`; short note in `kit/CHANGELOG.md`. Re-ran 47 mock PreToolUse cases against that kit copy: 47 pass, 0 fail. No other kit files were changed.

## Verdict

Round 2 install steps that stay inside the repo all work: project-scoped `.mcp.json` for Supabase (read-only URL), Context7, Vercel, and optional read-only GitHub MCP; kit subagents; project-local Prettier hook; `gh` CLI present as the default GitHub path.

Sebastian still needs to finish the OAuth / token steps on a real project for items 4 (Supabase), 12 (Vercel), and the optional GitHub MCP in item 13. Context7, the three subagents, the Prettier hook, and `gh` (binary only) do not need those sign-ins.

## Per-item results

### 4. Supabase MCP (read-only, project-scoped) — PASS (config); live use UNTESTED (needs auth)

Command used (placeholder ref, no login):

`claude mcp add --scope project --transport http supabase "https://mcp.supabase.com/mcp?project_ref=YOUR_PROJECT_REF&read_only=true&features=database,docs"`

Wrote only the Round 2 test repo's `.mcp.json`. Entry matches the shortlist shape, including `project_ref=YOUR_PROJECT_REF`, `read_only=true`, and `features=database,docs`. `claude mcp list` / `claude mcp get supabase` report scope **Project config (shared via .mcp.json)** and status **⏸ Pending approval**. A live `--print` session then reported `supabase` as `status: "needs-auth"`, `source: "project"`. Debug: "No token data found". I did not run `claude mcp login` or complete OAuth.

Sebastian must: put a real dev `project_ref` in the URL, accept the workspace trust / `.mcp.json` approval dialog, and authenticate via `/mcp`. Then retest "list my tables and tell me which lack RLS".

### 5. Context7 docs MCP — PASS

`claude mcp add --scope project context7 -- npx -y @upstash/context7-mcp` wrote a stdio entry (`npx -y @upstash/context7-mcp`) into the same project `.mcp.json`. Listed as project-scoped, pending approval until a session starts it.

Live session 1 (project `.mcp.json`): Context7 v4.9.1 connected over stdio in 3.6s; tools `mcp__context7__resolve-library-id` and `mcp__context7__query-docs` were found. The resolve call was denied only because that session used `--permission-mode dontAsk`. Cost $0.010.

Live session 2 (same server, `--permission-mode bypassPermissions`, `--strict-mcp-config` so account connectors were not loaded): Context7 connected; resolve + query-docs both succeeded; answer cited Context7 library `/vercel/next.js` and Next.js docs paths (`docs/01-app/03-api-reference/03-file-conventions/page.mdx`, version-15 upgrade guide) for async `searchParams` on an App Router server page. Cost $0.003. No account required.

### 12. Vercel MCP — PASS (config); live use UNTESTED (needs auth)

`claude mcp add --scope project --transport http vercel https://mcp.vercel.com` wrote the expected project entry. `claude mcp list` / `get` show project scope and pending approval. Live session: `status: "needs-auth"`, `source: "project"`. Debug: "No token data found". I did not authenticate.

Sebastian must: approve the server and authenticate via `/mcp`, then retest "why did my last Vercel deploy fail?" against a test team (the shortlist notes this MCP is as powerful as the signed-in Vercel user, so not read-only).

### 7. Subagents — PASS

Kit files are well-formed (`code-reviewer` and `supabase-rls-auditor` inherit, `test-runner` uses `model: haiku`, all are non-mutating). A live Haiku session listed all three in `agents` and launched them with the Agent tool: `subagent_stats` spawned 3, completed 3, failed 0 (`supabase-rls-auditor`, `test-runner`, `code-reviewer`).

The RLS auditor flagged the fixture migration (policy `using (true)`, no `enable row level security`). The test-runner ran `npm test` and `npm run lint` (stubs) and attempted `npx tsc --noEmit`. The code-reviewer returned Must/Should/Nice lists. Cost $0.010. No files were edited by the agents.

Caveat: in this skeleton, TypeScript is not a dependency, so `npx tsc --noEmit` downloaded the deprecated npm package `tsc@2.0.4` into the npm cache. In a real Next.js app, `typescript` is already installed. Worth telling students not to rely on bare `npx tsc` in an empty repo. I did not change the kit agent.

### 11. PostToolUse Prettier hook — PASS

`npm i -D prettier` (no `-g`) added `prettier@^3.10.1` under `devDependencies` only. `node_modules/.bin/prettier` is present; no global prettier on PATH. `.claude/settings.json` already points PostToolUse `Edit|Write` at `format.sh`.

Mock PostToolUse JSON: hook exit 0; `src/app/messy.ts` was reformatted. Empty `file_path` exits 0. Missing prettier (wrong `CLAUDE_PROJECT_DIR`) exits 0 and leaves the file alone.

Live session: Write tool saved exactly `export const    x:number=1` to `src/app/pretty-test.ts`. Hook `PostToolUse:Write .../format.sh` finished with status 0 (176ms). File on disk is `export const x: number = 1;`. Cost $0.002.

### 13. `gh` CLI default / optional read-only GitHub MCP — PASS (`gh` binary); MCP config PASS; live GitHub use UNTESTED (needs token / `gh auth`)

`gh` 2.103.0 is already on the box. `gh auth status`: not logged into any GitHub host. I did not run `gh auth login`. Item 2 already allow-lists `Bash(gh pr *)` and `Bash(gh issue *)`; `/ship` uses `gh pr create`.

Optional MCP, no token exported:

`claude mcp add --scope project --transport http github https://api.githubcopilot.com/mcp/readonly -H 'Authorization: Bearer ${GITHUB_PAT}'`

`.mcp.json` kept the literal `${GITHUB_PAT}` (safe to commit). `claude mcp list` warned "Missing environment variables: GITHUB_PAT". Live session: `github` `status: "failed"` because the header referenced an unset env var. I did not set a PAT or sign in.

Sebastian must: either `gh auth login` (default path) or export a fine-grained repo-scoped `GITHUB_PAT` in the shell (never in the repo) and approve the GitHub MCP server.

## Fixes applied this turn

- Kit: tightened `guard.sh` as approved; backup `guard.sh.orig`; `CHANGELOG.md`. Mock retest 47/47.
- Round 2 fixture only: `npm i -D prettier`, `.mcp.json` with the four servers, plus test files. No other kit edits. No agent/hook source fixes required.

## Leakage

Before/after hashes of `~/.claude.json`, `~/.claude/.credentials.json`, `~/.claude/settings.json`, and the full `~/.claude` file tree were unchanged. No `~/.claude/projects/` entry for this repo. MCP servers were added with `--scope project` under `HOME=/tmp/cc-round2-mcp-home`; temp `~/.claude.json` had no MCP servers (only a starter Claude state file).

Live sessions used `HOME=/tmp/cc-round2-auth-home` (credentials copied there, trust seeded only in that copy). Both temp HOMEs were deleted after testing so credentials were not left under `/tmp`.

`npm i -D prettier` may have used the normal `~/.npm` cache; the shortlist already treats that as acceptable. I did not install prettier globally.

## Cost

Four short Haiku `--print` sessions, about **$0.025** total:

| Session | Cost (USD) |
|---|---|
| Context7 first try (`dontAsk` denied the tool) | 0.010 |
| Context7 successful docs query | 0.003 |
| Three subagents | 0.010 |
| Prettier hook Write | 0.002 |

Already signed in as Claude Max (expires Mon, Nov 30, 2026, 2:00 PM America/New_York). No new login.

## What Sebastian needs to sign in to finish

- **Supabase MCP (item 4):** real `project_ref` + `/mcp` OAuth (use a dev project).
- **Vercel MCP (item 12):** `/mcp` OAuth (use a student/test team).
- **GitHub (item 13):** `gh auth login`, and/or a shell `GITHUB_PAT` for the optional read-only MCP.
- Also accept workspace trust and approve the `.mcp.json` servers once in an interactive `claude` session. Replace `YOUR_PROJECT_REF` before committing the Supabase URL if this config is reused outside the throwaway repo.

---

# Update: OAuth completed and live read-only queries (Sat Nov 28, 2026, 8:30–8:40 AM America/New_York)

Sebastian finished both OAuth flows in the box browser: Supabase (GitHub sign-in, org "[redacted Supabase org]", read-only scopes) and Vercel (team "[redacted GitHub user]'s projects", project `claude-bootcamp-day-2`; Vercel granted **read/write** team permissions). `gh` is logged in as `[redacted GitHub user]`.

## (1) Confirmation and tmux cleanup — PASS

Tmux session `cc-round2-oauth`:

- `supabase-login` pane: `Authenticated with "supabase". Its tools are now available in Claude Code.` Process exited 0 at 8:30:54 AM America/New_York.
- `vercel-login` pane: `Authenticated with "vercel". Its tools are now available in Claude Code.` Process exited 0 at 8:32:12 AM America/New_York.

`clean-env.sh claude mcp get`:

- supabase — **✔ Connected** (project `.mcp.json`, URL `https://mcp.supabase.com/mcp?read_only=true&features=database,docs`)
- vercel — **✔ Connected** (project `.mcp.json`, URL `https://mcp.vercel.com`)
- context7 — **✔ Connected**
- github without `GITHUB_PAT` — failed (header badly formatted). With `GITHUB_PAT` set only in that process environment (from `gh auth token`, never written to a file) — **✔ Connected** (URL `https://api.githubcopilot.com/mcp/readonly`, header still the literal `${GITHUB_PAT}` in `.mcp.json`).

The tmux session `cc-round2-oauth` was then killed. Callback listeners on `127.0.0.1:51894` and `127.0.0.1:61663` are gone. Captures are under the Round 2 OAuth captures (not in this repo) and `capture-vercel-after-auth.txt`.

Supabase URL remains without a `project_ref` (placeholder was dropped earlier): `https://mcp.supabase.com/mcp?read_only=true&features=database,docs`.

## (2) Live read-only queries

### Claude Code account login — BLOCKER

A tool-name scan with `clean-env.sh claude -p` (Haiku) connected both MCP servers in the init event, then failed the model call: `Failed to authenticate: OAuth session expired and could not be refreshed`. `claude auth status` (clean env) now says: `Login: Expired — log in again` for `[redacted email]` (Max). I did not start a new Claude account login or open a browser.

After the MCP OAuth writes, `~/.claude/.credentials.json` has `claudeAiOauth.accessToken` / `refreshToken` empty and `expiresAt: 0`. I cannot restore the previous file (we hashed it before OAuth but did not keep a content backup). Live `claude -p` queries cannot run until Sebastian re-authenticates Claude Code, ideally with the clean-env launcher or a normal box terminal (this agent's inherited env, including `CLAUDE_LOGIN_CODE`, makes `claude`/`gh` look logged out).

### 4. Supabase live query — FAIL (MCP connected; LLM query not run)

Would have listed projects/tables and flagged missing RLS, read-only only. Init (before the auth error) showed only these Supabase tools: `execute_sql`, `list_extensions`, `list_migrations`, `list_tables`, `search_docs`. There is **no `list_projects`** with `features=database,docs` and no `project_ref`. We could not pin a project ref from a live list. After Claude Code login is restored, retry `list_tables` (and `execute_sql` only for SELECTs if needed). Then we can add `project_ref` once a ref is known.

### 12. Vercel live query — FAIL (MCP connected; LLM query not run)

Would have listed projects and the latest deployment / build-log summary for `claude-bootcamp-day-2`, with no deploys or settings changes. The Vercel MCP tool list is large and includes many **write** tools (`create_deployment`, `create_project`, `create_project_env`, `edit_project_env`, `update_project`, `buy_domain`, etc.). For the retry, whitelist only reads, for example: `mcp__vercel__list_projects`, `mcp__vercel__get_project`, `mcp__vercel__list_deployments`, `mcp__vercel__get_deployment`, `mcp__vercel__list_deployment_events`, `mcp__vercel__get_runtime_logs`. Do **not** use `--permission-mode bypassPermissions` without that allowlist. The OAuth grant is team read/write, so the allowlist matters.

### 13. GitHub — PASS (`gh` list); MCP connected; MCP tool call not run (same Claude login blocker)

`gh repo list [redacted GitHub user] --limit 5` (clean env) returned **one** repo:

- `[redacted private GitHub repo]` — private, [redacted private GitHub repo], last updated Sunday, Nov 8, 2026, 1:52 PM America/New_York

GitHub MCP: `GITHUB_PAT=$(gh auth token)` was exported only in a subshell for `claude mcp get` / `list`, never written to a file, and unset afterward. Server status: **✔ Connected**. I did not run a Claude `-p` MCP call to list repos, because the Claude Code user session is expired. No writes.

## (3) Cost

This update: **$0**. The Haiku tool-scan session failed at account auth after MCP init (`total_cost_usd` 0). No further `-p` sessions were started.

## (4) Cleanup list (outside the throwaway repo)

These are on the real HOME and should be removed or restored when the test is over. Do not print token values.

1. **`~/.claude/.credentials.json`** — now holds **Supabase and Vercel MCP OAuth access + refresh tokens** (Supabase entry also has a `clientSecret` field). This is the important secret file. Also, Claude Max `claudeAiOauth` access/refresh appear empty and login is expired — Sebastian will need `claude auth login` again (that will rewrite this file). Hash changed from the pre-OAuth snapshot.
2. **`~/.claude.json`** — added project the Round 2 test repo with `hasTrustDialogAccepted: true`. Pre-OAuth hash `11e1498f…`; current hash `37012381…`. To clean: delete that project key only (keep the local bin directory).
3. **`~/.claude/settings.json`** — `enabledMcpjsonServers` was added (`context7`, `supabase`, `vercel`, `github`). Restore from the Round 2 OAuth captures (not in this repo) (theme/tui only) if you do not want those names enabled at user scope.
4. **`~/.claude/backups/.claude.json.backup.1795872482111`** — backup written when `.claude.json` was edited. An older backup (`…1795305147401`) disappeared from the tree (likely rotation).
5. **`~/.config/gh/`** — already had `[redacted GitHub user]` from earlier; this update did not add a new GitHub login. Leave it unless you want to log `gh` out separately (`gh auth logout`).

Inside the repo (not `~`, but test leftovers): `.mcp.json`, `.claude/settings.local.json` (`enableAllProjectMcpServers` / enabled server names), `package.json` / `package-lock.json` (prettier), `src/app/pretty-test.ts`, `TEST-NOTES.md`, `node_modules/`.

## Next step

Re-authenticate Claude Code in a **clean** environment (normal box terminal, or `.../oauth/clean-env.sh claude auth login --no-browser`), then rerun the read-only `-p` queries with the Vercel allowlist above. Do not start that login from this agent unless Sebastian asks.

---

# Update: after Claude re-login, live read-only queries (Sat Nov 28, 2026, 8:38–8:42 AM America/New_York)

Claude Code was signed in again. In a clean env, `claude auth status` showed logged in as `[redacted email]` (Claude Max / claude.ai). Sign-in ends Monday, Dec 28, 2026, 6:03 AM America/New_York.

## MCP tokens after re-login — survived (did not start new OAuth)

`clean-env.sh claude mcp list` / `mcp get`:

- supabase — **✔ Connected** (same project URL: `https://mcp.supabase.com/mcp?read_only=true&features=database,docs`)
- vercel — **✔ Connected** (`https://mcp.vercel.com`)
- context7 — **✔ Connected**
- github without `GITHUB_PAT` — failed (Authorization header badly formatted / missing env). Expected.

`~/.claude/.credentials.json` now has **both** `claudeAiOauth` (access + refresh present) **and** `mcpOAuth` entries for supabase and vercel (access + refresh present; Supabase entry still has a `clientSecret` field). Credentials hash was unchanged across the live `-p` sessions this update (`57b0dd657ee7…`).

Token expiry timestamps in that file (America/New_York; values only, no secrets):

- Claude access token: Saturday, Nov 28, 2026, 4:37 PM (refreshable; refresh ends Dec 28, 6:03 AM)
- Supabase MCP access token: Sunday, Nov 29, 2026, 8:30 AM (refresh present)
- Vercel MCP access token: Saturday, Nov 28, 2026, 9:32 AM (refresh present; this is soon)

### Credentials-file gotcha (shortlist finding)

MCP OAuth and the Claude Code user login share `~/.claude/.credentials.json`. Completing the Supabase/Vercel `claude mcp login` flows earlier **cleared** `claudeAiOauth` (empty access/refresh, `expiresAt: 0`) and broke `claude -p` with `OAuth session expired and could not be refreshed`.

After Sebastian re-logged in to Claude Code, the **MCP tokens were still there** and both servers stayed ✔ Connected. In this test the overwrite was **one-way**: MCP login wiped the Claude login; Claude re-login did **not** wipe the MCP tokens. They can coexist in the same file. Students should still expect to re-authenticate Claude after MCP OAuth, then immediately run `claude mcp get` to confirm the MCP logins survived. I did not start a new MCP OAuth this update.

## Per-item live results

### 4. Supabase live query — PARTIAL (MCP connected; table/RLS audit not completed)

Haiku `--print`, clean env, `--strict-mcp-config` with only the Supabase server, `--allowedTools` limited to `list_tables`, `list_migrations`, `list_extensions`, `search_docs`, and `--disallowedTools` including `execute_sql`. `execute_sql` was not called. No writes.

`list_tables` was attempted and **failed validation**: it requires a `project_id` / ref that is exactly 20 lowercase letters, and the error says to copy that ref from `list_projects`. With `features=database,docs` and no `project_ref` in the MCP URL, **`list_projects` is not an available tool**, so this is a catch-22. The model did not guess a ref. No tables or RLS status could be reported.

To finish this item later: pin a real 20-character `project_ref` in the project `.mcp.json` URL (or enable whatever feature exposes `list_projects`), then rerun `list_tables` only. Do not start a new OAuth unless `mcp get` later shows Needs authentication.

### 12. Vercel live query — PARTIAL (MCP connected; target project not found)

Haiku `--print`, clean env, `--strict-mcp-config` with only the Vercel server. `--allowedTools` was the eight read tools (`list_teams`, `get_team`, `list_projects`, `get_project`, `list_deployments`, `get_deployment`, `list_deployment_events`, `get_runtime_logs`). `--disallowedTools` listed the other **276** Vercel tools plus Write/Edit/Bash. The session init showed only those eight Vercel tools. No deploys, env, domain, or settings changes.

What came back (no secrets):

- **Teams:** one team visible — "[redacted GitHub user]'s projects" (slug `[redacted-vercel-team]`).
- **Projects:** `list_projects` with search `claude-bootcamp-day-2`, and `list_projects` with that team id and no search, both returned **zero** projects.
- **Deployments:** `list_deployments` for that team returned **zero**.
- Follow-up `get_project` with `idOrName=claude-bootcamp-day-2` and the same team id: **404 not_found** (`GET /v9/projects/{idOrName}`). Stopped there; no build log.

So the MCP login works and can see the team from the OAuth grant, but this login cannot see a project named `claude-bootcamp-day-2`. It may live under a different team or account, have a different name or `prj_…` id, or the grant may not include project list access. Worth checking in the Vercel dashboard; no further API probing was done.

The allowlist mattered: the OAuth grant is team **read/write**, and the unfiltered Vercel MCP tool list includes many write tools.

### 13. GitHub MCP live query — PASS

`gh` is still logged in as `[redacted GitHub user]` when run with the test machine's real home (`HOME`) (scopes `gist`, `read:org`, `repo`). `gh repo list [redacted GitHub user] --limit 5` returned one repo: `[redacted private GitHub repo]` (private), last updated Sunday, Nov 8, 2026, 1:52 PM America/New_York.

GitHub MCP: `GITHUB_PAT` was taken from `gh auth token` and passed only in the process environment for `claude mcp get` and the `-p` sessions. It was never written to a file. `.mcp.json` still has the literal `Bearer ${GITHUB_PAT}` header. Status with the PAT: **✔ Connected** (`https://api.githubcopilot.com/mcp/readonly`).

First `-p` attempt (no `--allowedTools`) connected the server, then `search_repositories` was **permission-denied**. Retry with `--allowedTools` `search_repositories`, `get_me`, and `list_repository_collaborators` succeeded. One read call: `search_repositories` query `user:[redacted GitHub user]`, `perPage=5`. Result matched the CLI: **`[redacted private GitHub repo]` (private)**. No writes, stars, or other changes. The PAT was unset after the sessions.

Note: this agent's inherited shell can still have `HOME` / `XDG_CONFIG_HOME` pointed at leftover `/tmp/cc-round2-auth-home`, which makes bare `gh auth status` look logged out even though `~/.config/gh` is valid. Always use a clean env with the test machine's real home (`HOME`).

## Cost (this update)

Five short Haiku `--print` sessions, about **$0.015** total:

| Session | Cost (USD) |
|---|---|
| Supabase `list_tables` (blocked on missing project ref) | 0.002926 |
| Vercel list teams / projects / deployments | 0.004326 |
| Vercel `get_project` follow-up | 0.003143 |
| GitHub search (denied, no allowlist) | 0.002350 |
| GitHub search (success with allowlist) | 0.002266 |

Round 2 Haiku total so far, including the earlier Context7 / subagent / Prettier sessions (~$0.025): about **$0.040**. The failed tool-scan before re-login was $0.

## Updated cleanup list (outside the throwaway repo)

These are on the real HOME (or `/tmp`) and should be removed or restored when the test is over. Do not print token values.

1. **`~/.claude/.credentials.json`** — holds the Claude Max login **and** Supabase/Vercel MCP OAuth access + refresh tokens (Supabase also has a `clientSecret` field). This is the important secret file. Current hash `57b0dd657ee7…` (changed by MCP OAuth, then by Claude re-login; unchanged during the live queries). To clean MCP logins later, remove the `mcpOAuth` supabase/vercel entries or log those servers out; do not delete the whole file if you want to keep the Claude login.
2. **`~/.claude.json`** — still has project the Round 2 test repo with `hasTrustDialogAccepted: true`. Hash moved again during this update (cache / startup fields), current `ce22d960e2ae…`. To clean: delete that project key only (keep the other existing project entry).
3. **`~/.claude/settings.json`** — unchanged this update: `enabledMcpjsonServers` is `context7`, `supabase`, `vercel`, `github`. Restore from the Round 2 OAuth captures (not in this repo) (theme/tui only) if you do not want those names enabled at user scope. Hash `51488c40edc8…`.
4. **`~/.claude/backups/`** — includes `.claude.json` backups from this morning at 8:28, 8:37, and 8:39 AM America/New_York, plus older Nov 22 backups. Review before deleting; they may contain config, not necessarily tokens.
5. **`~/.claude/projects/-workspace-cc-addons-test-round2/`** — created around these sessions (currently an empty `memory/` dir). Safe to delete that project folder only. Do not touch the other `~/.claude/projects/` entries (pre-existing).
6. **`~/.config/gh/`** — still the existing `[redacted GitHub user]` login; this update did not add a new GitHub login and did not write a PAT file. Leave it unless you want to log `gh` out separately (`gh auth logout`).
7. **`/tmp/cc-round2-auth-home/`** — leftover temporary HOME from earlier testing (small `.claude.json` with a user/machine id, changelog cache, empty sessions dir, `gh` device-id). No `credentials.json` or `hosts.yml` token copy found there. Delete the tree when done.

Inside the repo (not `~`, but test leftovers): `.mcp.json`, `.claude/settings.local.json`, `package.json` / `package-lock.json` (prettier), `src/app/pretty-test.ts`, `TEST-NOTES.md`, `node_modules/`, and captures under the Round 2 captures (not in this repo) (including `oauth/` URL logs and live session transcripts — those should not contain tokens; the GitHub header in transcripts is the unsubstituted `${GITHUB_PAT}` form).

The tmux session `cc-round2-oauth` was already killed in the previous update.

## Remaining gaps

- Supabase table/RLS audit still needs a 20-character `project_ref`.
- Vercel deployment status for `claude-bootcamp-day-2` still needs the project to be visible to this MCP login (confirm name/team in the dashboard, or a `prj_…` id).
- No new OAuth should be started unless `claude mcp get supabase|vercel` later shows Needs authentication.

---

# Update: read-only account inventory (Sat Nov 28, 2026, 8:48–8:51 AM America/New_York)

Sebastian asked for a strictly read-only inventory of what exists in his accounts. Vercel was skipped (he is checking the dashboard separately).

## GitHub (`[redacted GitHub user]`) — done via `gh` in a clean env (the test machine's real home (`HOME`))

- Account created Monday, Aug 18, 2025, 8:06 PM EDT (America/New_York).
- **Repos:** 1 (includes private; no forks or archived repos). Confirmed with both `gh repo list [redacted GitHub user] --limit 1000` and `GET /user/repos?affiliation=owner`.
  - `[redacted private GitHub repo]` — private, no description, TypeScript, not a fork, not archived. Created Sunday, Nov 8, 2026, 1:51 PM EST (America/New_York). Last push Sunday, Nov 8, 2026, 1:52 PM EST (America/New_York). [redacted private GitHub repo]
- **Orgs:** none. `GET /user/orgs`, `GET /user/memberships/orgs`, and GraphQL `viewer.organizations` all returned empty, so there are no org-owned repos to list.
- **Gists:** 0 (public 0, secret 0). GraphQL `viewer.gists(privacy: ALL)` totalCount is 0; `GET /gists` and `GET /users/[redacted GitHub user]/gists` also returned empty lists. (`GET /user/gists` returned 404; the other endpoints were used for the count. An earlier misread of that 404 JSON as "3 gists" was wrong.)
- No writes. Token scopes used: `gist`, `read:org`, `repo`. Cost: $0.

## Supabase — stopped (URL change requires re-auth; no OAuth started)

Temporarily changed the project `.mcp.json` (and the standalone Round 2 MCP captures (not in this repo)) from:

`https://mcp.supabase.com/mcp?read_only=true&features=database,docs`

to:

`https://mcp.supabase.com/mcp?read_only=true&features=account,database,docs`

`read_only=true` is unchanged. After the change, `clean-env.sh claude mcp get supabase` (and `mcp list`) showed **! Needs authentication**. Per instructions I did **not** start OAuth and did **not** run a `claude -p` inventory. No orgs, projects, tables, RLS, edge functions, or storage buckets were listed. The URL was **left** with the `account` feature so a later re-auth can unlock `list_organizations` / `list_projects`. No project ref can be pinned yet.

## Vercel

Skipped as requested.

## Cost

This update: **$0** (GitHub was `gh` only; Supabase stopped before any Haiku session).

---

# Update: Supabase account inventory after re-auth (Sat Nov 28, 2026, 8:53–8:55 AM America/New_York)

Sebastian approved the new Supabase MCP OAuth (org "[redacted Supabase org]", read-only scopes). Callback hit localhost:50283 and the tmux pane showed "Authenticated with supabase" (exit 0). Session `cc-round2-supabase-reauth` was then killed.

## Confirmation

- `clean-env.sh claude mcp get supabase`: **✔ Connected**, URL `https://mcp.supabase.com/mcp?read_only=true&features=account,database,docs`.
- Claude login **survived** this MCP OAuth. `claude auth status` still shows Max / `[redacted email]`, sign-in ending Monday, Dec 28, 2026, 6:03 AM EST (America/New_York). `claudeAiOauth` access and refresh are present (access expires Saturday, Nov 28, 2026, 4:37 PM EST, refreshable). This differs from the first MCP login, which had emptied `claudeAiOauth`.

`~/.claude/.credentials.json` now has **two** supabase `mcpOAuth` entries: the earlier `features=database,docs` token (expires Sunday, Nov 29, 2026, 8:30 AM EST) and the new `features=account,database,docs` token (expires Sunday, Nov 29, 2026, 8:53 AM EST). Both have access + refresh (and a `clientSecret` field). Current hash `0247682afef055cd…`.

## Inventory (Haiku `--print`, read-only allowlist)

Allowed: `list_organizations`, `get_organization`, `list_projects`, `get_project`, `list_tables`, `list_extensions`, `list_migrations`, `list_edge_functions`, `list_storage_buckets`. Disallowed: `execute_sql`, `apply_migration`, and other write tools. Visible tools in the session did **not** include edge-function or storage-bucket list tools. No write tools were called.

- **Org:** [redacted Supabase org] (id/slug `[redacted-org-id]`), plan free (`tier_free`).
- **Projects:** two, both `INACTIVE` (paused). Neither was restored or unpaused. Deeper table/RLS/function/bucket inspection was skipped.

| Name | Ref | Region | Status | Created (America/New_York) |
|---|---|---|---|---|
| [redacted GitHub user]'s Project - Claude Bootcamp day 1 | [redacted-project-ref] | us-west-2 | INACTIVE | Tuesday, Mar 3, 2026, 12:00 PM EST |
| claude-bootcamp-day-2 | [redacted-project-ref] | us-west-2 | INACTIVE | Wednesday, Mar 4, 2026, 12:25 PM EST |

Both report Postgres 17.6.1.063, GA channel. There is **not** exactly one active project, so no `project_ref` was pinned. Tables, RLS, edge functions, and storage buckets were not listed.

## Cost

This inventory session: **$0.00311**.

## Cleanup additions

- `~/.claude/.credentials.json` — new supabase MCP token for the `account,database,docs` URL (old supabase + vercel + Claude login entries remain).
- Under the Round 2 captures (not in this repo): `live-supabase-inventory.stdout`, `mcp-get-supabase-after-account-auth.txt`, `auth-status-after-account-auth.txt`, and in `oauth/`: `supabase-auth-url-account.txt`, plus updated `opened-urls.log` / `auth-urls.txt`.
