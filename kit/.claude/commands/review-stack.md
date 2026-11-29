---
description: Extra read-only review for secrets, RLS and the Vercel build. Default review is native /code-review
disable-model-invocation: true
allowed-tools: Bash(git diff *) Bash(git status *)
---
Native `/code-review` (alias `/review`) is the default review path. This command is an extra, read-only pass for this stack. Do not treat it as a replacement for `/code-review`.

Review my current uncommitted changes (`git diff` and `git diff --staged`).
Report in three lists: Must fix, Should fix, Nice to have. Check specifically for:
exposed secrets, missing auth checks, Supabase tables without RLS, missing error handling,
and anything that would break the Vercel build. Do not edit files. Extra focus: $ARGUMENTS
