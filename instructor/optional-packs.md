# Optional packs

Not part of the default kit and not needed to start. If you install one, review scripts before running them, and never use `-g` or `--global`. The default kit no longer ships `format.sh`, `code-reviewer`, or `test-runner`.

## Superpowers — the single planning pack

Use this for brainstorming and written plans. Do not install a second planning pack next to it.

```bash
claude plugin marketplace add anthropics/claude-plugins-official --scope project
claude plugin install superpowers@claude-plugins-official --scope project
```

Start with only these two skills:

- `/superpowers:brainstorming` — clarify the idea and write a design doc
- `/superpowers:writing-plans` — write a step-by-step plan to disk

Leave the rest of the plugin until you are comfortable with those two.

The project only records enablement in `.claude/settings.json`. The plugin itself is downloaded to `~/.claude/plugins/` (usually `~/.claude/plugins/cache/`). That is true even with `--scope project`.

Accounts signed into claude.ai may already have `superpowers@synced`. If a project install of the same name is present, it takes precedence. Do not delete the synced copy unless you installed it yourself.

Cleanup:

```bash
claude plugin uninstall superpowers@claude-plugins-official --scope project
# If this project added the marketplace and nothing else needs it:
claude plugin marketplace remove claude-plugins-official
# Optional: remove the cached plugin copy if no other project uses it
rm -rf ~/.claude/plugins/cache/claude-plugins-official/superpowers
```

Also add `docs/superpowers/` and `.superpowers/` to `.gitignore` if you do not want those artifacts committed.

## UI UX Pro Max

Install the main skill only. The CLI has no single-skill flag, so init, then delete the extras. `design` and `slides` shadow native `/design` and `/slides`.

```bash
npx -y ui-ux-pro-max-cli init --ai claude
rm -rf .claude/skills/banner-design \
       .claude/skills/brand \
       .claude/skills/design \
       .claude/skills/design-system \
       .claude/skills/slides \
       .claude/skills/ui-styling
```

Leave `.claude/skills/ui-ux-pro-max`. Do not run `uipro init --ai claude --global` or `npm install -g ui-ux-pro-max-cli`.

## code-review-and-quality

Not the default review path. Prefer native `/code-review`.

```bash
npx skills add addyosmani/agent-skills --skill code-review-and-quality -a claude-code -y
```

Skip that repo's `/plugin install` route (it writes to the user cache).

## Graphify (advanced)

A local AST knowledge graph you can query. It is not part of the default kit, and Claude Code 2.1.332 has no built-in equivalent. Use it when your repo is large enough that a graph helps.

```bash
python3 -m venv .venv
.venv/bin/pip install 'graphifyy[sql]'   # [sql] indexes supabase/migrations
.venv/bin/graphify install --project
```

`graphify install --project` writes bare `graphify` into hook commands and `CLAUDE.md`. That fails unless the venv is on `PATH`. Patch both so they call the project binary:

1. In `.claude/settings.json`, change every Graphify hook command from `graphify hook-guard …` to `"$CLAUDE_PROJECT_DIR"/.venv/bin/graphify hook-guard …` (keep the existing `timeout` of 10). Leave the kit's `guard.sh` and `notify.sh` hooks in place. Do not add `format.sh` back.
2. In the Graphify section of `CLAUDE.md`, change `graphify query`, `path`, `explain`, `section`, and `update` to `.venv/bin/graphify …`.
3. Add a root `.graphifyignore` so skill packs and tool output are not indexed:

```
.claude/skills/
.claude/agents/
.claude/hooks/
.claude/commands/
.venv/
node_modules/
.next/
.vercel/
graphify-out/
docs/superpowers/
.superpowers/
.playwright-mcp/
test-results/
playwright-report/
```

4. Rebuild (AST-only, no API key):

```bash
.venv/bin/graphify update . --force
```

Re-running `graphify install --project` restores the bare `graphify` commands; re-apply steps 1–2. Add `.venv/` to `.gitignore`.

## Visual tools (not in the kit)

- **Claude Whiteboards** (mention only): a shared board on claude.ai or Claude Desktop. Sketch, then switch to Claude Code to build. It is not available in the Claude Code terminal.
- **Excalidraw:** skipped. For a diagram in the repo, write Mermaid in markdown.

## Prettier

The PostToolUse `format.sh` hook was removed from the default kit. Lint, typecheck, and tests run from `CLAUDE.md` and `/review-stack`, and the `ci` GitHub check runs them on the pull request. A project can still add Prettier as a devDependency without a hook.

## Playwright MCP

Optional. Claude Code's own browser (the desktop Browser pane, or Chrome with `claude --chrome`) covers the kit's browser check. Add this only for terminal-only sessions or when you want a logged-out browser with no saved sign-ins.

```bash
claude mcp add --scope project playwright -- npx -y @playwright/mcp@0.0.86 --isolated --headless
```

Pin the version (0.0.86 on 2026-11-29); never `latest`. Add `.playwright-mcp/` to `.gitignore`. If it says its browser is missing, let Claude run the server's own install tool. On native Windows, use `cmd /c npx` if it won't start. Its calls ask for approval; leave them that way.
