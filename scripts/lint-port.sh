#!/usr/bin/env bash
# Fails on any Cursor construct that survived the port.
#
# Each rule is "pattern<TAB>extra-allow-regex". The global allowlist covers
# files that quote upstream on purpose; a per-rule allow covers the few places
# where a Cursor token is kept deliberately (backward-compatible bot detection,
# prose that names what upstream did).
set -uo pipefail
cd "$(dirname "$0")/.."

PLUGIN=pstack-claude-code
# evals/ graders name the forbidden constructs on purpose; that is their job.
ALLOW='(/NOTICE:|/UPSTREAM\.md:|/docs/UPSTREAM-README\.md:|/node_modules/|/evals/)'

# `.cursor` is always matched with its leading dot or a word boundary that
# cannot hit GitHub GraphQL's endCursor / hasNextPage identifiers.
rules=(
	'\.cursor/	'
	'cursor-plugin	'
	'agent-transcripts	'
	'generalPurpose	'
	'run_in_background	'
	'cloud_base_branch	'
	'environment: *"(cloud|local)"	'
	'readonly: *(true|false)	'
	'is_background	'
	'[^r]AskQuestion	'
	'cursor-team-kit	'
	'control-ui	/README\.md:'
	'control-cli	/README\.md:'
	'create-skill	/skills/authoring-skills/'
	'deslop	(/docs/guide/05-build-and-clean\.md:|/README\.md:)'
	'[Bb]ugbot	/scripts/watch-pr/'
	'grok-4\.6	'
	'gpt-5\.6	'
	'claude-fable-5-thinking	'
	'claude-opus-5-thinking	'
	'\.mdc\b	'
	'CURSOR_AUTOMATION_ID	/scripts/watch-pr/'
	'prefer_cursor_actions	'
	'cloud[- _]?(agent|worker|sleeper|base)	'
	'^name: [A-Z]	'
	'^(mode|icon|color|reminder): 	'
)

fail=0
for rule in "${rules[@]}"; do
	pattern="${rule%%$'\t'*}"
	extra="${rule##*$'\t'}"
	hits=$(grep -rInE "$pattern" "$PLUGIN" 2>/dev/null | grep -vE "$ALLOW" || true)
	[ -n "$extra" ] && hits=$(printf '%s' "$hits" | grep -vE "$extra" || true)
	if [ -n "$hits" ]; then
		echo "FAIL: $pattern"
		echo "$hits" | sed 's/^/    /'
		fail=1
	fi
done

# "Cursor" as a bare word, excluding GraphQL identifiers and the deliberate
# attribution prose in the README, which has to name what it is a port of.
hits=$(grep -rIn 'Cursor' "$PLUGIN" 2>/dev/null \
	| grep -viE 'endCursor|hasNextPage|cursor location|text cursor' \
	| grep -vE "$ALLOW" \
	| grep -vE '/README\.md:' || true)
if [ -n "$hits" ]; then
	echo "FAIL: bare 'Cursor' mention"
	echo "$hits" | sed 's/^/    /'
	fail=1
fi

[ "$fail" -eq 0 ] && echo "lint-port: clean"
exit "$fail"
