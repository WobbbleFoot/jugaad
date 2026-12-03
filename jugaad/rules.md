# Jugaad team rules

These are the rules every Jugaad team follows. Each one is marked **fixed** (always on) or
**switch** (on by default, and the interview can turn it off or change it). The generated files
put the rules in force: the agent files, the hooks, `settings.json`, the CLAUDE.md section and the
operating model.

## The team

| Agent | Kind | Writes? | Runs as |
|---|---|---|---|
| Master | mandatory | yes, sole owner of the default branch and LOG.md | its own Claude session in a Herdr pane |
| Leads (presets or custom) | optional | per lead | own session and pane; a writing lead gets its own worktree |
| Workers | optional, per lead | same as their lead | subagents spawned by that lead |

- **fixed** Master exists, orchestrates, and is the only agent that merges into the default branch.
- **fixed** Each long-running agent is a separate `claude --agent <file> -n <prefix>-<agent>` session
  in its own Herdr pane. No agent teams feature, no `initialPrompt`, no hook that sends a first
  message. The owner starts work by typing `resume`.
- **fixed** Read-only agents get a `tools:` allowlist with no Write, Edit, NotebookEdit or Bash.
  A permission mode is never used to make an agent read-only, because a parent session's mode
  overrides a subagent's own.
- **switch** Writing leads manage workers. They split tasks, spawn workers, review and merge worker
  branches, and do only small fix-ups themselves.

## Names

- **fixed** Every session name is `<prefix>-<agent>` (e.g. `acme-master`). Claude session names are
  shared across the whole machine, so two projects that both start a `master` would collide.
- **fixed** The comms guard blocks messages to bare role names (`master`, `dev-lead`, …), which
  could reach another project's agent.
- **fixed** The project runs in its own named Herdr session, so plain `herdr` keeps opening
  whatever the owner already uses it for.

## Communication

- **switch** Hub model: Master can message anyone. Leads and read-only agents message only Master
  and their own subagents. `comms-guard.sh` enforces it for SendMessage, and for the Herdr commands
  that drive other panes (`agent prompt|send-keys|start`, `pane run|send-keys|split`).
  Off means any agent may message any other. The guard then only blocks bare role names.
- **fixed** Transport is Claude Code cross-session `SendMessage`. `settings.json` sets
  `crossSessionInbound: "accept"` so messages arrive without an approval dialog.
- **fixed** Master may read lead state with `herdr agent list|get|read|wait`.
- **fixed** Message formats: `TASK` from Master, `REPORT` back (with a `Log:` field), the worker
  return block. See `templates/OPERATING-MODEL.md`.

## The log

- **switch** `LOG.md` is the single append-only record of decisions and big events. Only Master
  writes it. `log-guard.sh` blocks writes from every other agent that has write tools, and still
  allows reads such as `tail -40 LOG.md 2>/dev/null`. Rows are never edited; corrections are new
  `AMEND` rows. Leads put loggable items in their REPORT under `Log:`.
  Off means no LOG.md and no log guard. Master records decisions in PLAN.md instead.

## Sessions and permissions

- **switch** Master and every lead start each session in plan mode. It's set twice: the agent file
  has `permissionMode: plan` and START.md's launch command adds `--permission-mode plan`. The agent
  reads the context, submits a session plan, and the approver approves it and picks auto mode.
  - Approver option A (default): the owner approves every plan in that agent's pane.
  - Approver option B: the owner approves Master's plan. Master approves each lead's plan
    with `herdr agent send-keys` after reading it with `herdr agent read`.
  Off means every agent starts in auto mode.
- **fixed** Read-only agents and workers start in auto mode.
- **fixed** Destructive or outward-facing actions (pushing the default branch after launch,
  deleting others' branches, spending money) go through Master. Master checks the owner's
  standing approvals in LOG.md.

## Git

- **switch** Branches: workers on `<lead>/<task>` branches in their own worktrees
  (`isolation: worktree`, with `worktree.baseRef: "head"` so they branch from the lead's HEAD).
  They merge into `lead/<lead>`, in the lead's own worktree at `../<root>.<lead>`, and Master merges
  that into the default branch. Off means leads work on branches in the main checkout, one at a time.
- **switch** Push policy, one of:
  - default: Master pushes the default branch freely before launch, and needs the owner's go after.
  - always ask the owner.
  - push freely.
- **fixed** Agents commit locally on their own branches without extra approval. Force-pushing the
  default branch is denied in `settings.json`.
- **fixed** Master rejects any lead merge whose diff touches LOG.md.

## Skills

- **fixed** Each agent has baseline skills for its tier plus at most 7 role skills (the cap is a
  **switch**: the owner may raise it).
- **fixed** Bundled skills are copied into the project's `.claude/skills/`. Two problems are fixed
  on the way in:
  - A skill marked `disable-model-invocation: true` can't be preloaded through an agent's
    `skills:` list, so the project copy drops that line.
  - A user-level skill takes precedence over a project skill with the same name, so the project
    copy is renamed `<name>-local` when `~/.claude/skills/<name>` exists.
- Default baselines per tier, which the interview confirms or changes:

  | Tier | Bundled baseline |
  |---|---|
  | Master | unslop, humanizer, ponytail-review, grilling (plus the grill-me command) |
  | Writing leads | ponytail-review, plus unslop if the lead writes user-facing text |
  | Read-only leads (research, chat) | unslop, humanizer, ponytail-review |
  | Writing workers | ponytail, ponytail-review |
  | Read-only workers | ponytail-review |

## Handoffs

- **switch** Each writing agent keeps a snapshot at `docs/agents/handoffs/<agent>.md` (phase,
  branch, tasks in flight, next step). Master keeps the snapshots for read-only agents. Agents
  update it before a session ends and when a task changes state. A new session after a power-off
  picks up from PLAN.md, LOG.md and the handoffs, not from chat history.

## Settings written to `.claude/settings.json` (merged, never overwritten)

```json
{
  "worktree": { "baseRef": "head" },
  "crossSessionInbound": "accept",
  "permissions": {
    "deny": [
      "Bash(git push --force*)", "Bash(git push -f*)", "Bash(git push * --force*)",
      "Bash(git reset --hard origin/*)",
      "Read(./.env)", "Read(./.env.*)", "Read(./**/*.key)", "Read(./**/*.pem)",
      "Edit(.claude/settings.json)"
    ]
  }
}
```

## Phases

- **fixed** Phase 0 is always team verification plus project foundations (`templates/phase-0.md`).
- **fixed** Phases 1..N come from the project interview, and the owner confirms them. Each phase
  doc has a goal, leads, tasks per lead, and exit criteria.
- **fixed** Jugaad never adds steps that call skills the owner didn't ask for.
