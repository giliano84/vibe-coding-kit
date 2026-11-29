#!/bin/bash
# Stop / Notification: desktop notification, falls back to terminal bell.
MSG="${1:-Claude Code needs your attention}"
if command -v osascript >/dev/null 2>&1; then
  osascript -e "display notification \"$MSG\" with title \"Claude Code\""
elif command -v notify-send >/dev/null 2>&1; then
  notify-send "Claude Code" "$MSG"
else
  { printf '\a' > /dev/tty; } 2>/dev/null
fi
exit 0
