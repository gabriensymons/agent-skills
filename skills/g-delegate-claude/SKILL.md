---
name: g-delegate-claude
description: Plan and coordinate work in Claude Code with Opus, delegating scoped tasks to Sonnet or Haiku subagents. Use when explicitly invoked for this delegation workflow.
---

# Claude Delegation

Invoking this skill authorizes the Agent tool for this task; Claude Code otherwise
leaves subagents alone unless asked for them. The session-start injection described
below carries routing facts only and authorizes nothing. Use Opus for planning,
architecture decisions, coordination, integration, and final review. The user
selects Opus in the main chat's model picker; this skill does not switch the main
chat's model.

## Choose workers

Delegation has two axes: `subagent_type` picks the worker's tools and instructions,
and `model` picks its family. [`references/routing.md`](references/routing.md) is
the single source for both, and for the `fork` constraint. This skill is also a
Claude Code plugin whose `SessionStart` hook injects that same file, so it is
usually in context already; read it when it is not. Do not restate it here — a
second copy drifts.

Omit `model` to inherit the main chat's. Choose only the workers needed. If a
requested model or agent type is unavailable, report the affected work and ask
before substituting. Continue independent work that does not depend on that choice.

## Workflow

1. Inspect the relevant context and plan the smallest complete solution. Identify
   dependencies, completion criteria, and suitable tasks for delegation. Honor a
   request for planning only; otherwise carry the authorized task through execution.
2. Give each worker a clear outcome, necessary context, constraints, completion
   criteria, and ownership of files or deliverables. Use absolute filesystem paths
   for files and handoffs. Assign non-overlapping edits when workers run in parallel;
   sequence tasks that depend on each other.
3. Spawn each worker with its `subagent_type` and `model`, and give it a
   self-contained brief, honoring the `fork` constraint in `references/routing.md`.
   This skill does not ask for an `effort` override; leave it unset unless the user
   sets one.
4. Coordinate workers, resolve architecture questions, and integrate their results.
   Have workers report changed files or deliverables, verification evidence, and
   blockers. Review their work against the task's completion criteria.
5. Verify the integrated result with checks appropriate to the change. Report what
   was completed, which models handled delegated work, checks actually performed,
   and remaining gaps. Do not treat a worker's success report as proof that the
   integrated result works.

Workers run in the background and the harness reports when one finishes. Wait for
that notification; never predict or invent a worker's result.

## Install the routing hook

The plugin lives in this skill directory and loads from `~/.claude/skills/` as
`g-delegate-claude@skills-dir`, with no marketplace and no entry in
`settings.json`. The symlink the repository's install step already creates is the
whole installation; `/reload-plugins` picks it up without restarting. Run
`claude plugin disable g-delegate-claude@skills-dir` to stop the injection and
keep the skill.
