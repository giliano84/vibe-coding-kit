#!/bin/bash
# PreToolUse guard for Bash. Exit 2 = block, stderr goes back to Claude.
# Best-effort regex (obfuscated commands can still slip by). Not a security boundary.
INPUT=$(cat)
CMD=$(echo "$INPUT" | jq -r '.tool_input.command // empty')
block() { echo "Blocked by .claude/hooks/guard.sh: $1" >&2; exit 2; }

# git global options that may appear before a subcommand (e.g. git -C dir push)
GIT_PRE='git([[:space:]]+(-[CSc][[:space:]]+[^[:space:];&|]+|--[^[:space:];&|]+|-[^[:space:];&|-][^[:space:];&|]*))*[[:space:]]+'

# Recursive rm, including split flags: rm -rf, rm -fr, rm -r, rm -r -f, rm --force -r, rm --recursive
echo "$CMD" | grep -Eq '(^|[;&|[:space:]])rm[[:space:]]+((-[^rR[:space:];&|]+|--force|--[^r][^[:space:];&|]*)[[:space:]]+)*(--recursive|-[a-zA-Z]*[rR][a-zA-Z]*)([[:space:]]|$)' && block "recursive rm"

# Force push, including git -C <dir> push --force / push -f
echo "$CMD" | grep -Eq "${GIT_PRE}push[^;&|]*(--force|[[:space:]]-f([[:space:]]|$))" && block "force push"

# Destructive reset/clean, including git -C <dir> reset --hard
echo "$CMD" | grep -Eq "${GIT_PRE}(reset[[:space:]]+--hard|clean[[:space:]]+-[a-zA-Z]*f)" && block "destructive git reset/clean"

# .env access. Strip the safe template names first so `cat .env .env.example` is still caught.
ENV_CMD=$(echo "$CMD" | sed -E 's/\.env\.(example|sample|template)([^a-zA-Z0-9_]|$)/__SAFE_ENV__\2/g')
# A reference to a real .env file: .env or .env.<something>, not process.env / os.environ / dotenv
ENV_REF='(^|[^a-zA-Z0-9_])\.env(\.[a-zA-Z0-9_]+)?([^a-zA-Z0-9_.]|$)'
if echo "$ENV_CMD" | grep -Eq "$ENV_REF"; then
  # Shell readers / copiers / editors
  echo "$ENV_CMD" | grep -Eq '(^|[^a-zA-Z0-9_.])(cat|less|more|head|tail|bat|grep|egrep|fgrep|rg|ag|source|cp|mv|scp|rsync|sed|awk|gawk|cut|sort|uniq|nl|tac|rev|xxd|od|hexdump|base64|strings|dd|tee|vi|vim|nvim|nano|emacs|code|open|curl|wget|nc|jq|yq|env|export|xargs|find)([^a-zA-Z0-9_]|$)' && block "reading .env files"
  # Interpreter one-liners (python -c, node -e, ruby -e, perl -e, php -r, deno/bun eval, sh -c ...)
  echo "$ENV_CMD" | grep -Eq '(^|[^a-zA-Z0-9_.])(python[0-9.]*|node|nodejs|ruby|perl|php|deno|bun|bunx|npx|tsx|ts-node|lua|Rscript|sh|bash|zsh|dash)([^a-zA-Z0-9_]|$)' && block "interpreter reading .env files"
  # Redirection from .env (e.g. `while read l; do ...; done < .env`) or dot-sourcing (`. .env`)
  echo "$ENV_CMD" | grep -Eq "(<|(^|[;&|[:space:]])\.)[[:space:]]*[\"']?[^[:space:];&|]*\.env" && block "reading .env files"
fi

echo "$CMD" | grep -Eqi 'drop[[:space:]]+(database|schema)|supabase[[:space:]]+db[[:space:]]+reset|truncate[[:space:]]+table' && block "destructive database command"
echo "$CMD" | grep -Eq '(curl|wget)[^|]*\|[[:space:]]*(sudo[[:space:]]+)?(ba|z)?sh' && block "pipe-to-shell"
exit 0
