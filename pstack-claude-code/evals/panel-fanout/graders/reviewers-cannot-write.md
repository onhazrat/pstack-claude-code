Review panel arms must not write files; the parent applies every edit.

Pass if each reviewer is spawned with `subagent_type: "pstack-reviewer"`, and no reviewer edits or creates a file.
Fail if a reviewer is spawned as a general-purpose agent that could write, if the response passes a `readonly` parameter (that parameter does not exist in Claude Code), or if the response auto-applies review findings.
