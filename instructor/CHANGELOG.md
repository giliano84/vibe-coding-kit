# Kit changelog

Moved here from `kit/CHANGELOG.md`. The copied kit has no changelog.

## 2026-12-09 (catalog: three more Sk8 safety-watch entries)

- `catalog/catalog.csv` and `catalog/catalog.md`: added three safety-watch entries from Sk8 (rated Dec 9, 2026), logged after Sebastian approved them. They are not kit verdicts. MIOU trojanized MCP servers and weex-mcp on PyPI (0.1.0 and 0.1.1) are Avoid and Rejected. AIR SkillTotal is Safe and To evaluate (not Adopted), like NVIDIA SkillSpector, because it has not been evaluated for the kit. Counts: 12 Adopted, 9 Optional, 2 To evaluate, 29 Rejected (52 rows).

## 2026-12-04 (catalog: Sk8 safety-watch entries)

- `catalog/catalog.csv` and `catalog/catalog.md`: added six safety-watch entries from Sk8 (rated Dec 3, 2026), logged after Sebastian approved them. They are not kit verdicts. This export adds four safety columns (Safety rating, Safety reason, Safety source, Safety checked). Avoid and Caution rows are Rejected so kit counts stay clear. NVIDIA SkillSpector is To evaluate (not Adopted) because it has not been evaluated for the kit. The existing taste-skill row keeps its Rejected kit skip; only its safety fields are filled. Counts: 12 Adopted, 9 Optional, 1 To evaluate, 27 Rejected (49 rows).
- `results/FINAL-RESULTS.md` and `README.md`: catalog counts updated to match.

## 2026-11-29 (catalog: reject CloakBrowser)

- `catalog/catalog.csv` and `catalog/catalog.md`: added CloakBrowser as Rejected (round 7). It is not a Claude Code skill, plugin, MCP server, or hook; getting past site protections is the wrong lesson for people building their own apps. Counts on this export: 12 Adopted, 9 Optional, 0 To evaluate, 22 Rejected (43 rows). Playwright MCP stays Optional.
- `results/FINAL-RESULTS.md`: added a Round 7 line.
- `README.md`: the catalog count line is 22 Rejected (43 rows).

## 2026-11-29 (Context7 MCP in the default kit; Playwright MCP optional)

- `kit/.mcp.json` (new): `context7` (`@upstash/context7-mcp@4.9.1`), stdio through `npx`, project-scoped, no login. Passed in Rounds 2–3. You approve it once after the trust dialog.
- `kit/.claude/settings.json`: allow `mcp__context7` (read-only docs). Deny `Edit(.mcp.json)` and `Write(.mcp.json)`, so Claude can't add or change servers. Now 17 allow, 1 ask, 50 deny. No guard change: the guard only sees Bash.
- `kit/CLAUDE.md`: new Tools section (look up unsure library APIs with Context7; don't add or change MCP servers). Rule 2: if neither Claude Code browser is available and `npx playwright` isn't possible, say the browser check couldn't run. Still eleven rules.
- Playwright MCP moved to Optional (catalog: 12 Adopted, 9 Optional). Claude Code's own browser covers the guide's Desktop path; Playwright MCP is for terminal-only sessions or logged-out testing. Setup in `instructor/optional-packs.md`, pinned to 0.0.86.
- Copy set is now `.claude/`, `.githooks/`, `.mcp.json` and `CLAUDE.md`. Windows: if Context7 won't start, use `cmd /c npx`.
- READMEs and catalog rows updated to match.

## 2026-11-29 (README numbers)

- `README.md`: the guard row and Round 1 line say 195/195 mocks (was 96/96). Catalog counts match the export: 12 Adopted, 9 Optional, 0 To evaluate, 21 Rejected (42 rows), after Playwright MCP moved to Optional. Round 6 added to the results summary. No kit changes.

## 2026-11-29 (work doesn't have to be linear)

Matches the guide's Step 7 suggestions "It doesn't have to be a straight line". The guarantees stay: never push to main, merge only through a PR with a green check, prod migrations only from the Action.

- `CLAUDE.md`: small tweaks while you look at localhost need no plan and no smoke test each time. The smoke test and full checks happen before a PR is opened or marked ready. Ideas outside the branch's goal become issues; tweaks to the feature in progress are fine. Unfinished work can stay on its branch (commit, push, optional draft PR). Commit before switching branches; bring an older branch up to date with `main`. A half-done feature isn't merged, or goes out in smaller working pieces. Never edit a migration that already ran on dev. The dev database is shared by all branches: if `db push` finds migrations this branch doesn't have, stop and explain before repairing.
- `CHEATSHEET.md`: new section "You don't have to go in a straight line".
- No guard or permission changes. Commit, push, `gh pr create --draft`, `git switch`, `git stash` and updating from `main` already pass the guard; commands outside the allow list still ask.

## 2026-11-29 (match the guide's Step 4 kit copy)

The guide's Step 4 now copies the kit instead of having Claude write the guardrails, `CLAUDE.md` and the pre-push hook. Step 2 installs `jq`. The READMEs now match.

- Copying: `.claude/`, `.githooks/` and `CLAUDE.md` only. Not the kit's `README.md`, not `docs/app-spec.md` (unless there is no plan yet), and not `.github/`: the guide adds `ci.yml` in Step 6 and `migrate-prod.yml` in Step 7, after the secret exists. `cp -r kit/. .` is gone.
- Supabase CLI: use the one from the guide's Step 2, not a project devDependency. The workflows keep the `3.4.0` pin; set it to the version you use.
- Branch protection: the guide makes a private repo, where the Free plan doesn't enforce it. The READMEs no longer say to keep the repo public.

## 2026-11-29 (catalog export from Notion)

- `catalog/catalog.csv` and `catalog/catalog.md`: refreshed from Notion after PR #5. The CLAUDE.md row now includes the PR #3 and PR #5 notes (eleven rules). The guard row is 195/195. The `code-review` row notes that the README warning ships in the kit. The Ruflo skip note again includes small-factory automation. Same rows, columns and statuses.

## 2026-11-29 (source-of-truth wording, catalog wording, CLAUDE.md split)

- Source-of-truth rule in `MAINTAINER-NOTES.md` and `instructor/README.md`: the guide wins unless the owner says otherwise. "Or the guide is unequivocally wrong" is gone. If the guide looks wrong, flag it to the owner instead of changing the kit around it.
- `CLAUDE.md`: the long migration rule is now two rules. Rule 9 is how to write a migration; rule 10 is how to apply it. Same content. Eleven rules.
- `catalog/catalog.md` and `catalog/catalog.csv`: audience wording replaced with "the kit" and "you", and the `CLAUDE.md` row now says eleven rules. Same rows, columns and statuses. `catalog/shortlist.md` and `results/` are history and unchanged. Notion still has the old wording.

## 2026-11-29 (guide rules restored)

- `CLAUDE.md` again includes the setup guide's Issue tracking, `Closes #<issue>`, `comment on`, naming, show-the-schema, ask-before-npm, and `supabase gen types typescript --remote` after each migration. Ten rules.
- The test-first habit is only for functions with logic. Pages and components stay on the browser check.
- The `code-review` warning now says the clash is in a terminal session.
- `gh issue create` and `supabase gen types typescript --remote` are not blocked by the guard or by `settings.json`.

## 2026-11-29 (habit rules and code-review warning)

- `CLAUDE.md` plan rule now asks for open questions as a numbered list, each with a recommended answer. One new rule: reproduce a bug and add a failing test before the fix, and write a function's test first and run it failing before the code. Nine rules.
- READMEs warn not to install a project skill or command named `code-review`, because it replaces native `/code-review`.

## 2026-11-29 (audience wording, lighter CI)

- Wording: the docs, workflow comments and mock script now speak to you and your project. Audience framing is gone from `CHEATSHEET.md`, `README.md`, `kit/README.md`, `instructor/` and both workflows. History notes in `catalog/` and `results/` are unchanged.
- `ci.yml`: removed `npm run build --if-present`. The step is now "Install, lint, typecheck, and test". Vercel already builds every pull request.
- Unchanged: `db-check` (`supabase db start`, `db reset --no-seed`, `db advisors --type security --fail-on warn`, CLI 3.4.0) and `migrate-prod.yml` (concurrency group, `supabase db push --remote="$SUPABASE_PROD_DB_URL" --yes`).

## 2026-11-29 (prod migrations from GitHub Actions)

- Added `kit/.github/workflows/migrate-prod.yml`. On push to `main` (migration files or the workflow) and on `workflow_dispatch`, it runs `supabase db push --remote="$SUPABASE_PROD_DB_URL" --yes`. CLI 3.4.0 help: `--remote` takes a ref, branch, or database URL. `--db-url` is not in that help. The secret is passed only through `env:`.
- `ci.yml` gained a `db-check` job with no secrets. It skips when there is no `supabase/` folder. Otherwise it runs `supabase db start`, then `supabase db reset --no-seed` (local by default in 3.4.0; `--local` is not in the help), then `supabase db advisors --type security --fail-on warn`.
- Removed the `/db-migrate` slash command. Dev applies with `supabase db push --remote`. Prod applies only from the Action. The guard still allows a bare `--remote` and blocks a postgres URL and the secret's name. Mock suite: 194 pass, 0 fail.

## 2026-11-29 (harden, trim, cheat sheet)

- Guard fails closed on empty or malformed input, is invoked with `bash`, and the PreToolUse hook sets `"onFailure": "block"`. Push blocks cover `+main`, quoted `main`, `--all`, `--mirror`, `gh api …/merge`, and any `git push` while `HEAD` is `main` or `master`. Env checks cover `vercel pull`, preview and production pulls, other destinations, nested `.env` paths, globs, and the extra readers (`diff`, `paste`, `tar`, `ln`, `git show`, `gh gist`). Also blocks absolute-path `rm`, `npx supabase@* db reset`, `supabase --debug db reset`, `psql … DROP`, `vercel --prod`, `vercel env rm`, and `bash <(curl …)`.
- Settings: exact `main` / `master` deny names so `main-menu` is allowed; `gh api` asks, and obvious non-GET methods are denied; read denies are unanchored (any depth) and include `.vercel/**`; `Edit` denies cover `.claude/**` and `.githooks/**`. Narrow write allow list: `git add`, `git commit`, `git push origin HEAD`, `git switch -c`, `npm run`, `gh pr create`.
- Removed `code-reviewer`, `test-runner`, and `format.sh`. Lint, typecheck, and tests are a `CLAUDE.md` rule and part of `/review-stack`. Kept the RLS auditor, `notify.sh`, and the status line. `/review-stack` also smoke-tests in the browser. `/db-migrate` is documented for database changes and checks the linked project is dev.
- `CLAUDE.md` is about eight rules and ships `docs/app-spec.md` so `@docs/app-spec.md` resolves. The cheat sheet is `CHEATSHEET.md` at the kit repo root (six steps, Fable at high effort for planning).
- `kit/.github/workflows/ci.yml` runs install, lint, typecheck, test, build, and a pinned gitleaks scan on pull requests. Setup requires branch protection on public `main` and the `ci` check. Supabase CLI is pinned to v3.
- Mock suite moved to `instructor/run-mocks.sh`: 183 pass, 0 fail.

## 2026-11-29 (guard env-file follow-up)

- `guard.sh`: `vercel env pull` is allowed only with no filename, `.env.local`, or `.env.development.local` (and `--yes` / `-y` / `--environment=development`). Other destinations (`.env`, `.env.production`, `.env.production.local`) and `--environment=production` stay blocked. Reads of multi-dot real env files (`.env.development.local`, `.env.production.local`) are blocked. `.env.example` and `cp .env.example .env.local` stay allowed. Mock suite: 104 pass, 0 fail.

## 2026-11-29 (aligned with the Zero to Production setup guide)

- `guard.sh` v4: fails closed when `jq` is missing (v3 exited 0 and blocked nothing); blocks pushes to main or master (`git push origin main`, `HEAD:main`, `branch:main`, `git -C dir push origin main`); blocks any command that names the prod Supabase ref listed in the new `.claude/prod-ref`; allows `cp .env.example .env.local` and `vercel env pull`, which the guide's setup uses. Mock suite: 96 pass, 0 fail (two old ALLOW cases for pushing to main are now BLOCK).
- `settings.json`: the allow list is read-only commands only. Removed `gh pr *` (it included `gh pr merge`), `gh issue *` (it included `gh issue delete`), `npm run *`, `git add` and `git commit`. Added denies for pushes to main, `gh pr merge` and `supabase db reset`. Replaced `Read(./.env.*)`, which also blocked `.env.example`, with explicit denies for real env files.
- New `.githooks/pre-push`, versioned so a fresh clone gets it after `git config core.hooksPath .githooks`.
- `CLAUDE.md` now carries the guide's rules: `@docs/app-spec.md`, GitHub Issues, naming rules, `comment on` descriptions, `supabase db push --remote` plus type generation, never touch prod, never merge. Dropped the Visuals section to keep it to rules only.
- `/db-migrate`: applies to dev with `supabase db push --remote` (dry run first) and regenerates types. It used to say `npx supabase db push`, which targets a local database in CLI 3.x, or "a branch", a paid Supabase feature. Adds naming rules, `comment on` and additive-only changes.
- `supabase-rls-auditor` also flags `security definer` functions without `set search_path`, views without `security_invoker`, and missing `comment on`. `test-runner` uses `npm run typecheck`.
- READMEs: copy the kit after scaffolding; Supabase MCP is optional, read-only and pinned to the dev ref, and the CLI is the only write path; no write-mode Supabase MCP; constraints go in `CLAUDE.md`; platform notes.

## 2026-11-28 (planning pack and visuals)

- Superpowers is the single optional planning pack. Install project-scoped (`claude plugin marketplace add anthropics/claude-plugins-official --scope project`, then `claude plugin install superpowers@claude-plugins-official --scope project`). Start with only `/superpowers:brainstorming` and `/superpowers:writing-plans` first. Plugin files still land in `~/.claude/plugins/`; cleanup steps and the claude.ai-synced note are in `README.md`.
- Removed planning-with-files from the kit docs and `shortlist.md` (head-to-head on Nov 28: Superpowers' on-disk design + plan was enough to resume a new session, and it includes brainstorming).
- Deleted `.claude/commands/plan-files.md`. Its checklist (files, Supabase/RLS, how to verify, wait for approval) is now a short rule in `CLAUDE.md`, next to native `/plan`.
- Documented Claude Whiteboards as a claude.ai / Desktop mention only (sketch, then build in Claude Code; not available in the terminal) and skipped Excalidraw (no render in the terminal; use Mermaid in markdown).
- Default kit slash commands are now `/review-stack` and `/db-migrate` only.


## 2026-11-28

- Replaced `.claude/hooks/guard.sh` with a tightened regex (Round 1 test findings). The previous script is saved next to it as `guard.sh.orig`.
- Still blocks the original cases (`rm -rf`, `git push --force` / `-f`, `git reset --hard`, `cat .env`, etc.) and still allows safe ones (`rm file.txt`, `rm -f`, `git push origin main`, `cat .env.example`).
- Additionally blocks: `git -C <dir> push --force` and `git -C <dir> reset --hard`; split-flag recursive rm (`rm -r`, `rm -r -f`, `rm --force -r`); quoted `.env` paths (`cat '.env'`); and `sed` / `awk` / `cut` reading `.env`.
- Re-ran the 47 mock PreToolUse cases against this kit copy: 47 pass, 0 fail. Interpreter one-liners such as `python3 -c '...open(".env")'` remain unblocked (best-effort guard, not a security boundary).
- No other kit files were changed in this update.

## 2026-11-28 (second update)

- `.claude/hooks/guard.sh`: closed the remaining `.env` gaps. Interpreter one-liners that reference a real `.env` file are now blocked (`python`/`python3` incl. absolute paths, `node`, `ruby`, `perl`, `php`, `deno`, `bun`, `npx`/`tsx`, `bash -c`/`sh -c`). Also blocks more readers (`xxd`, `base64`, `od`, `strings`, `dd`, `tee`, `jq`, editors, etc.), `< .env` redirection, `. ./.env` dot-sourcing, and `cat .env .env.example` (template names are stripped before checking instead of exempting the whole command). `process.env`, `os.environ`, `dotenv` package installs, `.env.example` / `.env.sample` / `.env.template`, and `echo .env >> .gitignore` stay allowed. Previous version saved as `guard.sh.v2`.
- `.claude/settings.json`: added deny entries `Bash(git push -f *)` and `Bash(rm -fr *)` alongside the existing `--force` / `-rf` ones.
- Added `.claude/hooks/run-mocks.sh` (71 mock PreToolUse cases: the 47 earlier ones plus 24 new). Result: 71 pass, 0 fail. The previous guard fails 13 of the new cases.
- Still best-effort: a script file that reads `.env` internally (e.g. `node scripts/x.js`) is not caught; the `Read(./.env*)` permission denies and CLAUDE.md rules remain the main guard.

## 2026-11-28 (native overlap)

- Renamed kit slash commands so they no longer clash with Claude Code 2.1.332 built-ins: `/plan` → `/plan-files`, `/review` → `/review-stack`.
- Removed the kit `/ship` command. Use native `/ship` (beta, Claude Code 2.1.330+) and native `/code-review`. The old command’s only Vercel-specific step was “check the preview after the PR opens”; that is now documented next to native `/ship`. No `/ship-vercel` command was added.
- Native `/code-review` is the default review path. The `code-reviewer` subagent is documented as an optional extra pass. The `code-review-and-quality` skill pack is optional, not default.
- Added `README.md` with install notes. Optional UI UX Pro Max: run `npx -y ui-ux-pro-max-cli init --ai claude` (not `--global`), then delete `banner-design`, `brand`, `design`, `design-system`, `slides`, and `ui-styling` so `design` and `slides` do not shadow native `/design` and `/slides`. `planning-with-files` is also optional.
- `CLAUDE.md` now points at the native commands and the renamed kit commands. `/db-migrate`, guard.sh v3, hooks, permissions, and the RLS auditor are unchanged.
- `.claude/hooks/run-mocks.sh` now finds `guard.sh` next to itself, so it can be run from the kit root. Re-ran the suite: **71 pass, 0 fail**.

## 2026-11-28 (Graphify retest)

- Finished the Round 3 Graphify test (was PARTIAL). **Keep as an optional advanced extra**, not the default kit. Setup steps are in `README.md`. No Graphify hooks or files were added to the default kit copy.
- Fixes that made it reliable, all project-scoped: hook commands use `"$CLAUDE_PROJECT_DIR"/.venv/bin/graphify` (official `install --project` still writes a bare `graphify`, which exits 127 unless the venv is on `PATH`); `CLAUDE.md` commands use `.venv/bin/graphify`; a `.graphifyignore` excludes skill packs, `.venv`, `node_modules`, `.next`, `graphify-out`, `.planning`, `.playwright-mcp`, and similar; `graphifyy[sql]` in the project venv so `supabase/migrations` is indexed.
- Retest in the Round 3 test repo (see `results/round3-graphify-retest/NOTES.md`): rebuild went from 3,075 nodes (mostly skill-pack scripts) to 49 app-focused nodes. Live Haiku `claude -p` (venv not on `PATH`, ~$0.0053): hooks fired with status 0, no `command not found`; Claude ran `.venv/bin/graphify query` first and answered from the graph. Claude Code 2.1.332 has no native AST knowledge-graph equivalent.

