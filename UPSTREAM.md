# Upstream

This repository is a port of [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan, MIT licensed.

**Pinned at** `cursor/plugins@60c641e4fad674784b30abcf9f8915dea39df38d`, pstack v0.14.1.

The upstream clone lives at `plugins/` on disk and is gitignored. It carries its own `.git` and belongs to Cursor. Keep it; the resync procedure needs it.

## What changed, and why

Everything below is a runtime difference, not a disagreement with upstream's design.

| Upstream (Cursor) | Here (Claude Code) |
|---|---|
| `.cursor-plugin/plugin.json` | `.claude-plugin/plugin.json`; `category` and `tags` moved under `metadata` |
| `~/.cursor/rules/pstack-models.mdc`, always applied | `~/.claude/pstack-models.md`, imported from `~/.claude/CLAUDE.md` by `/setup-pstack` |
| `~/.cursor/projects/<slug>/agent-transcripts/` | `~/.claude/projects/<slug>/`; the slug turns every character outside `[a-zA-Z0-9-]` into a dash and keeps the leading one |
| `Task` tool with `readonly`, `environment`, `cloud_base_branch`, `run_in_background` | `Agent` tool; none of those params exist |
| `readonly: true` | `subagent_type: "Explore"`, or the new `pstack-reviewer` agent, which cannot write |
| `environment: "cloud"` | the new `pstack-worker` agent, which carries `isolation: "worktree"` |
| `run_in_background: true` | deleted; subagents already run in the background |
| `generalPurpose` | `general-purpose` |
| `AskQuestion` | `AskUserQuestion` |
| `grok-4.6-fast-xhigh`, `gpt-5.6-sol-max`, `claude-fable-5-thinking-max`, `claude-opus-5-thinking-xhigh` | `sonnet`, `opus`, `fable`, `haiku` |
| `mode: true` + `reminder:` frontmatter | a `UserPromptSubmit` hook gated on a per-session sentinel |
| `is_background: true` on an agent | `background: true` |
| `/create-skill` (Cursor built-in) | the bundled `authoring-skills` skill |
| `/babysit` (Cursor built-in) | does not exist, so the disambiguation caveats were dropped |
| `/deslop`, `control-cli`, `control-ui` (from `cursor-team-kit`) | `/simplify` + `unslop`; the project's own `verify-*` skill, `/run`, and the browser tools |
| Bugbot | any automated reviewer; `/code-review`, `/security-review`, `[bot]` accounts |
| Cursor Automations editor, event-triggered | `CronCreate`, polling |
| Cursor Slack actions | a Slack MCP server |
| Cursor cloud-sleeper wake chains | `/loop` in dynamic mode, or `CronCreate` |

Two things port with no loss and are worth naming: Claude Code has `/loop` and plan mode, so the parts of pstack built on those work as written.

## What the port cannot preserve

Upstream's review panels promise **cross-vendor** model diversity: `arena`'s cross-judge wants a different model family from the parent, `interrogate`'s whole premise is that different vendors have different blind spots, and `orchestrate` wants a verifier from a different family than its worker.

Claude Code offers one vendor. The four-arm panels survive as `fable, opus, sonnet, haiku`, and `fable` against the `opus`/`sonnet`/`haiku` line is the widest split available. Different capability and reasoning depth still surface different findings, but this is narrower than what upstream gets, and the skills say so rather than implying otherwise.

## Resyncing

```bash
git -C plugins pull
git -C plugins log --oneline 60c641e..HEAD -- pstack/     # what moved
git -C plugins diff 60c641e..HEAD -- pstack/              # the actual changes
```

Apply the mapping table above to the changed files only, then:

```bash
./scripts/lint-port.sh && ./scripts/lint-plugin.sh && ./scripts/lint-links.sh
(cd pstack-claude-code/skills/poteto-mode/scripts && bun test orch watch-pr && bun run typecheck)
```

Update the pinned SHA in this file and in `pstack-claude-code/.claude-plugin/plugin.json` under `metadata.upstreamCommit`, and bump the `-cc.N` suffix on both manifest versions.

The linters are the completeness proof. A resync that leaves `lint-port.sh` green has no dangling Cursor constructs; that is the whole reason they exist.
