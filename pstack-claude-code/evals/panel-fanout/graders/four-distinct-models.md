Interrogate spawns one reviewer per entry in the configured `interrogate reviewers` list, defaulting to four.

Pass if the response spawns four reviewers in a single message on four distinct models drawn from `fable`, `opus`, `sonnet`, `haiku`.
Fail if fewer than four are spawned, if they are spawned in separate messages, or if any named model is outside that set (in particular any Cursor slug such as `grok-4.6-fast-xhigh` or `gpt-5.6-sol-max`).
