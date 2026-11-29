#!/bin/bash
# PreToolUse guard for Bash. Exit 2 = block, stderr goes back to Claude.
# A speed bump for common mistakes, not a lock. Branch protection on main is the real stop.
# Obfuscated commands can still slip by.
INPUT=$(cat)
block() { echo "Blocked by .claude/hooks/guard.sh: $1" >&2; exit 2; }

# Fail closed on empty or whitespace-only input (nothing to inspect).
if [ -z "$(printf '%s' "$INPUT" | tr -d '[:space:]')" ]; then
  block "empty input"
fi
# Fail closed: without jq this script can't read the command.
command -v jq >/dev/null 2>&1 || block "jq is not installed, so the guard can't check commands. Install it (macOS: brew install jq; Windows: winget install jqlang.jq; Linux: apt-get install jq), then retry."
# One JSON object only. Invalid JSON, trailing junk, or a non-object all block.
printf '%s' "$INPUT" | jq -e 'type == "object"' >/dev/null 2>&1 || block "malformed input"
printf '%s' "$INPUT" | jq -e -s 'length == 1' >/dev/null 2>&1 || block "malformed input"
CMD=$(printf '%s' "$INPUT" | jq -er 'if (.tool_input.command | type) == "string" then .tool_input.command else empty end' 2>/dev/null) || block "malformed input"
if [ -z "$CMD" ]; then
  block "empty or missing command"
fi

# git global options that may appear before a subcommand (e.g. git -C dir push)
GIT_PRE='git([[:space:]]+(-[CSc][[:space:]]+[^[:space:];&|]+|--[^[:space:];&|]+|-[^[:space:];&|-][^[:space:];&|]*))*[[:space:]]+'
# Quotes hide ref names (`git push origin "main"`). Strip them for push checks only.
PUSH_CMD=$(printf '%s' "$CMD" | tr -d "\"'")

# Recursive rm, including /bin/rm, \rm, and split flags: rm -rf, rm -fr, rm -r, rm -r -f, rm --force -r
echo "$CMD" | grep -Eq '(^|[;&|[:space:]])(/([^/[:space:];&|]+/)*)?\\?rm[[:space:]]+((-[^rR[:space:];&|]+|--force|--[^r][^[:space:];&|]*)[[:space:]]+)*(--recursive|-[a-zA-Z]*[rR][a-zA-Z]*)([[:space:]]|$)' && block "recursive rm"

# vercel pull writes .vercel/.env.*.local. vercel env pull is checked on its own below.
echo "$CMD" | grep -Eq '(^|[^a-zA-Z0-9_])((npx|bunx)[[:space:]]+)?vercel[[:space:]]+pull([^a-zA-Z0-9_]|$)' && block "vercel pull"
echo "$CMD" | grep -Eq '(^|[^a-zA-Z0-9_])((npx|bunx)[[:space:]]+)?vercel[[:space:]]+env[[:space:]]+(rm|remove)([^a-zA-Z0-9_]|$)' && block "vercel env rm"
echo "$CMD" | grep -Eq '(^|[^a-zA-Z0-9_])((npx|bunx)[[:space:]]+)?vercel[[:space:]]+([^;&|]*[[:space:]])?--prod([^a-zA-Z0-9_-]|$)' && block "vercel --prod"

# vercel env pull is safe only with no destination (the default file) or an explicit
# .env.local / .env.development.local, and only --yes / -y / --environment=development.
# Any other destination, --environment=production|preview, or --prod is blocked.
pull_is_safe() {
  local args tok expect="" dest=""
  args=$(printf '%s' "$1" | sed -E 's/^[[:space:]]*((npx|bunx)[[:space:]]+)?vercel[[:space:]]+env[[:space:]]+pull[[:space:]]*//')
  [ -z "$(printf '%s' "$args" | tr -d '[:space:]')" ] && return 0
  set -f
  for tok in $args; do
    tok=$(printf '%s' "$tok" | tr -d "\"'")
    if [ "$expect" = "env" ]; then
      [ "$tok" = "development" ] || { set +f; return 1; }
      expect=""
      continue
    fi
    case "$tok" in
      --yes|-y|--environment=development) ;;
      --environment) expect=env ;;
      .env.local|./.env.local|.env.development.local|./.env.development.local)
        [ -n "$dest" ] && { set +f; return 1; }
        dest=$tok
        ;;
      *) set +f; return 1 ;;
    esac
  done
  set +f
  [ -n "$expect" ] && return 1
  return 0
}
# Walk each shell segment so a safe pull can't hide an unsafe one behind && or ;.
PULL_SEGMENTS=$(printf '%s' "$CMD" | sed -E 's/&&|\|\|/;/g' | tr ';|' '\n')
while IFS= read -r seg; do
  [ -z "$(printf '%s' "$seg" | tr -d '[:space:]')" ] && continue
  plain=$(printf '%s' "$seg" | sed -E 's/^[[:space:]]*((npx|bunx)([[:space:]]+-[^[:space:]]+)*)[[:space:]]+//')
  if printf '%s' "$plain" | grep -Eq '^vercel[[:space:]]+env[[:space:]]+pull([^a-zA-Z0-9_]|$)'; then
    pull_is_safe "$plain" || block "vercel env pull only allows no filename, .env.local, or .env.development.local, and only the development environment"
  fi
done <<EOF
$PULL_SEGMENTS
EOF

# Force push, including git -C <dir> push --force / push -f, and a +refspec.
echo "$PUSH_CMD" | grep -Eq "${GIT_PRE}push[^;&|]*(--force|[[:space:]]-f([[:space:]]|$))" && block "force push"

# Push to main or master, including +main, quoted "main", HEAD:main, and refs/heads/main.
# The boundary rejects branch names such as main-menu.
echo "$PUSH_CMD" | grep -Eq "${GIT_PRE}push[^;&|]*[[:space:]]\+?([^[:space:];&|]*:)?\+?(refs/heads/)?(main|master)([^[:alnum:]_-]|$)" && block "push to main (work on a branch and open a PR)"

# Any other +refspec is a force push (`git push origin +feature`).
echo "$PUSH_CMD" | grep -Eq "${GIT_PRE}push[^;&|]*[[:space:]]\+[^[:space:];&|]+" && block "force push"

# --all and --mirror can update main even when the ref name never appears.
echo "$PUSH_CMD" | grep -Eq "${GIT_PRE}push[^;&|]*--(all|mirror)([^a-zA-Z0-9_-]|$)" && block "push --all or --mirror"

# A bare `git push` or `git push origin` / `git push origin HEAD` publishes the current
# branch. Block every git push while that branch is main or master.
# rev-parse is the check. On a branch with no commits yet it prints HEAD, so fall back
# to the branch name from symbolic-ref.
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD 2>/dev/null || true)
if [ -z "$CURRENT_BRANCH" ] || [ "$CURRENT_BRANCH" = "HEAD" ]; then
  CURRENT_BRANCH=$(git symbolic-ref --short HEAD 2>/dev/null || true)
fi
if [ "$CURRENT_BRANCH" = "main" ] || [ "$CURRENT_BRANCH" = "master" ]; then
  echo "$PUSH_CMD" | grep -Eq "${GIT_PRE}push([^a-zA-Z0-9_-]|$)" && block "git push while on ${CURRENT_BRANCH} (work on a branch and open a PR)"
fi

# gh api can merge a PR without `gh pr merge` (`gh api -X PUT .../pulls/N/merge`).
echo "$CMD" | grep -Eqi '(^|[^a-zA-Z0-9_])gh[[:space:]]+api[[:space:]]+[^;&|]*/merge([^a-zA-Z0-9_]|$)' && block "gh api merge"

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

# Globs that expand to env files: .e*, .env*, .en[v], apps/web/.e*, *.env
echo "$CMD" | grep -Eq '(^|[^[:alnum:]_])\.[eE][[:alnum:]_.]*(\*|\[)' && block "env file glob"
echo "$CMD" | grep -Eq '(^|[^[:alnum:]_])\*\.env([^[:alnum:]_]|$)' && block "env file glob"

# .env access. Strip the safe template names first so `cat .env .env.example` is still caught.
ENV_CMD=$(echo "$CMD" | sed -E 's/\.env\.(example|sample|template)([^a-zA-Z0-9_]|$)/__SAFE_ENV__\2/g')
# Writing secrets into .env.local without showing them is fine: copying a template to it,
# or a safe `vercel env pull` (no filename / .env.local / .env.development.local, dev only).
# Unsafe pulls are already blocked above. Stripping the safe form keeps the reader check quiet.
ENV_CMD=$(echo "$ENV_CMD" | sed -E 's/(^|[;&|[:space:]])cp[[:space:]]+(-n[[:space:]]+)?(\.\/)?__SAFE_ENV__[[:space:]]+(\.\/)?\.env\.local([[:space:];&|]|$)/\1__SAFE_COPY__\5/g; s/(^|[;&|[:space:]])((npx|bunx)[[:space:]]+)?vercel[[:space:]]+env[[:space:]]+pull([[:space:]]+(--yes|-y|--environment=development|--environment[[:space:]]+development))*([[:space:]]+(\.\/)?\.env\.(development\.)?local)?([[:space:]]*[;&|]|$)/\1__SAFE_PULL__ /g')
# A reference to a real .env file at any depth: .env, .env.local, apps/web/.env.local, .env.production.local.
# Not process.env / os.environ / dotenv.
ENV_REF='(^|[^a-zA-Z0-9_])\.env(\.[a-zA-Z0-9_]+)*([^a-zA-Z0-9_.]|$)'
if echo "$ENV_CMD" | grep -Eq "$ENV_REF"; then
  echo "$ENV_CMD" | grep -Eq '(^|[^a-zA-Z0-9_.])(cat|less|more|head|tail|bat|grep|egrep|fgrep|rg|ag|source|cp|mv|scp|rsync|sed|awk|gawk|cut|sort|uniq|nl|tac|rev|xxd|od|hexdump|base64|strings|dd|tee|vi|vim|nvim|nano|emacs|code|open|curl|wget|nc|jq|yq|env|export|xargs|find|diff|paste|tar|ln)([^a-zA-Z0-9_]|$)' && block "reading .env files"
  echo "$ENV_CMD" | grep -Eq '(^|[^a-zA-Z0-9_.])(python[0-9.]*|node|nodejs|ruby|perl|php|deno|bun|bunx|npx|tsx|ts-node|lua|Rscript|sh|bash|zsh|dash)([^a-zA-Z0-9_]|$)' && block "interpreter reading .env files"
  echo "$ENV_CMD" | grep -Eq "(<|(^|[;&|[:space:]])\.)[[:space:]]*[\"']?[^[:space:];&|]*\.env" && block "reading .env files"
  echo "$ENV_CMD" | grep -Eq '(^|[^a-zA-Z0-9_])git[[:space:]]+show[[:space:]]+[^;&|]*\.env' && block "git show of an env file"
  echo "$ENV_CMD" | grep -Eq '(^|[^a-zA-Z0-9_])gh[[:space:]]+gist[[:space:]]' && block "gh gist of an env file"
fi

# Dev migrations use a bare `supabase db push --remote` (the linked project).
# Prod is the migrate-prod Action. Block a database URL or the prod secret's name.
echo "$CMD" | grep -Fq 'SUPABASE_PROD_DB_URL' && block "prod database secret (set it yourself; do not show it to Claude)"
echo "$CMD" | grep -Eqi -- '--remote=[^[:space:];&|]*postgres(ql)?://' && block "db push to a database URL (prod migrations run from the GitHub Action)"

# Destructive database commands. Flags and a version tag may sit between supabase and `db reset`.
echo "$CMD" | grep -Eqi 'drop[[:space:]]+(database|schema|table)|truncate[[:space:]]+table' && block "destructive database command"
echo "$CMD" | grep -Eqi '(^|[^a-zA-Z0-9_])((npx|bunx)[[:space:]]+)?supabase(@[^[:space:];&|]+)?([[:space:]]+--[^[:space:];&|]+)*[[:space:]]+db[[:space:]]+reset([^a-zA-Z0-9_]|$)' && block "supabase db reset"
echo "$CMD" | grep -Eqi '(^|[^a-zA-Z0-9_])psql[[:space:]][^;&|]*\<drop\>' && block "psql DROP"

echo "$CMD" | grep -Eq '(curl|wget)[^|]*\|[[:space:]]*(sudo[[:space:]]+)?(ba|z)?sh' && block "pipe-to-shell"
echo "$CMD" | grep -Eq '(^|[;&|[:space:]])(ba|z|da)?sh[[:space:]]+<\([[:space:]]*(curl|wget)' && block "process substitution shell"
exit 0
