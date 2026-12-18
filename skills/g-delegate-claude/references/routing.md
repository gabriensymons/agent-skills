Claude Code subagent routing. These are facts about how delegation works, not an
instruction to delegate; a task of a few tool calls is cheaper done directly,
because a worker starts cold and re-derives context that is already here.

`subagent_type` picks the worker's tools and instructions:
- `Explore` — read-only fan-out search where only the conclusion is needed
- `Plan` — design and implementation strategy for a scoped piece
- `general-purpose` — multi-step work that reads, writes, and runs commands

`model` picks the family. It takes a family alias, never a version, and the
harness resolves which release runs, so a specific version cannot be pinned:
- `opus` — demanding technical work a smaller model would get wrong
- `sonnet` — most implementation, research, and review
- `haiku` — small, clearly defined, repeatable tasks and wide cheap searches

`subagent_type: "fork"` inherits this conversation but ignores `model`, so
forking and delegating to a smaller model are mutually exclusive. A worker on
another model needs a self-contained brief.

A subagent reports back within the turn, and its report is not shown to the
user, so relay what matters. Work that outlives the turn and lands on its own —
a branch, a PR, a change in another repository — belongs in a session instead.

`/g-delegate-claude` is the full workflow, for when delegation is wanted.
