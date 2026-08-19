#!/usr/bin/env bash
# UserPromptSubmit hook. Prints the poteto-mode reminder only for sessions
# that armed it, so an installed plugin stays silent until /poteto-mode runs.
set -euo pipefail

store="${CLAUDE_PLUGIN_DATA:-$HOME/.claude/plugins/data/pstack-claude-code}/sticky"
[ -d "$store" ] || exit 0

payload=$(cat 2>/dev/null || true)
session=$(printf '%s' "$payload" | sed -n 's/.*"session_id"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p')
[ -n "$session" ] || exit 0
[ -f "$store/$session" ] || exit 0

echo "New task? Playbook match or rigor needed -> apply /poteto-mode. Casual turn or user opts out -> don't. If the user opted out, run \"\${CLAUDE_PLUGIN_ROOT}/hooks/poteto-sticky.sh\" off $session and stop reminding."
