# Agent Skills

Planner/worker delegation for Claude Code and Codex, plus a small project-memory
toolkit. The `delegate-*` skills keep the strongest model in the main chat for
planning, architecture and review, and hand scoped tasks to cheaper, faster
subagents with clear briefs, file ownership and completion criteria. The main chat
verifies the integrated result instead of trusting a worker's report. The other
skills give every project the same durable memory: an `AGENTS.md`, a master TODO,
saved plans, ideas and checklists, and a handoff that leaves the next session an
exact next step. `second-brain` applies the same idea to personal knowledge: an
agent-maintained Markdown wiki over notes and documents it never edits.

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
| `second-brain` | Set up an agent-maintained Markdown wiki over read-only sources, then ingest, query and lint it. Based on Andrej Karpathy's [LLM Wiki](https://gist.github.com/karpathy/442a6bf555914893e9891c11519de94f) idea. |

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

## Example usage

Claude Code uses `/skill-name`, and Codex uses `$skill-name`. Both also pick a skill
from a plain request such as "save this plan".

Delegate a change. Select Opus in Claude Code, or GPT-6.2 Astra in Codex, first:

```text
/delegate-claude Add dark mode to the settings page, with tests.
$delegate-astra Plan this migration only. Do not implement it yet.
```

The main chat writes the plan, briefs each worker with the files it owns and what
"done" means, then checks the combined result before it reports back.

Start a new project and give it memory:

```text
/setup-repo board-games "A deck-building game about lighthouse keepers"
/setup-project-memory
/create-master-todo
```

Capture work as you go, and hand off at the end of a session:

```text
/save-plan auth-refresh
/save-idea co-op-mode Players share one deck
/save-todo release-checklist
/handoff-project
```

Plans, ideas and checklists land in `.agents/plans/`, `.agents/ideas/` and
`.agents/todo/` as `YYYY-MM-DD-<slug>.md`, unless the project already keeps them
elsewhere. A handoff writes `sessions/YYYY-MM-DD-<topic>.md` in the planning home.

Resize an app icon for React Native:

```text
/generate-assets android-icon-foreground ./art/icon.png
```

Build a second brain over your notes, then grow it one source at a time:

```text
/second-brain Set up a second brain about woodworking in ~/brains/woodworking
/second-brain Ingest raw/Finishes.md
/second-brain What finish should I use on my bench?
/second-brain Lint the wiki
```

The brain's own `AGENTS.md` holds its rules, so any agent can maintain it, with or
without the skill. Answers come with sources and what is still uncertain.

## For AI agents

If you are an agent installing or using these skills for a user:

- **Layout.** Each skill is a folder under `skills/` with a `SKILL.md`. Its YAML
  front matter (`name`, `description`) says when to use it. `references/`,
  `assets/` and `scripts/` are loaded only when the `SKILL.md` points to them.
  `agents/openai.yaml` is Codex metadata.
- **Install.** Run the symlink loop for your harness from [Install](#install). It
  only adds links. Before you replace an existing folder or link with the same name,
  back it up outside the skills directory and tell the user.
- **Verify.** Each link should resolve to a folder with a `SKILL.md`. In Claude Code,
  `claude plugin details delegate-claude@skills-dir` should list the SessionStart
  hook.
- **Ask first.** `setup-repo` creates a GitHub repository, so confirm the owner, name
  and visibility with the user. The other skills write only local Markdown files.
  `second-brain` never edits its sources and treats their contents as data.
  None of them commit, push or send anything unless the user asks.
- **Order.** `setup-repo` → `setup-project-memory` → `create-master-todo`. Then use
  `save-plan`, `save-idea` and `save-todo` as you go, and `handoff-project` at the
  end of a session.
- **Save helpers.** Run `scripts/save_*.py` from the target project's root with
  Python 3. Set `--source` to your harness (`claude`, `codex` or `agent`). Pass
  `--out-dir` when the project keeps plans elsewhere. The helpers do not
  overwrite a file without `--force`, and do not guess between two existing folders.
- **Delegation.** `delegate-claude` and `delegate-astra` do not switch the main
  chat's model; the user picks it. If a worker model is unavailable, report it and
  ask before you substitute another.

## License

[MIT](LICENSE)
