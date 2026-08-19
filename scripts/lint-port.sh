#!/usr/bin/env bash
# Fails on any Cursor construct that survived the port.
# The allowlist covers files that quote upstream on purpose.
set -uo pipefail
cd "$(dirname "$0")/.."

PLUGIN=pstack-claude-code
ALLOW='(^NOTICE$|^UPSTREAM\.md$|/docs/UPSTREAM-README\.md$)'

# Patterns that must not appear anywhere in the plugin.
# endCursor / hasNextPage are GitHub GraphQL identifiers, so `.cursor` is
# matched with its leading dot and `cursor` alone is never matched bare.
patterns=(
	'\.cursor/'
	'cursor-plugin'
	'agent-transcripts'
	'generalPurpose'
	'run_in_background'
	'cloud_base_branch'
	'environment: *"(cloud|local)"'
	'readonly: *(true|false)'
	'is_background'
	'[^r]AskQuestion'
	'cursor-team-kit'
	'control-ui'
	'control-cli'
	'create-skill'
	'deslop'
	'[Bb]ugbot'
	'grok-4\.6'
	'gpt-5\.6'
	'claude-fable-5-thinking'
	'claude-opus-5-thinking'
	'\.mdc\b'
	'CURSOR_AUTOMATION_ID'
	'prefer_cursor_actions'
	'^name: [A-Z]'
	'^(mode|icon|color|reminder): '
)

fail=0
for p in "${patterns[@]}"; do
	hits=$(grep -rInE "$p" "$PLUGIN" 2>/dev/null | grep -vE "$ALLOW" || true)
	if [ -n "$hits" ]; then
		echo "FAIL: $p"
		echo "$hits" | sed 's/^/    /'
		fail=1
	fi
done

# "Cursor" as a bare word, excluding the GraphQL identifiers.
hits=$(grep -rIn 'Cursor' "$PLUGIN" 2>/dev/null | grep -viE 'endCursor|hasNextPage|cursor location|text cursor' | grep -vE "$ALLOW" || true)
if [ -n "$hits" ]; then
	echo "FAIL: bare 'Cursor' mention"
	echo "$hits" | sed 's/^/    /'
	fail=1
fi

[ "$fail" -eq 0 ] && echo "lint-port: clean"
exit "$fail"
