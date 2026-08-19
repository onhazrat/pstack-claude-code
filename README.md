# pstack for Claude Code

A port of **[pstack](https://github.com/cursor/plugins/tree/main/pstack)** to Claude Code.

pstack was created by [Lauren Tan](https://x.com/poteto) and published for Cursor at [cursor/plugins](https://github.com/cursor/plugins/tree/main/pstack) under the MIT License. The engineering ideas, the principles, the playbooks, and the prose are hers. This repository adapts them to the Claude Code runtime, and any porting bug is mine.

Not affiliated with or endorsed by Cursor, Anysphere, or Anthropic.

## Install

```bash
claude plugin marketplace add onhazrat/pstack-claude-code
claude plugin install pstack-claude-code@pstack-claude-code
```

Then, in Claude Code:

1. `/setup-pstack` to pick which model runs each role.
2. `/poteto-mode` at the start of anything that needs rigor.

`claude plugin details pstack-claude-code` lists everything the plugin registered and what it costs in tokens.

## What you get

45 skills, 4 subagents, 21 principles, and 23 playbooks. [The plugin README](./pstack-claude-code/README.md) is the tour; [the guide](./pstack-claude-code/docs/guide/README.md) walks a first real task end to end.

The short version: `/poteto-mode` matches your task to a playbook, copies its steps into a task list, and routes to the other skills as the steps need them. The rest are situational.

## What changed from upstream

[UPSTREAM.md](./UPSTREAM.md) has the full table. The load-bearing differences:

- **Models.** Cursor's mixed-vendor roster becomes Claude Code's four models. Judgment and prose go to `fable`, precise code to `opus`, mechanical code to `sonnet`, breadth to `haiku`. Review panels run all four.
- **Parallelism.** Cursor cloud workers become background agents with `isolation: "worktree"`, so N workers cannot write over each other.
- **Config.** `~/.cursor/rules/pstack-models.mdc` becomes `~/.claude/pstack-models.md`, imported from your global `CLAUDE.md`.
- **Sticky mode.** Cursor's `mode: true` frontmatter has no equivalent, so a `UserPromptSubmit` hook does the same job, armed per session by `/poteto-mode` and silent otherwise.
- **Missing built-ins.** `/create-skill` becomes the bundled `authoring-skills`. `/deslop` becomes `/simplify` plus `unslop`. `control-cli` and `control-ui` become the project's own `verify-*` skill. `/loop` and plan mode already exist here, so those parts port unchanged.

One thing the port cannot preserve: upstream's review panels get **cross-vendor** diversity, and Claude Code has one vendor. The four-arm panels survive, but they compare capability rather than vendor blind spots. UPSTREAM.md says more.

## Repository layout

```
.claude-plugin/marketplace.json   the marketplace manifest
pstack-claude-code/               the plugin itself
scripts/lint-port.sh              fails on any surviving Cursor construct
scripts/lint-plugin.sh            validates manifests and frontmatter
scripts/lint-links.sh             resolves every relative markdown link
plugins/                          the upstream clone, gitignored, kept for resyncs
```

The three linters are the port's completeness proof and its regression net for future resyncs. Run all three plus the tool bundle's tests:

```bash
./scripts/lint-port.sh && ./scripts/lint-plugin.sh && ./scripts/lint-links.sh
(cd pstack-claude-code/skills/poteto-mode/scripts && bun test orch watch-pr && bun run typecheck)
```

## License

MIT, derived from MIT. See [LICENSE](./LICENSE) and [NOTICE](./NOTICE). Upstream's README is archived verbatim at [pstack-claude-code/docs/UPSTREAM-README.md](./pstack-claude-code/docs/UPSTREAM-README.md).
