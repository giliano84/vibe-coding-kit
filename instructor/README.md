# Maintainer material

The setup guide "Zero to Production with Claude Code, GitHub, Supabase & Vercel" is the source of truth. When the kit and the guide disagree, change the kit to match the guide, unless the owner says otherwise. If the guide looks wrong, flag it to the owner. Don't change the kit to work around it.

Not copied into your project. For your project, follow [CHEATSHEET.md](../CHEATSHEET.md) and [kit/README.md](../kit/README.md).

- [run-mocks.sh](run-mocks.sh) — mock PreToolUse cases for `kit/.claude/hooks/guard.sh`. From the repo root: `bash instructor/run-mocks.sh`
- [CHANGELOG.md](CHANGELOG.md) — kit history. There is no changelog in the copied kit.
- [optional-packs.md](optional-packs.md) — Superpowers, UI UX Pro Max, code-review-and-quality, and Graphify. Not needed to start.

## Prod database secret

You set this in your own terminal before you merge `migrate-prod.yml`. Merging that file triggers a run, so the secret has to exist first. Claude must never set the secret and must never see the value.

```bash
gh secret set SUPABASE_PROD_DB_URL
```

GitHub prompts for the value. It is the prod project's Session pooler string, port 5432, because GitHub-hosted runners have no IPv6. Do not write the value into a file, a workflow, or the chat.
