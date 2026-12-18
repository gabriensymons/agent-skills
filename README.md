# Agent Skills

Planner/worker delegation for Claude Code and Codex, plus a small project-memory
toolkit. The `delegate-*` skills keep the strongest model in the main chat for
planning, architecture and review, and hand scoped tasks to cheaper, faster
subagents with clear briefs, file ownership and completion criteria. The main chat
verifies the integrated result instead of trusting a worker's report. The other
skills give every project the same durable memory: an `AGENTS.md`, a master TODO,
saved plans, ideas and checklists, and a handoff that leaves the next session an
exact next step.

## Skills

| Skill | What it does |
| --- | --- |
| `delegate-claude` | Claude Code: plan and review with Opus, delegate scoped work to Sonnet or Haiku subagents. Ships a plugin whose SessionStart hook injects the routing facts. |
| `delegate-astra` | Codex: plan and review with Astra, delegate scoped work to Sol, Terra or Luna subagents. |
| `setup-repo` | Create a GitHub repo with agent settings and a domain-tailored `/save-idea`, then hand off to `setup-project-memory`. |
| `setup-project-memory` | Create or update `AGENTS.md`, wire it into `CLAUDE.md`, and recommend where docs and planning live. |
| `create-master-todo` | Maintain `00-MASTER-TODO.md`: status, order, dependencies, verification and learnings. |
| `save-plan` | Save an implementation plan as dated Markdown with metadata and overwrite protection. |
| `save-idea` | Save an idea the same way. |
| `save-todo` | Save a focused checklist the same way. |
| `handoff-project` | Update the decision log, roadmap and tracker, then save a continuation note. |
| `generate-assets` | Resize one source image into React Native iOS and Android icons and splash screens. |

A new project typically runs `setup-repo` → `setup-project-memory` →
`create-master-todo`.

## Install

Clone the repo, then symlink each skill into the agent's skills directory.

```sh
git clone https://github.com/gabriensymons/agent-skills.git ~/code/agent-skills
```

### Claude Code

```sh
mkdir -p ~/.claude/skills
for dir in ~/code/agent-skills/skills/*/; do
  ln -sfn "${dir%/}" ~/.claude/skills/"$(basename "$dir")"
done
```

The `delegate-claude` plugin needs no extra step. Claude Code loads any
`~/.claude/skills/<name>/` folder that has a `.claude-plugin/` manifest as
`<name>@skills-dir`. Run `/reload-plugins` to load it without a restart. Its
SessionStart hook needs `jq` or `python3`. To keep the skill but stop the hook:

```sh
claude plugin disable delegate-claude@skills-dir
```

### Codex

```sh
mkdir -p ~/.agents/skills
for dir in ~/code/agent-skills/skills/*/; do
  ln -sfn "${dir%/}" ~/.agents/skills/"$(basename "$dir")"
done
```

To make Astra delegation the default in every repository, add this to your global
Codex `AGENTS.md`:

> For every user turn in the main chat, apply `$delegate-astra`. Delegate suitable
> work according to the skill; keep simple work in the main chat when delegation
> adds no value. This default does not apply inside delegated subagents.

Start a new session if a skill does not appear. The save helpers need only Python 3.

## License

[MIT](LICENSE)
