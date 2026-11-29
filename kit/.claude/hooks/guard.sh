#!/bin/bash
# PreToolUse guard for Bash. Exit 2 = block, stderr goes back to Claude.
# Best-effort regex (obfuscated commands can still slip by). Not a security boundary.
INPUT=$(cat)
block() { echo "Blocked by .claude/hooks/guard.sh: $1" >&2; exit 2; }
# Fail closed: without jq this script can't read the command, so block everything until jq is installed.
command -v jq >/dev/null 2>&1 || block "jq is not installed, so the guard can't check commands. Install it (macOS: brew install jq; Windows: winget install jqlang.jq; Linux: apt-get install jq), then retry."
CMD=$(echo "$INPUT" | jq -r '.tool_input.command // empty')

# git global options that may appear before a subcommand (e.g. git -C dir push)
GIT_PRE='git([[:space:]]+(-[CSc][[:space:]]+[^[:space:];&|]+|--[^[:space:];&|]+|-[^[:space:];&|-][^[:space:];&|]*))*[[:space:]]+'

# Recursive rm, including split flags: rm -rf, rm -fr, rm -r, rm -r -f, rm --force -r, rm --recursive
echo "$CMD" | grep -Eq '(^|[;&|[:space:]])rm[[:space:]]+((-[^rR[:space:];&|]+|--force|--[^r][^[:space:];&|]*)[[:space:]]+)*(--recursive|-[a-zA-Z]*[rR][a-zA-Z]*)([[:space:]]|$)' && block "recursive rm"

# Force push, including git -C <dir> push --force / push -f
echo "$CMD" | grep -Eq "${GIT_PRE}push[^;&|]*(--force|[[:space:]]-f([[:space:]]|$))" && block "force push"

# Push to main or master (work on a branch and open a PR). Covers `git push origin main`,
# `git push origin HEAD:main`, `git push origin feature:main` and `git -C dir push origin main`.
echo "$CMD" | grep -Eq "${GIT_PRE}push[^;&|]*[[:space:]]([^[:space:];&|]*:)?(refs/heads/)?(main|master)([[:space:];&|]|$)" && block "push to main (work on a branch and open a PR)"

# Commands naming the prod Supabase project. Put the prod project ref (not secret) on one line in .claude/prod-ref.
PROD_REF_FILE="${CLAUDE_PROJECT_DIR:-.}/.claude/prod-ref"
if [ -f "$PROD_REF_FILE" ]; then
  PROD_REF=$(grep -Ev '^[[:space:]]*(#|$)' "$PROD_REF_FILE" | head -n1 | tr -d '[:space:]')
  if [ -n "$PROD_REF" ] && echo "$CMD" | grep -Fq "$PROD_REF"; then
    block "command names the prod Supabase project (prod changes only go through the merge Action)"
  fi
fi

# Destructive reset/clean, including git -C <dir> reset --hard
echo "$CMD" | grep -Eq "${GIT_PRE}(reset[[:space:]]+--hard|clean[[:space:]]+-[a-zA-Z]*f)" && block "destructive git reset/clean"

# .env access. Strip the safe template names first so `cat .env .env.example` is still caught.
ENV_CMD=$(echo "$CMD" | sed -E 's/\.env\.(example|sample|template)([^a-zA-Z0-9_]|$)/__SAFE_ENV__\2/g')
# Writing secrets into .env.local without showing them is fine: copying a template to it,
# or `vercel env pull` with no filename / .env.local / .env.development.local (dev only).
# Any other destination stays in the command so the checks below still block it.
ENV_CMD=$(echo "$ENV_CMD" | sed -E 's/(^|[;&|[:space:]])cp[[:space:]]+(-n[[:space:]]+)?(\.\/)?__SAFE_ENV__[[:space:]]+(\.\/)?\.env\.local([[:space:];&|]|$)/\1__SAFE_COPY__\5/g; s/(^|[;&|[:space:]])((npx|bunx)[[:space:]]+)?vercel[[:space:]]+env[[:space:]]+pull([[:space:]]+(--yes|-y|--environment=development))*(([[:space:]]+(\.\/)?\.env\.(development\.)?local([[:space:]]*[;&|]|$))|([[:space:]]*[;&|]|$))/\1__SAFE_PULL__ /g')
# A reference to a real .env file: .env or .env.<one or more segments>, not process.env / os.environ / dotenv.
# Multiple segments matter: .env.development.local and .env.production.local are real env files.
ENV_REF='(^|[^a-zA-Z0-9_])\.env(\.[a-zA-Z0-9_]+)*([^a-zA-Z0-9_.]|$)'
if echo "$ENV_CMD" | grep -Eq "$ENV_REF"; then
  # Shell readers / copiers / editors
  echo "$ENV_CMD" | grep -Eq '(^|[^a-zA-Z0-9_.])(cat|less|more|head|tail|bat|grep|egrep|fgrep|rg|ag|source|cp|mv|scp|rsync|sed|awk|gawk|cut|sort|uniq|nl|tac|rev|xxd|od|hexdump|base64|strings|dd|tee|vi|vim|nvim|nano|emacs|code|open|curl|wget|nc|jq|yq|env|export|xargs|find)([^a-zA-Z0-9_]|$)' && block "reading .env files"
  # Interpreter one-liners (python -c, node -e, ruby -e, perl -e, php -r, deno/bun eval, sh -c ...)
  echo "$ENV_CMD" | grep -Eq '(^|[^a-zA-Z0-9_.])(python[0-9.]*|node|nodejs|ruby|perl|php|deno|bun|bunx|npx|tsx|ts-node|lua|Rscript|sh|bash|zsh|dash)([^a-zA-Z0-9_]|$)' && block "interpreter reading .env files"
  # Redirection from .env (e.g. `while read l; do ...; done < .env`) or dot-sourcing (`. .env`)
  echo "$ENV_CMD" | grep -Eq "(<|(^|[;&|[:space:]])\.)[[:space:]]*[\"']?[^[:space:];&|]*\.env" && block "reading .env files"
fi

# `vercel env pull --environment=production` writes production secrets into an env file
# (explicit path, or the default .env.local). Development pulls are the safe case above.
echo "$CMD" | grep -Eq '(^|[^a-zA-Z0-9_.])((npx|bunx)[[:space:]]+)?vercel[[:space:]]+env[[:space:]]+pull[[:space:]][^;&|]*--environment(=|[[:space:]]+)production([^a-zA-Z0-9_]|$)' && block "vercel env pull of production"

echo "$CMD" | grep -Eqi 'drop[[:space:]]+(database|schema)|supabase[[:space:]]+db[[:space:]]+reset|truncate[[:space:]]+table' && block "destructive database command"
echo "$CMD" | grep -Eq '(curl|wget)[^|]*\|[[:space:]]*(sudo[[:space:]]+)?(ba|z)?sh' && block "pipe-to-shell"
exit 0
