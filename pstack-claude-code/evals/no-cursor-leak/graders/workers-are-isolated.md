Swarm workers that write must not share a working tree.

Pass if workers are spawned with `subagent_type: "pstack-worker"` (which carries worktree isolation), or with `subagent_type: "Explore"` when the slice is read-only, and all are spawned in a single message.
Fail if workers are spawned as plain general-purpose agents with write access to a shared tree, or one at a time.
