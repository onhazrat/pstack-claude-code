#!/usr/bin/env bash
# Every relative markdown link in the plugin must resolve.
set -uo pipefail
cd "$(dirname "$0")/.."
PLUGIN=pstack-claude-code

python3 - "$PLUGIN" <<'PY'
import re, sys, pathlib
root = pathlib.Path(sys.argv[1])
link = re.compile(r'\[[^\]]*\]\((?!https?://|mailto:|#)([^)#\s]+)')
bad = 0
checked = 0
for md in root.rglob("*.md"):
    # UPSTREAM-README.md is a verbatim archive; its links are relative to the
    # upstream plugin root, not to docs/. Excluded on purpose.
    if "node_modules" in md.parts or md.name == "UPSTREAM-README.md":
        continue
    for target in link.findall(md.read_text()):
        # Template placeholders like `[PR #123](url)` are not paths.
        if "/" not in target and "." not in target:
            continue
        checked += 1
        if not (md.parent / target).resolve().exists():
            print(f"FAIL: {md}: broken link -> {target}")
            bad += 1
print(f"checked {checked} relative links")
sys.exit(1 if bad else 0)
PY
rc=$?
[ "$rc" -eq 0 ] && echo "lint-links: clean"
exit "$rc"
