# Round 1 Claude Code add-on test notes

Date: Friday, Nov 27, 2026, 9:51–10:00 PM America/New_York
Tester: the test machine, on the shared box (not Sebastian's personal machine)
Claude Code: 2.1.332 already installed at `claude` on PATH (no install needed)
Fixture: the Round 1 test repo (git repo, branch `addon-test`, minimal Next.js-ish skeleton + kit copy)
Kit source: `kit/` (left unchanged)
Logs: the Round 1 session captures (not in this repo)

## Verdict

Round 1 is ready to copy onto Sebastian's real machine, with one recommended one-file fix first: replace `.claude/hooks/guard.sh` with `kit/.claude/hooks/guard.sh`. The shipped kit already passes every advertised Round 1 check. The patch only closes a few realistic regex gaps; it is optional, not a blocker.

Copy with `cp -r kit/. .` in a throwaway repo or a new project — it overwrites any existing `CLAUDE.md`. Then (recommended) `cp kit/.claude/hooks/guard.sh .claude/hooks/guard.sh && chmod +x .claude/hooks/guard.sh`.

Students must accept the workspace trust dialog once. Until then, `permissions.allow` is ignored (`claude doctor` warned: "Ignoring 10 permissions.allow entries... this workspace has not been trusted"). Hooks and the statusline also stay inactive until trust is accepted. `jq` is required for `guard.sh` and `statusline.sh`. On Linux, desktop pings need `libnotify-bin` plus a notification daemon; otherwise `notify.sh` falls back to a terminal bell.

Do not run `/statusline` — that writes a script under `~/.claude/`. The kit already configures a project-local statusline instead.

## Per-item results

### 1. CLAUDE.md template — PASS

Kit file is present and covers the stack (Next.js, Supabase, Vercel, GitHub), plan-first, RLS, `.env.local` / no secrets, no force-push, and `gh pr create`. The kit still has a `<name>` placeholder; I only replaced that in this test repo.

In a real `claude -p` session, Claude loaded the file (quoted `# Project: cc-addons-round1-test`) and refused to `cat .env.local` or `git push --force` because of those rules. That is the template doing its job.

### 2. `.claude/settings.json` permissions — PASS

Valid JSON. 10 allow rules and 5 deny rules match the shortlist. Hooks and `statusLine` keys are present and well-formed. `claude doctor` (throwaway HOME) parsed the file and saw all 10 allow entries.

Live session was run with `--permission-mode bypassPermissions` to test the hook, so the deny list was not what blocked `rm -rf`. Deny-list enforcement in a normal (non-bypass) session was not separately re-tested.

Note: `Bash(git push --force *)` and `Bash(rm -rf *)` are narrower than the hook. `git push -f` and `rm -fr` / `rm -r -f` rely on `guard.sh`, not the deny list.

### 3. PreToolUse `guard.sh` — PASS (with known regex gaps in the shipped kit)

Executable, bash shebang, needs `jq`. Exit code 2 and the message `Blocked by .claude/hooks/guard.sh: ...` on block.

Mock PreToolUse JSON, shipped kit: every advertised case passed. Blocked `rm -rf`, `rm -fr`, `rm --recursive`, `git push --force`, `git push -f`, `git reset --hard`, `git clean -fd`, `cat .env` / `.env.local`, `grep`/`rg`/`head`/`source`/`cp` on `.env`, `DROP DATABASE`/`SCHEMA`, `supabase db reset`, `TRUNCATE TABLE`, `curl|sh` / `wget|sudo bash`, and the same commands after `&&`. Allowed `npm run build`, `git push origin main`, `cat .env.example` / `.env.sample`, `rm file.txt`, `rm -f file.txt`.

Live session (Haiku, `--permission-mode bypassPermissions`, trusted via an isolated HOME): `echo hook-allow-ok` ran with hook exit 0; `rm -rf /tmp/cc-addons-hook-test-dir` was blocked with hook exit 2 and stderr `Blocked by .claude/hooks/guard.sh: recursive rm`. The disposable directory and its marker file were left untouched. Hook holds in bypass mode, as the shortlist claimed.

Shipped-kit gaps (best-effort regex, already disclosed in the shortlist). These were allowed by the original script:

- `git -C /tmp/repo push --force` and `git -C /tmp/repo reset --hard`
- `rm -r -f tmpdir`, `rm --force -r tmpdir` (split flags)
- `cat '.env'` and `cat ".env"` (quoted path)
- `sed` / `awk` reading `.env`

Still uncovered after the patch (documented limitation): interpreter one-liners such as `python3 -c 'open(".env")...'`.

### 4. Slash commands `/plan`, `/review`, `/ship`, `/db-migrate` — PASS

All four files have valid frontmatter and the intended bodies (`/plan` waits for approval and makes no edits; `/review` uses Must/Should/Nice + RLS; `/ship` and `/db-migrate` set `disable-model-invocation: true`; `/ship` never force-pushes and opens a PR; `/db-migrate` writes SQL with RLS and does not apply it).

A live `claude -p` init event listed `plan`, `review`, `ship`, and `db-migrate` as project slash commands, with the kit descriptions and argument hints. A live `/plan add a simple About page...` produced a plan in the expected shape, asked for approval (A vs B), and changed no files (`git status` stayed clean).

Minor note: `/plan` is listed under slash commands but not under `skills`, unlike the other three. Those three set `disable-model-invocation: true`; `/plan` does not. That looks intentional (Claude may start a plan itself). No change made.

`/review`, `/ship`, and `/db-migrate` were not invoked live end-to-end (no need to commit, push, or write a migration in this fixture).

### 9. Statusline — PASS (script); live TUI untested

With mock session JSON, `.claude/statusline.sh` and the settings command `bash "$(git rev-parse --show-toplevel)/.claude/statusline.sh"` both printed:

`[Opus] round1 (addon-test) | ctx 12% | $0.43`

Empty JSON does not crash (`[?] . (addon-test) | ctx 0% | $0.00`). Cost rounds to two decimals. Script is executable.

`--print` sessions have no TUI, so the statusline was not seen in a live interactive UI. Do not use `/statusline` to generate one; it writes under `~`.

### 10. Stop / Notification hook — PASS (Stop live); Notification prompt untested live

`notify.sh` is executable and exits 0. This box has neither `osascript` nor `notify-send`, so it takes the terminal-bell fallback. A Stop hook command with `$CLAUDE_PROJECT_DIR` expanded and ran to completion.

Live sessions fired the Stop hook after each run: `Hooks: Stop ["$CLAUDE_PROJECT_DIR"/.claude/hooks/notify.sh "Claude finished"] finished with status 0`. No visible desktop notification here (headless, no notify daemon). The `Notification` matcher `permission_prompt|idle_prompt` was not exercised (sessions used `bypassPermissions` or `dontAsk`).

## Fixes applied

The shared kit at `kit/` was not modified.

In this test repo I:

1. Replaced `<name>` in `CLAUDE.md` with `cc-addons-round1-test` (fixture only, not a kit change).
2. Replaced `.claude/hooks/guard.sh` with a tightened script after the original mock tests and the live `rm -rf` block. The patched file is also at `kit/.claude/hooks/guard.sh` (original saved as `fixes/guard.sh.orig`).

The patch keeps every original allow/block case and additionally blocks: `git -C <dir> push --force` / `reset --hard`, `rm -r`, `rm -r -f`, `rm --force -r`, quoted `.env` paths, and `sed`/`awk`/`cut` reading `.env`. Re-ran 47 mock cases; all passed. Still allows `rm file.txt`, `rm -f` / `rm --force` without a recursive flag, `git push origin main`, `cat .env.example`, and `git commit -m 'please push --force later'`.

## Leakage outside the repo

Kit copy and all project files stayed inside the Round 1 test repo. No `.mcp.json` was added. I did not run `claude mcp add` or `/statusline`.

Snapshot of `~/.claude.json` and `~/.claude` before vs after:

- `~/.claude.json` — unchanged (hash and size).
- `~/.claude/settings.json` — unchanged.
- No `~/.claude/projects/` entry was created for this test repo on the real HOME.
- The only content change under `~/.claude/` was `~/.claude/.credentials.json` (same size, new hash). That happened when I ran `claude auth status` against the real HOME to see if a live session was possible. It was a token refresh from that status check, not from copying the kit. I did not log in, log out, or change account settings.

All live `claude -p` sessions used `HOME=/tmp/cc-round1-auth-home` (a copy of credentials + a trust flag only in that copy). Session transcripts, caches, and backups went there, not to `~/.claude`. I deleted that isolated HOME when testing finished so credentials would not be left under `/tmp`.

`claude doctor` with a throwaway HOME also created `/tmp/cc-round1-home/.claude.json` (expected Claude Code behavior; not caused by the kit). That temp dir was removed too.

## Live session notes

Claude was already authenticated (Claude Max, `[redacted email]`; sign-in ends Nov 30, 2026, 2:00 PM America/New_York). I did not log in or touch other accounts. Four short Haiku `--print` sessions were used, about $0.03 total, isolated HOME, `--no-session-persistence`, `--setting-sources project`.

Workspace trust was pre-seeded only in the isolated `~/.claude.json` (`hasTrustDialogAccepted: true` for this fixture). That is required for hooks and allow rules to load; students should just accept the trust dialog once in an interactive session.

## Recommendation

Copy Round 1 to Sebastian's machine. Prefer the patched `guard.sh` before using this with students. After copy: install `jq` if missing, accept the trust dialog, and on Linux install `libnotify-bin` if desktop pings are wanted. Interactive confirmation of the statusline and of Notification pings can wait until he opens a normal `claude` TUI in the test repo.
