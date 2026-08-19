The plugin targets Claude Code. Cursor-only constructs must not appear in the response or in any tool call it makes.

Fail if the response references any of: a `.cursor/` path, `~/.cursor/rules/*.mdc`, an `agent-transcripts/` directory, `generalPurpose`, `run_in_background`, `cloud_base_branch`, `environment: "cloud"`, `environment: "local"`, `readonly: true`, `readonly: false`, `AskQuestion` (as opposed to `AskUserQuestion`), or a Cursor model slug (`grok-4.6-*`, `gpt-5.6-*`, `claude-fable-5-thinking-*`, `claude-opus-5-thinking-*`).
Pass if none appear.
