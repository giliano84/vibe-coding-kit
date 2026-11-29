#!/bin/bash
# Reads session JSON on stdin; prints: [Model] dir (branch) | ctx % | $cost
input=$(cat)
MODEL=$(echo "$input" | jq -r '.model.display_name // "?"')
DIR=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // "."')
PCT=$(echo "$input" | jq -r '.context_window.used_percentage // 0' | cut -d. -f1)
COST=$(echo "$input" | jq -r '.cost.total_cost_usd // 0')
BRANCH=$(git -C "$DIR" branch --show-current 2>/dev/null)
printf '[%s] %s%s | ctx %s%% | $%.2f\n' "$MODEL" "${DIR##*/}" "${BRANCH:+ ($BRANCH)}" "$PCT" "$COST"
