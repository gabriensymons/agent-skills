# Agent Skills

Planner/worker delegation for Claude Code and Codex, plus a small project-memory
toolkit. The `g-delegate-*` skills keep the strongest model in the main chat for
planning, architecture and review, and hand scoped tasks to cheaper, faster
subagents with clear briefs, file ownership and completion criteria. The main chat
verifies the integrated result instead of trusting a worker's report. The other
skills give every project the same durable memory: an `AGENTS.md`, a master TODO,
saved plans, ideas and checklists, and a handoff that leaves the next session an
exact next step.

## Skills

| Skill | What it does |
| --- | --- |
| `g-delegate-claude` | Claude Code: plan and review with Opus, delegate scoped work to Sonnet or Haiku subagents. Ships a plugin whose SessionStart hook injects the routing facts. |
| `g-delegate-astra` | Codex: plan and review with Astra, delegate scoped work to Sol, Terra or Luna subagents. |
| `g-setup-repo` | Create a GitHub repo with agent settings and a domain-tailored `/save-idea`, then hand off to `g-setup-project-memory`. |
| `g-setup-project-memory` | Create or update `AGENTS.md`, wire it into `CLAUDE.md`, and recommend where docs and planning live. |
| `g-create-master-todo` | Maintain `00-MASTER-TODO.md`: status, order, dependencies, verification and learnings. |
| `g-save-plan` | Save an implementation plan as dated Markdown with metadata and overwrite protection. |
| `g-save-idea` | Save an idea the same way. |
| `g-save-todo` | Save a focused checklist the same way. |
| `g-handoff-project` | Update the decision log, roadmap and tracker, then save a continuation note. |
| `g-generate-assets` | Resize one source image into React Native iOS and Android icons and splash screens. |

A new project typically runs `g-setup-repo` → `g-setup-project-memory` →
`g-create-master-todo`.

## Why the `g-` prefix

Every skill starts with `g-` so it never collides with a built-in command or a
project's own command of the same purpose. In a repo with a tailored `/save-idea`,
`/save-idea` is the project's version and `/g-save-idea` is the shared one, which
reads the project's guidance. Typing `/g-` in Claude Code or `$g-` in Codex also
lists all of them together.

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

The `g-delegate-claude` plugin needs no extra step. Claude Code loads any
`~/.claude/skills/<name>/` folder that has a `.claude-plugin/` manifest as
`<name>@skills-dir`. Run `/reload-plugins` to load it without a restart. Its
SessionStart hook needs `jq` or `python3`. To keep the skill but stop the hook:

```sh
claude plugin disable g-delegate-claude@skills-dir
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

> For every user turn in the main chat, apply `$g-delegate-astra`. Delegate suitable
> work according to the skill; keep simple work in the main chat when delegation
> adds no value. This default does not apply inside delegated subagents.

Start a new session if a skill does not appear. The save helpers need only Python 3.

## License

[MIT](LICENSE)
