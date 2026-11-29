# Claude Code starter kit

Project-scoped files for a Next.js + Supabase + Vercel + GitHub app. Copy this folder into the project. Do not install anything with `-g` or `--global`.

Session 1 is the six steps in `CHEATSHEET.md` at the root of the teaching repo. This page is the one-time setup. After you copy the kit, that cheat sheet stays in the teaching repo.

Requires Claude Code **2.1.330 or later** (this kit was tested on **2.1.332**). The guard's `"onFailure": "block"` needs **2.1.295 or later**.

## Setup

Copy the kit **after** the app is scaffolded. `create-next-app` refuses a folder that already holds a `CLAUDE.md`. Copying overwrites an existing `CLAUDE.md`.

```bash
cp -r kit/. .
git config core.hooksPath .githooks
```

That second command turns on the versioned pre-push hook, which rejects a push to `main` or `master`.

Then:

1. In `CLAUDE.md` and `docs/app-spec.md`, replace the `<name>` placeholder with the project name.
2. Accept the workspace trust dialog once. Hooks and the allow list stay off until you do.
3. Install `jq` (`brew install jq`, `winget install jqlang.jq`, or `apt-get install jq`). Without it, the guard blocks every command.
4. Turn on **GitHub branch protection** for `main`. This is the real stop. The guard and the pre-push hook are a speed bump: they catch common mistakes, and a determined command can still get around them. Branch protection is free on a **public** repo. A private repo needs a paid GitHub plan.
   - Require a pull request before merging.
   - Require the **`ci`** status check from `.github/workflows/ci.yml` to pass.
   - Do not allow force pushes.
5. On each pull request, `ci` installs dependencies, then runs `lint`, `typecheck`, `test`, and `build` when those npm scripts exist (a missing script is skipped). It also runs a gitleaks secret scan. Personal GitHub accounts need no extra license. An organization repo needs a free `GITLEAKS_LICENSE` secret. Never commit a license key.
6. Install the **Supabase CLI v3** in the project, not globally: `npm install -D supabase@3`. Check with `npx supabase --version`. The line must start with `3.`. Version 3 is the one where `supabase db push --remote` means the linked project.
7. Put the **prod** Supabase project ref (it is not a secret) on one line in `.claude/prod-ref`. Leave the dev ref out of that file.
8. Before `/db-migrate` or any `supabase db push`, confirm the linked project is the **dev** one: `npx supabase projects list` and `npx supabase status`. If the linked ref matches `.claude/prod-ref`, stop. `/db-migrate` is for the database session. It writes SQL and does not apply it.
9. For the planning step, use Claude Fable at high effort, then switch back before the build. In the Claude Code prompt:
   - `/model fable` selects Fable 5.2, the most capable model. In a Claude apps gateway session the same choice is `/model claude-fable-5-2`.
   - `/effort high` sets high effort. `/effort xhigh` is the extra-high level. Fable supports `low`, `medium`, `high`, `xhigh`, and `max`, and Fable 5.2 starts at `medium`, so set `high` or `xhigh` for planning.
   - Both commands save that choice for later sessions. After the plan is approved, run `/model` and pick the usual model so building stays there. Effort is stored per model, so the usual model keeps its own level.
   - To change only this session, run `/model` with no argument and press `s` on the Fable row. Left and right arrows in that picker change effort. Session-only effort needs Claude Code 2.1.257 or later.
10. Do not run Claude Code's `/statusline` command. That writes a script under `~/.claude/`. This kit already has a status line.

Session 1 does not add an MCP server. Supabase MCP is optional, in a later session, read-only, and pinned to the dev project. Vercel MCP is not in the course.

## What you get

- `CLAUDE.md` — about eight rules, including plan-before-edit, a browser smoke test, and "which checks ran". It imports `@docs/app-spec.md`.
- `docs/app-spec.md` — a short plan template. Replace `<name>`.
- `.github/workflows/ci.yml` — the pull-request check branch protection should require.
- `.claude/settings.json` — allows routine git, `npm run`, and `gh pr create`. Asks before `gh api`. Denies pushes to `main` by exact name (`main-menu` is not denied), force-push, `gh pr merge`, recursive `rm`, and `supabase db reset`. Read denies for real env files and `.vercel/**` match at any depth. `Edit` and `Write` denies cover `.claude/**` and `.githooks/**`. Claude Code applies `Edit` rules to writes; the `Write` rules are there so the deny is visible in the file.
- `.claude/hooks/guard.sh` — a PreToolUse speed bump, invoked with `bash`, with `"onFailure": "block"`. It is not a lock.
- `.claude/hooks/notify.sh` — desktop or terminal ping when Claude finishes or is waiting.
- `.claude/prod-ref` — the prod project ref, one line.
- `.githooks/pre-push` — rejects a push to `main` or `master` after `core.hooksPath` is set.
- `.claude/commands/review-stack.md` — checks plus a browser smoke test.
- `.claude/commands/db-migrate.md` — database session only.
- `.claude/agents/supabase-rls-auditor.md` — read-only RLS check. Ask for it when the schema changes.
- `.claude/statusline.sh` — model, folder, branch, context, and session cost.

There is no kit `/ship`, `/plan`, or `/review` command. Those names belong to Claude Code. Use native `/plan` (or Shift+Tab) and native `/ship` if you want them. `/ship` needs Claude Code 2.1.330 or later.

## Commands

| You want | Use |
|---|---|
| Plan from a diagram or brainstorm, then approve it | `/model fable`, then `/effort high` or `/effort xhigh`. Switch back with `/model` before the build. |
| Extra pass: checks, secrets, RLS, browser | `/review-stack` |
| Database session: write a migration, do not apply it | `/db-migrate`, after the linked project is confirmed as dev |
| Open a PR | `gh pr create`, or native `/ship`. Then look at the Vercel preview. Merge only when `ci` is green. |

## The guard is a speed bump

It blocks a list of common dangerous commands (pushing `main`, force-push, reading `.env` files, `supabase db reset`, `vercel --prod`, piping a download into a shell). It misses disguised commands. GitHub branch protection is what actually stops a push to `main`. If Claude says blocked or denied, stop and ask. Do not look for a way around it.

## Platform notes

The hooks and the status line are bash scripts and need `jq`. They have not been tested on Windows or in Claude Code Desktop. The status line is a terminal feature. `notify.sh` uses `osascript` (macOS) or `notify-send` (Linux), and falls back to the terminal bell.
