---
description: Run lint, typecheck, and tests, then smoke-test the change in a browser before a PR
disable-model-invocation: true
---
Native `/code-review` is the code review. This command is an extra pass for this stack. Do not edit files. Do not add or change MCP servers.

1. Review the current uncommitted changes (`git diff` and `git diff --staged`). Report Must fix, Should fix, and Nice to have. Look for exposed secrets, missing auth, Supabase tables without RLS, missing error handling, and anything that would break the Vercel build.
2. Run `npm run lint`, `npm run typecheck` (or `npx tsc --noEmit` when there is no typecheck script), and `npm test`. Skip a command only when `package.json` has no such script, and say that you skipped it. Report which checks ran and what passed.
3. Smoke-test the change in a browser. Use the browser Claude Code already has when this session has it: the desktop Browser pane, or Chrome integration when the session was started with `claude --chrome`. Otherwise use the `playwright` MCP server from `.mcp.json` against the dev server (`npm run dev`) or the Vercel preview URL. Report what you clicked and what you saw, and include screenshots.
4. Do not open the PR until those checks and the smoke test are done. Extra focus: $ARGUMENTS
