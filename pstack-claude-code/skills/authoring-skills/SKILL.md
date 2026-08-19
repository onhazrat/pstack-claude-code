---
name: authoring-skills
description: The SKILL.md contract for Claude Code. Use when writing or editing a SKILL.md, an agent definition, or any other agent-facing prose, and whenever another skill hands you skill authoring.
disable-model-invocation: true
---

# Authoring skills

Claude Code has no built-in skill-authoring skill, so pstack carries the contract itself. This skill is what the other skills mean when they say "hand it to skill authoring".

A skill is a file some future agent will follow without you there to clarify. That is a higher bar than human prose, not a lower one. An unhelpful sentence does not get skimmed past; it gets obeyed.

## The frontmatter

Five keys exist. Anything else is ignored at best and a parse failure at worst.

```yaml
---
name: kebab-case-name
description: What this does and when to use it.
disable-model-invocation: true
---
```

- `name` is required, kebab-case, and must match the directory. `skills/how/SKILL.md` is `name: how`. A mismatch means the skill loads under a name nobody types.
- `description` is the trigger. It is the only part of the skill the model sees before deciding to load it, so it has to carry both what the skill does and the phrasings that should fire it. Quote it, or use `description: >-` with indented continuation lines, when punctuation or wrapping requires it. Keep it one YAML scalar.
- `disable-model-invocation: true` means the skill fires only when the user types it. Default to this. A skill that auto-triggers on a description match competes with every other skill for the same words, and a false positive costs the user a derailed turn. Leave it off only when you want the model to reach for the skill unprompted, and you have written a description precise enough to deserve that.
- `usage` and `tags` exist and are rarely worth it.

There is no `mode`, `icon`, `color`, or `reminder`. Sticky behavior comes from a hook, not from frontmatter.

## Structure

Put the rule before the reasoning. An agent reading under budget takes the first sentence of each section and moves on, so the first sentence has to be the instruction.

Push detail into `references/` and name the file from the skill body. A 400-line SKILL.md is read badly by everyone; a 60-line SKILL.md that points at four reference files is read well and costs less when the reference is not needed. That is progressive disclosure and it is the main structural lever you have.

Reference bundled files by path relative to the skill directory. Reach for `${CLAUDE_PLUGIN_ROOT}` when a hook or a shell command needs an absolute path to something the plugin ships.

## Prose

Apply the **unslop** skill to every line. Then apply it again to what you rewrote.

Write the instruction, not the narration. "Spawn one reviewer per configured model" is an instruction. "It is important to consider spawning reviewers" is narration, and an agent cannot act on it.

Name the failure the rule prevents. A rule with its failure attached survives contact with an agent that thinks it knows better. A bare rule does not.

Never write a rule you cannot state a trigger for. If you cannot say when it applies, it will be applied always or never, and both are wrong.

## Before shipping

Read it as the agent: no memory of this conversation, no access to your intent, one pass. Every ambiguity you can only resolve from context is a bug.

Check that `name` matches the directory, that the frontmatter has no invented keys, and that every relative link resolves.

Run `claude plugin details <plugin>` after installing. It reports the component inventory and the projected token cost, which is the fastest way to catch a skill that failed to load or one that costs more than it earns.
