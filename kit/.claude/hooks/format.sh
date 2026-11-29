#!/bin/bash
# PostToolUse (Edit|Write): format with the project-local prettier if installed.
f=$(jq -r '.tool_input.file_path // empty')
[ -n "$f" ] || exit 0
P="${CLAUDE_PROJECT_DIR:-.}/node_modules/.bin/prettier"
[ -x "$P" ] && "$P" --write --ignore-unknown "$f" >/dev/null 2>&1
exit 0
