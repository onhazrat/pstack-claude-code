#!/usr/bin/env bash
# Arms or disarms poteto-mode stickiness for one session.
#   poteto-sticky.sh on  <session_id>
#   poteto-sticky.sh off <session_id>
set -euo pipefail

action="${1:-}"
session="${2:-}"
store="${CLAUDE_PLUGIN_DATA:-$HOME/.claude/plugins/data/pstack-claude-code}/sticky"

if [ -z "$action" ] || [ -z "$session" ]; then
	echo "usage: poteto-sticky.sh on|off <session_id>" >&2
	exit 2
fi

case "$action" in
	on)
		mkdir -p "$store"
		: > "$store/$session"
		echo "poteto-mode sticky: on"
		;;
	off)
		rm -f "$store/$session"
		echo "poteto-mode sticky: off"
		;;
	*)
		echo "unknown action: $action" >&2
		exit 2
		;;
esac

# Sentinels outlive their sessions. Prune anything older than a week so the
# store cannot grow without bound.
[ -d "$store" ] && find "$store" -type f -mtime +7 -delete 2>/dev/null || true
