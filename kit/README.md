# Claude Code starter kit

Project-scoped files for a Next.js + Supabase + Vercel + GitHub app. Copy this folder into the project. Do not install anything with `-g` or `--global`.

The everyday loop is the six steps in `CHEATSHEET.md` at the root of the vibe-coding-kit repo. This page is the one-time setup. After you copy the kit, that cheat sheet stays in the kit repo.

Requires Claude Code **2.1.330 or later** (this kit was tested on **2.1.332**). The guard's `"onFailure": "block"` needs **2.1.295 or later**.

## Setup

Step 4 of the setup guide has Claude do this for you. To do it by hand, copy the kit **after** the app is scaffolded: `create-next-app` refuses a folder that already holds a `CLAUDE.md`. Copying overwrites an existing `CLAUDE.md`.

From your project folder (macOS, Linux, or Git Bash on Windows):

```bash
git clone --depth 1 https://github.com/giliano84/vibe-coding-kit ../vibe-coding-kit-tmp
cp -r ../vibe-coding-kit-tmp/kit/.claude ../vibe-coding-kit-tmp/kit/.githooks ../vibe-coding-kit-tmp/kit/.mcp.json ../vibe-coding-kit-tmp/kit/CLAUDE.md .
git config core.hooksPath .githooks
```

Then delete `../vibe-coding-kit-tmp`.

This copies everything in `kit/` except three things:

- `README.md`: this page. Your project keeps its own README.
- `docs/app-spec.md`: a blank plan template. Copy it only if you don't have a plan yet. Otherwise it would replace yours.
- `.github/`: the workflows. The guide adds `ci.yml` in Step 6 and `migrate-prod.yml` in Step 7. Don't add `migrate-prod.yml` earlier: merging it starts a prod run, and its secret has to exist first.

The `git config` command turns on the versioned pre-push hook, which rejects a push to `main` or `master`.

Then:

1. In `CLAUDE.md` (and `docs/app-spec.md` if you copied the template), replace the `<name>` placeholder with the project name.
2. Accept the workspace trust dialog once. Hooks and the allow list stay off until you do. Claude Code then asks once whether to use the two MCP servers in `.mcp.json` (`context7` and `playwright`): approve both. Add `.playwright-mcp/` to `.gitignore`; the browser server keeps its screenshots there.
3. Install `jq` (`brew install jq`, `winget install jqlang.jq`, or `apt-get install jq`). Without it, the guard blocks every command.
4. Turn on **GitHub branch protection** for `main`. This is the real stop. The guard and the pre-push hook are a speed bump: they catch common mistakes, and a determined command can still get around them. GitHub enforces it for free only on a **public** repo. The guide makes a private repo, and on the Free plan GitHub shows the setting but doesn't enforce it. Then the guard, the pre-push hook and your own review before merging are the stops.
   - Require a pull request before merging.
   - Require the **`ci`** and **`db-check`** status checks from `.github/workflows/ci.yml`. `db-check` stays green when the project has no `supabase/` folder yet.
   - Do not allow force pushes.
5. On each pull request, `ci` installs dependencies, then runs `lint`, `typecheck`, and `test` when those npm scripts exist (a missing script is skipped). It does not run `build`, because Vercel already builds every pull request. It also runs a gitleaks secret scan. Personal GitHub accounts need no extra license. An organization repo needs a free `GITLEAKS_LICENSE` secret. Never commit a license key.
6. Use the Supabase CLI from Step 2 of the setup guide. The workflows pin version `3.4.0`; set that pin to the version `supabase --version` prints, and never use `latest`.
7. Put the **prod** Supabase project ref (it is not a secret) on one line in `.claude/prod-ref`. Leave the dev ref out of that file.
8. Schema changes are files in `supabase/migrations/`. Dev gets them with `supabase db push --remote --dry-run`, then `supabase db push --yes --remote`, after `supabase projects list` and `supabase status` show the linked project is dev. Prod gets them only from `.github/workflows/migrate-prod.yml` after a merge. Before you merge that workflow, set the prod database URL yourself in your own terminal. Merging the workflow file starts a run, so the secret has to exist first:

   ```bash
   gh secret set SUPABASE_PROD_DB_URL
   ```

   GitHub prompts for the value. Paste the prod project's Session pooler string, port 5432, because GitHub runners have no IPv6. Claude must never run this command and must never see the value.
9. For the planning step, use Claude Fable at high effort, then switch back before the build. In the Claude Code prompt:
   - `/model fable` selects Fable 5.2, the most capable model. In a Claude apps gateway session the same choice is `/model claude-fable-5-2`.
   - `/effort high` sets high effort. `/effort xhigh` is the extra-high level. Fable supports `low`, `medium`, `high`, `xhigh`, and `max`, and Fable 5.2 starts at `medium`, so set `high` or `xhigh` for planning.
   - Both commands save that choice for later sessions. After the plan is approved, run `/model` and pick the usual model so building stays there. Effort is stored per model, so the usual model keeps its own level.
   - To change only this session, run `/model` with no argument and press `s` on the Fable row. Left and right arrows in that picker change effort. Session-only effort needs Claude Code 2.1.257 or later.
10. Do not run Claude Code's `/statusline` command. That writes a script under `~/.claude/`. This kit already has a status line.

The kit adds two MCP servers in `.mcp.json`, both pinned and project-scoped, with no login: `context7` (current library docs; its tools are on the allow list) and `playwright` (a headless browser for the smoke test when Claude Code has no browser of its own; each call asks). Claude can't edit `.mcp.json`. Supabase MCP is optional, for later, read-only, and pinned to the dev project. Vercel MCP is not part of the kit.

## What you get

- `CLAUDE.md` — eleven rules, including plan-before-edit, a browser smoke test, and "which checks ran". It imports `@docs/app-spec.md`.
- `docs/app-spec.md` — a short plan template. Replace `<name>`.
- `.github/workflows/ci.yml` — the pull-request check branch protection should require, including the `db-check` job (it skips when there is no `supabase/` folder). Added in the guide's Step 6.
- `.github/workflows/migrate-prod.yml` — applies `supabase/migrations/` to prod after a merge to main. It reads `SUPABASE_PROD_DB_URL` from GitHub Actions secrets. Added in the guide's Step 7, after the secret is set.
- `.mcp.json` — `context7` (`@upstash/context7-mcp@4.9.1`) and `playwright` (`@playwright/mcp@0.0.86 --isolated --headless`). Update a pin on purpose, never to `latest`.
- `.claude/settings.json` — allows routine git, `npm run`, `gh pr create`, and the `context7` tools. Asks before `gh api`. Denies pushes to `main` by exact name (`main-menu` is not denied), force-push, `gh pr merge`, recursive `rm`, and `supabase db reset`. Read denies for real env files and `.vercel/**` match at any depth. `Edit` and `Write` denies cover `.claude/**`, `.githooks/**`, and `.mcp.json`. Claude Code applies `Edit` rules to writes; the `Write` rules are there so the deny is visible in the file.
- `.claude/hooks/guard.sh` — a PreToolUse speed bump, invoked with `bash`, with `"onFailure": "block"`. It is not a lock.
- `.claude/hooks/notify.sh` — desktop or terminal ping when Claude finishes or is waiting.
- `.claude/prod-ref` — the prod project ref, one line.
- `.githooks/pre-push` — rejects a push to `main` or `master` after `core.hooksPath` is set.
- `.claude/commands/review-stack.md` — checks plus a browser smoke test.
- `.claude/agents/supabase-rls-auditor.md` — read-only RLS check. Ask for it when the schema changes.
- `.claude/statusline.sh` — model, folder, branch, context, and session cost.

There is no kit `/ship`, `/plan`, or `/review` command. Those names belong to Claude Code. Use native `/plan` (or Shift+Tab) and native `/ship` if you want them. `/ship` needs Claude Code 2.1.330 or later.

Do not install a project skill or command named `code-review`. In a terminal session, that name replaces Claude Code's native `/code-review`. The kit's extra pass is `/review-stack`.

## Commands

| You want | Use |
|---|---|
| Plan from a diagram or brainstorm, then approve it | `/model fable`, then `/effort high` or `/effort xhigh`. Switch back with `/model` before the build. |
| Extra pass: checks, secrets, RLS, browser | `/review-stack` |
| Change the database | Add a file in `supabase/migrations/`. Dev: `supabase db push --remote` (dry run first). Prod runs itself when you merge. |
| Open a PR | `gh pr create`, or native `/ship`. Then look at the Vercel preview. Merge only when `ci` and `db-check` are green. |

## The guard is a speed bump

It blocks a list of common dangerous commands (pushing `main`, force-push, reading `.env` files, `supabase db reset`, `vercel --prod`, piping a download into a shell). It misses disguised commands. GitHub branch protection is what actually stops a push to `main`. If Claude says blocked or denied, stop and ask. Do not look for a way around it.

## Platform notes

The MCP servers start with `npx`, so they need Node from the guide's Step 2. If the `playwright` server says its browser is missing, let Claude run the server's own install tool. On native Windows, if a server fails to start, change its `command` to `cmd` and put `/c`, `npx` in front of its `args` (you edit `.mcp.json` yourself; Claude can't).

The hooks and the status line are bash scripts and need `jq`. They have not been tested on Windows or in Claude Code Desktop. The status line is a terminal feature. `notify.sh` uses `osascript` (macOS) or `notify-send` (Linux), and falls back to the terminal bell.
