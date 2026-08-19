#!/usr/bin/env bash
# Validates the plugin against the Claude Code plugin schema.
set -uo pipefail
cd "$(dirname "$0")/.."
PLUGIN=pstack-claude-code
fail=0
note() { echo "FAIL: $*"; fail=1; }

python3 - "$PLUGIN" <<'PY'
import json, os, re, sys, pathlib
plugin = pathlib.Path(sys.argv[1])
bad = []

SKILL_KEYS = {"name", "description", "usage", "tags", "disable-model-invocation"}
AGENT_KEYS = {"name", "description", "model", "effort", "maxTurns", "tools",
              "disallowedTools", "skills", "memory", "background", "isolation"}
MODELS = {"opus", "sonnet", "haiku", "fable"}

def frontmatter(p):
    t = p.read_text()
    if not t.startswith("---\n"):
        return None
    end = t.find("\n---", 4)
    if end < 0:
        return None
    out = {}
    for line in t[4:end].split("\n"):
        m = re.match(r"^([A-Za-z_-]+):\s*(.*)$", line)
        if m:
            out[m.group(1)] = m.group(2)
    return out

# manifests
for m in [pathlib.Path(".claude-plugin/marketplace.json"), plugin / ".claude-plugin/plugin.json"]:
    try:
        json.loads(m.read_text())
    except Exception as e:
        bad.append(f"{m}: {e}")

pj = json.loads((plugin / ".claude-plugin/plugin.json").read_text())
mk = json.loads(pathlib.Path(".claude-plugin/marketplace.json").read_text())
entry = next(p for p in mk["plugins"] if p["name"] == pj["name"])
if entry.get("version") != pj.get("version"):
    bad.append(f"version mismatch: marketplace {entry.get('version')} vs plugin {pj.get('version')}")

# skills
skills = sorted((plugin / "skills").glob("*/SKILL.md"))
for s in skills:
    fm = frontmatter(s)
    if fm is None:
        bad.append(f"{s}: no YAML frontmatter"); continue
    extra = set(fm) - SKILL_KEYS
    if extra:
        bad.append(f"{s}: unsupported frontmatter keys {sorted(extra)}")
    name = fm.get("name")
    if not name:
        bad.append(f"{s}: missing name")
    elif name != s.parent.name:
        bad.append(f"{s}: name '{name}' != directory '{s.parent.name}'")
    elif not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", name):
        bad.append(f"{s}: name '{name}' is not kebab-case")
    if not fm.get("description"):
        bad.append(f"{s}: missing description")

# agents
agents = sorted((plugin / "agents").glob("*.md"))
for a in agents:
    fm = frontmatter(a)
    if fm is None:
        bad.append(f"{a}: no YAML frontmatter"); continue
    extra = set(fm) - AGENT_KEYS
    if extra:
        bad.append(f"{a}: unsupported agent keys {sorted(extra)}")
    name = fm.get("name")
    if not name or not re.fullmatch(r"[a-z0-9]+(-[a-z0-9]+)*", name):
        bad.append(f"{a}: name '{name}' is not kebab-case")
    elif name != a.stem:
        bad.append(f"{a}: name '{name}' != filename '{a.stem}'")
    if fm.get("model") and fm["model"] not in MODELS:
        bad.append(f"{a}: model '{fm['model']}' not in {sorted(MODELS)}")
    if fm.get("isolation") and fm["isolation"].strip('"') != "worktree":
        bad.append(f"{a}: isolation must be \"worktree\"")

print(f"skills: {len(skills)}  agents: {len(agents)}")
for b in bad:
    print("FAIL: " + b)
sys.exit(1 if bad else 0)
PY
rc=$?
[ "$rc" -eq 0 ] && echo "lint-plugin: clean"
exit "$rc"
