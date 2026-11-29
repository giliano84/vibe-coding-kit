# Native overlap: kit add-ons vs Claude Code 2.1.332 built-ins

**For:** Sebastian Gili, and for aligning the Notion catalog with AIda and Claude  
**When:** Saturday, Nov 28, 2026 (America/New_York)  
**CLI under test:** Claude Code **2.1.332**, installed on the test machine (native binary `bin/claude.exe`, package date Nov 25, 2026). Official changelog date for 2.1.332: November 25, 2026.  
**Kit:** `kit/`  
**Scope:** read-only except this report and a throwaway probe under `/tmp/cc-native-overlap-probe` (deleted or left as trash; not the kit, not the lab repos).

The short version: **yes, some of the kit “skills” are now native, and two of the four slash-command names clash.** Anthropic shipped a real `/review` (alias of bundled `/code-review`) and a real `/ship` (beta bundled skill) recently. That should change the student kit and what Claude stores in Notion.

---

## AIda’s claims, checked against 2.1.332 and the docs

| Claim | Verdict | Notes |
|---|---|---|
| `/code-review` is a bundled skill with aliases `/review` and `/ship:review`, plus `/ultrareview`, `--fix` and `--comment`. | **Confirmed, with one nuance** | Official commands reference marks `/code-review` as a Skill, lists `/review` as its alias, and lists `/ship:review` as “Alias for `/code-review`”. `--fix` and `--comment` are documented flags. `/ultrareview` is documented as an alias of **`/code-review ultra`** (the deep cloud review), not a general alias of every `/code-review` invocation. In a live 2.1.332 `claude -p` init, `code-review` is `builtin: true` with `"aliases": ["review"]`, and `ultrareview` is a separate `builtin: true` entry. `/review` became an alias of `/code-review` in **v2.1.223**, GitHub release published 2026-08-06T00:52:37Z (**Aug 5, 2026, 8:52 PM ET**). |
| `/ship` is a bundled beta skill since Nov 23, 2026 (commit, push, open a PR, review, watch CI). `/steward` exists too. Custom skills named `ship`, `ship-local` or `steward` are not loaded where the bundled `/ship` is available. | **Confirmed, with a date nuance and a print-mode exception** | Official commands reference marks `/ship` and `/steward` as Skills. `/ship` can commit and push, open a GitHub PR, run `/code-review`, then watch the PR and push fixes. The skill behind `/ship` is named `ship-local` (`skillOverrides` / 2.1.332 binary: `F_e="ship-local"`). Docs require **Claude Code v2.1.330 or later**. 2.1.330’s official changelog date is **November 20, 2026** (GitHub release 2026-11-20T22:32:56Z, **5:32 PM ET**). The public announcement “Introducing Claude Ship” is **November 23, 2026** (Anthropic article, still labeled beta; ClaudeDevs post that day; 9to5Mac dated Nov 23, 2026, 12:32 pm PT / **3:32 PM ET**). The public GitHub `CHANGELOG.md` for 2.1.330 and 2.1.331 has **no “Added /ship” line** — so Nov 23 is the announcement date, and v2.1.330 is the documented minimum version, not a changelog “added on” line. Name reservation is documented in [Resolve skills that share a name](https://code.claude.com/docs/en/skills#resolve-skills-that-share-a-name) and present in the 2.1.332 binary: `A custom /${name} isn't loaded, because Claude Code has a built-in command of that name. To use the custom one, rename it, then restart Claude Code.` The built-in `/ship` “starts only from a line that you type, not from claude -p or a program.” **Live exception:** in `claude -p` on 2.1.332, bundled `/ship` / `/steward` / `/ship:review` are **absent** from the command list, and the kit’s project `/ship` **is** listed. Interactive TUI behavior was not typed-out in this pass; the docs apply “where `/ship` is available.” |
| `/security-review` is built in. | **Confirmed** | Listed in the official commands reference (Purpose is not prefixed “Skill.”). Live 2.1.332 init marks it `builtin: true`: “Complete a security review of the pending changes on the current branch.” Docs: reviews the diff vs origin’s default branch for injection, auth issues, and data exposure; needs an `origin` remote. |
| `/plan` is built in, and a project skill with the same name replaces it in terminal sessions. | **Confirmed** | Official commands reference: `/plan [description]` “Enter plan mode directly from the prompt.” Plan mode is also `Shift+Tab` / `--permission-mode plan` ([permission modes](https://code.claude.com/docs/en/permission-modes)). Skills docs: in a local terminal session, “your skill replaces the built-in command, but not its aliases.” Custom `.claude/commands/` files “keep working” and have been merged into skills. Live 2.1.332 `claude -p` lists only the kit entry: `plan` — “Plan a feature before writing code (no edits) **(project)**”; there is no second builtin `plan` row. A Round 1 live `/plan` on this same version (Nov 27) followed the kit prompt and edited no files. `plan` appears in `slash_commands` but **not** in the `skills` array (unlike `review` / `ship` / `db-migrate`). Whether `Shift+Tab` still enters native plan mode when the `/plan` command is replaced is **unverified**. |
| `/ultraplan` has been removed. | **Confirmed** | Official page [Ultraplan is no longer available](https://code.claude.com/docs/en/ultraplan). Commands table: “Removed. Use plan mode instead.” GitHub `CHANGELOG.md` under **2.1.222**: “Removed ultraplan feature.” GitHub release **v2.1.222** published 2026-08-04T22:39:55Z (**Aug 4, 2026, 6:39 PM ET**). Not present in today’s 2.1.332 `slash_commands` list. Leftover `/ultraplan` strings still exist in the 2.1.332 binary; that is not evidence it still runs. |
| `/simplify`, `/batch`, `/loop`, `/debug` and `/doctor` are bundled. | **Confirmed** | All five are in the official commands reference and marked **Skill**. Live 2.1.332 init lists `simplify` as `builtin: true`, and `batch`, `debug`, `doctor`, `loop` among skills / slash commands. |
| There is no native `db-migrate` or deploy step. | **Confirmed for slash-command names** | No `/db-migrate` and no `/deploy` in the official all-commands table (128 entries). Live 2.1.332 init has `db-migrate` only as the kit’s **(project)** command. `/deploy` strings in the binary match the docs’ example of converting `.claude/commands/deploy.md` into a skill, not a listed built-in. Related natives that are not a hosting deploy: `/ship` (git / PR / watch) and `/autofix-pr` (cloud session that fixes CI and review comments). |

---

## How a project command with the same name behaves

Source: [Extend Claude with skills — Resolve skills that share a name](https://code.claude.com/docs/en/skills#resolve-skills-that-share-a-name) (also published at `/docs/en/slash-commands`, which redirects to the skills page).

- Custom commands in `.claude/commands/*.md` still work; they have been merged into skills.
- A project skill generally **replaces** a bundled skill or a built-in command **in a local terminal session**, but **not that command’s aliases**. Example from the docs: a project `code-review` skill replaces `/code-review`; the bundled alias `/review` does **not** run your skill.
- **Exception:** a skill or command named `ship`, `ship-local`, or `steward` is **not loaded** where bundled `/ship` is available. To keep a custom `/ship`, docs say set `CLAUDE_CODE_DISABLE_SHIP=1` (requires v2.1.331+) and remove any `"off"` `skillOverrides` for that name.
- If both a skill and a `.claude/commands/` file share a name, **the skill wins**.

### Live on 2.1.332 (`claude -p`, Haiku, throwaway `/tmp/cc-native-overlap-probe`, Nov 28)

Init `slash_commands` included kit `plan`, `review`, `ship`, `db-migrate` **and** builtin `code-review`, `security-review`, `simplify`, `init`, `ultrareview`. It did **not** include `steward`, `ship:review`, or `ultraplan`.

`commands_changed` descriptors:

- `plan` / `review` / `ship` / `db-migrate`: kit descriptions, tagged **(project)**
- `code-review`: `builtin: true`, `aliases: ["review"]` (native text, `--fix` / `--comment` / effort levels)
- `security-review`, `simplify`, `init`, `ultrareview`: `builtin: true`

Invoking `/review` as the `-p` prompt **ran the kit command**, not bundled `/code-review`: the reply used Must fix / Should fix / Nice to have, checked secrets, RLS, and a Vercel build, and mentioned `review.md`’s `$ARGUMENTS`. It did not use the native Important / Pre-existing / Nit scheme.

The same listing pattern is in the Round 1 `claude -p` transcript from Nov 27 (the Round 1 session captures (not in this repo), version 2.1.332). A Round 1 live `/plan` followed the kit prompt.

**Unverified:** typing `/plan`, `/review`, or `/ship` in an interactive TUI session (bundled `/ship` is documented to run only from a typed line, not from `claude -p`).

The box’s user/plugin skills (`superpowers:*`, `design:accessibility-review`, etc.) also appeared in the probe listing. Those are not part of the kit and are not official bundled skills.

---

## Comparison table

| Kit item | Native equivalent (version / date, source) | Verdict | Recommendation |
|---|---|---|---|
| `/plan` (`.claude/commands/plan.md`) — teaching checklist: restate goal, files, Supabase/RLS, verification; wait for approval; no edits | Built-in `/plan [description]` enters **plan mode** (research and propose, no source edits until you approve). Also `Shift+Tab` and `claude --permission-mode plan`. Docs: [commands](https://code.claude.com/docs/en/commands), [permission modes](https://code.claude.com/docs/en/permission-modes). Present in 2.1.332. | **Conflicting** (same command name). Complementary *content* (kit adds a Supabase/RLS/teaching checklist). Live `-p`: the project command replaced `/plan` in the menu and a Round 1 `/plan` ran the kit prompt. | **Rename** the kit command (e.g. `/plan-feature` or `/kit-plan`) so students still get native plan mode at `/plan`. Keep the checklist body. Teach both: `/plan` for plan mode, the renamed command for the stack-specific template. Do not claim kit `/plan` is unique. Update the Notion catalog. `Shift+Tab` after a `/plan` override is unverified. |
| `/review` (`.claude/commands/review.md`) — uncommitted `git diff` / `git diff --staged`; Must/Should/Nice; secrets, auth, RLS, error handling, Vercel build; no edits; `disable-model-invocation: true` | Bundled skill `/code-review` (alias **`/review`**, also `/ship:review`). Flags `--fix`, `--comment`, `--max-findings`, effort `low`…`max`, and `ultra` for a cloud review. `/review` became this alias in **v2.1.223** (GitHub release **Aug 5, 2026, 8:52 PM ET**). Also `/security-review` (builtin) and `/simplify` (bundled skill, quality-only). Docs: [commands](https://code.claude.com/docs/en/commands). | **Conflicting** on the name `/review`. Complementary *content* (kit is RLS / Vercel / secrets focused and read-only; native `/code-review` is a broader bug review and can apply or comment). Live `-p` `/review` ran the **kit**. Builtin `/code-review` remained listed, still advertising alias `review`. | **Rename** the kit command (e.g. `/review-rls` or `/kit-review`). Teach `/code-review` (or `/review` once the kit name is out of the way) and `/security-review` as the default path. Keep the RLS/Vercel checklist under the new name. Do not store kit `/review` in Notion as if it were the only `/review`. |
| `/ship` (`.claude/commands/ship.md`) — lint, `tsc`, test, show status/diff, commit, **never force-push**, `gh pr create --fill`, point at the Vercel preview; `disable-model-invocation: true` | Bundled **beta** skill `/ship` (internal name `ship-local`): can commit and push, open a GitHub PR, review with `/code-review`, then **watch** CI, comments, and conflicts and push fixes. Companion `/steward` watches without that first review. Documented minimum **v2.1.330** (changelog date **Nov 20, 2026**); public launch **Nov 23, 2026**. Docs: [ship command](https://code.claude.com/docs/en/ship-command), [Introducing Claude Ship](https://claude.com/resources/articles/introducing-claude-ship). Custom `ship` / `ship-local` / `steward` **not loaded** where bundled `/ship` is available. | **Conflicting**, and the clash is worse than `/plan` or `/review`: in an interactive session the kit file is reserved and may never run. In `claude -p` (where bundled `/ship` is unavailable) the kit command **does** load and is listed as `(project)`. The two flows are not the same: kit is a short, teaching-safe “lint, commit, PR, no force”; native `/ship` also reviews and then watches/pushes fixes. | **Do not ship a student command named `/ship`.** Rename if a simpler teaching flow is still wanted (e.g. `/kit-ship`), or drop it and teach native `/ship` plus the kit guard / deny rules (`git push -f` already blocked). Only keep the old name by setting `CLAUDE_CODE_DISABLE_SHIP=1` (v2.1.331+), which turns native `/ship` and `/steward` off — a bad default for a 2.1.332 class. Update the Notion catalog: kit `/ship` is not the Anthropic `/ship`. Interactive TUI reservation was not typed-out here; treat the docs + 2.1.332 binary message as the rule until someone confirms in the TUI. |
| `/db-migrate` (`.claude/commands/db-migrate.md`) — write a Supabase migration with RLS, explain policies, **do not apply** | **None.** No native `/db-migrate` or `/deploy`. Closest neighbors are `/security-review` (not a migration helper) and `/ship` (git/PR, not `supabase db push`). | **Complementary** (unique). | **Keep.** This is the kit command that is not a name clash and matches the teaching stack. |
| Subagent `code-reviewer` | Bundled `/code-review` / `/review`; also official marketplace plugin `code-review` and `pr-review-toolkit` (includes its own `code-reviewer` agent). These plugins are **optional marketplace** items, not bundled in every session. | **Partially redundant.** The kit agent is a short Must/Should/Nice pass with `git diff`. Native `/code-review` is the stronger default. | Keep only if you want an auto-spawned, read-only, teaching-shaped reviewer. Otherwise drop it and use `/code-review`. Do not present it as the native reviewer. |
| Subagent `test-runner` | No bundled “run lint/tsc/test” agent. Closest: `/verify` (build and observe the running app, not unit tests) and `/loop`. | **Complementary.** | **Keep** as a cheap Haiku helper after edits. |
| Subagent `supabase-rls-auditor` | No bundled RLS auditor. `/security-review` covers general vulns, not this checklist (`enable row level security`, `using (true)`, `auth.uid()`, service-role in `NEXT_PUBLIC_*`). Official `security-guidance` / `claude-security` plugins are optional extras. | **Complementary** (unique to the stack). | **Keep.** |
| Statusline (`.claude/statusline.sh` + `settings.json` `statusLine`) | Native status-line feature, plus built-in `/statusline` to describe or auto-configure one. [commands](https://code.claude.com/docs/en/commands). | **Complementary** (uses the native hook). | **Keep** the kit script as a ready-made teaching status line. Mention `/statusline` exists. Live TUI rendering of this script was still untested as of the final-results write-up. |
| Hooks (`guard.sh`, `format.sh`, `notify.sh`) | Native hook system (`PreToolUse`, `PostToolUse`, `Stop`, `Notification`) and `/hooks` to view them. No bundled `rm -rf` / `.env` guard script. Official `hookify` and `security-guidance` plugins are optional. | **Complementary** (the mechanism is native; the guard is the kit’s value). | **Keep.** This is not a name clash. |
| Permissions in `.claude/settings.json` (allow/deny, including `git push -f` and `Read(./.env*)`) | Native permissions, `/permissions`, deny rules. Native `/ship` even says a deny such as `Bash(git push *)` prevents a watch from starting, and `/ship` looks for secrets by file name such as `.env`. | **Complementary.** | **Keep.** Especially useful if students use native `/ship`, which can commit uncommitted files. |
| `CLAUDE.md` template | Built-in `/init` writes a starter `CLAUDE.md`. [commands](https://code.claude.com/docs/en/commands). | **Complementary**, with an overwrite risk. | **Keep** the teaching-stack template. Do not run `/init` on top of it unless you mean to regenerate. The `<name>` placeholder is still open. |
| Skill pack `planning-with-files` | Native plan mode / `/plan`. The pack is a different design: persistent `task_plan.md` / `findings.md` / `progress.md` plus hooks. Name does not collide. | **Complementary.** | **Keep as optional.** Teach plan mode first. |
| Skill pack `UI UX Pro Max` (`ui-ux-pro-max`) | Official marketplace plugin `frontend-design` (optional). Bundled `/design` is a **Claude Design artifact / artboard** skill (v2.1.265+; needs artifacts), not the same thing as this implementation-intelligence pack. The pack’s **own** name does not collide. | **Complementary** to `/design` and `frontend-design`, if you only install `ui-ux-pro-max`. | **Keep as optional**, but see the next row: the same install also dropped colliding `design` and `slides` skills in the Round 3 tree. |
| Extra skills installed with that pack in Round 3: `design`, `slides` (claudekit) | Bundled `/design` and `/slides` (both Skill, v2.1.265+, artifact-based). A project skill of the same name **replaces** the bundled command (docs; these names are not in the `ship` / `steward` reserved set). | **Conflicting** if those extra skills stay in `.claude/skills/`. | **Do not leave `design` or `slides` in the student kit** under those names, or students lose native `/design` and `/slides`. Install only `ui-ux-pro-max`, or rename the extras. Not live-invoked this turn; the clash is from the documented name rule plus the files in the Round 3 test repo's `.claude/skills/`. |
| Skill pack `code-review-and-quality` | Bundled `/code-review`, `/simplify`, `/security-review`. The pack name does **not** equal `code-review`, so both can load. | **Mostly redundant.** | **Drop or demote** as the default review path. Prefer native `/code-review` + `/security-review` + the renamed kit RLS review. |

---

## What this changes in the kit and in Notion

1. Stop presenting kit `/plan`, `/review`, and `/ship` as Claude Code add-ons that students must install to get those verbs. On 2.1.332 those names are already native (and `/ship` is reserved in interactive use).
2. Recommended student command set after a rename: native `/plan` (plan mode), `/code-review` and `/security-review`, `/ship` (with the kit guard still in place), plus kit **`/db-migrate`** and a renamed RLS review / teaching plan if you still want those checklists.
3. Graphify, Playwright MCP, Context7, pinned read-only Supabase/Vercel/GitHub MCP, permissions, hooks, and statusline are unchanged by this overlap pass.
4. Ask Claude to update the catalog so Adopted rows for `/review` and `/ship` are not mistaken for the Anthropic commands, and so the hub gotchas mention the reserved `/ship` name and the `/review` alias.

---

## Sources

- Claude Code 2.1.332 binary and `claude --help` on this box; live `claude -p` init + `/review` (Haiku) on Nov 28, 2026, America/New_York; Round 1 transcripts from Nov 27, same version.
- [Commands reference](https://code.claude.com/docs/en/commands)
- [Extend Claude with skills](https://code.claude.com/docs/en/skills) (same page as `/docs/en/slash-commands`), including [Resolve skills that share a name](https://code.claude.com/docs/en/skills#resolve-skills-that-share-a-name)
- [Get a pull request ready with /ship and /steward](https://code.claude.com/docs/en/ship-command) and [troubleshooting](https://code.claude.com/docs/en/ship-command-troubleshooting)
- [Ultraplan is no longer available](https://code.claude.com/docs/en/ultraplan)
- [Permission modes / plan mode](https://code.claude.com/docs/en/permission-modes)
- [Security](https://code.claude.com/docs/en/security) (`/security-review`)
- [Claude Code changelog](https://code.claude.com/docs/en/changelog) and raw [CHANGELOG.md](https://raw.githubusercontent.com/anthropics/claude-code/main/CHANGELOG.md)
- GitHub releases [v2.1.222](https://github.com/anthropics/claude-code/releases/tag/v2.1.222), [v2.1.223](https://github.com/anthropics/claude-code/releases/tag/v2.1.223), [v2.1.330](https://github.com/anthropics/claude-code/releases/tag/v2.1.330)
- [Introducing Claude Ship](https://claude.com/resources/articles/introducing-claude-ship); 9to5Mac report dated Nov 23, 2026
- Official marketplace copy on the box under `~/.claude/plugins/marketplaces/claude-plugins-official/` (optional plugins only)

## Not verified (do not guess)

- Typing `/plan`, `/review`, or `/ship` in the **interactive TUI** (as opposed to `claude -p`).
- Whether `Shift+Tab` still enters native plan mode after the kit’s `/plan` is installed.
- Whether `/ship:review` appears in an interactive session (it did not in `-p`).
- End-to-end native `/ship` watch / CI behavior (not run; it can commit, push, and open a PR).
- Invocation of Round 3’s extra `design` and `slides` skills against bundled `/design` and `/slides` (name-rule only).
- An exact “Added /ship” changelog date — the public changelog does not have that line.

Live Haiku cost for this overlap pass: about **$0.02** (init + `/review`).
