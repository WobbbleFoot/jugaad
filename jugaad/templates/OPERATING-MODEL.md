# Operating model: {{PROJECT}}

Each long-running agent is its own Claude Code session in a pane of the Herdr session
`{{HERDR_SESSION}}`. Leads may spawn short-lived worker subagents.

## Roster

| Agent | File | Model / effort | Writes? | Runs in | Session name |
|---|---|---|---|---|---|
[[each:AGENT]]
| {{AGENT_TITLE}} | `.claude/agents/{{AGENT}}.md` | {{MODEL}} / {{EFFORT}} | {{WRITES}} | {{RUNS_IN}} | `{{SESSION}}` |
[[end:AGENT]]

[[if:PLANMODE]]
Master and every lead start each session in **plan mode**. Each reads the context and submits a
session plan.[[if:!MASTER_APPROVES]] The owner approves each plan in that agent's pane and picks
auto mode.[[end:!MASTER_APPROVES]][[if:MASTER_APPROVES]] The owner approves Master's plan. Master
approves each lead's plan through Herdr after reading it.[[end:MASTER_APPROVES]] After approval
the agent runs in auto mode for the rest of the session.
[[end:PLANMODE]]
Read-only agents and workers run in auto mode from the start.

## Communication

[[if:HUB]]
```
owner ── Master ──┬── each lead ── its workers
                  └── read-only agents ── their workers
```
- Master can message anyone. Leads and read-only agents message **only Master** and their own
  workers.
[[end:HUB]]
[[if:!HUB]]
- Any agent may message any other agent.
[[end:!HUB]]
- Transport is Claude Code cross-session `SendMessage`. The address is the session name. Always use
  the `{{PREFIX}}-` name, because Claude session names are shared across the whole machine.
- `.claude/hooks/comms-guard.sh` runs before SendMessage in every agent except Master. It blocks
  bare role names.[[if:HUB]] It also blocks messages to peers, and Herdr commands that drive other
  panes (in agents that have Bash).[[end:HUB]]
- Master checks lead state with `herdr agent list|get|read|wait` before messaging.

### Message formats
Master → lead:
```
TASK <id> · phase <N> · <title>
Goal: …
Done when: … (testable)
Constraints / files: …
Report by: SendMessage to {{MASTER_SESSION}}
```
Lead → Master:
```
REPORT <id> · done | blocked | partial
Branch: lead/<lead> @ <sha>   (writers only)
What changed: …
Verified: <commands run and their results>
Open issues / asks: …
Log: <decisions or events Master should record, one per line>
```
Workers return a `BRANCH / DONE / CHANGED / VERIFIED / NOTES` block as their final message.

## Write model
[[if:WORKTREES]]
```
{{DEFAULT_BRANCH}} ← (Master merges) ← lead/<lead> ← (lead merges) ← <area>/<task>  (worker worktrees)
```
1. Each writing lead works in `../{{ROOT_NAME}}.<lead>` on branch `lead/<lead>`.
2. Workers run with `isolation: worktree`. `worktree.baseRef: "head"` branches them from their
   lead's HEAD. They commit on their own branch and return its name.
3. A lead rebases on `{{DEFAULT_BRANCH}}` before reporting. Master reviews, runs the checks, and
   merges with `--no-ff`.
[[end:WORKTREES]]
[[if:!WORKTREES]]
Writing leads work on `lead/<lead>` branches in the main checkout, one at a time, and commit before
handing over. Master merges into `{{DEFAULT_BRANCH}}`.
[[end:!WORKTREES]]
4. Read-only agents have no Write, Edit or Bash tools. What they produce reaches Master as text.

[[if:LOG]]
## The log
`LOG.md` is the append-only record of every decision and big event, one row per entry. The format
and legend are at the top of the file. Master writes it. `log-guard.sh` blocks writes from every
other agent with write tools, and read-only agents can't write at all.

[[end:LOG]]
[[if:HANDOFFS]]
## Handoffs
Writing agents keep `docs/agents/handoffs/<agent>.md`. Master keeps the handoffs for read-only
agents. Each agent updates its handoff before ending a session and whenever a task changes state.

[[end:HANDOFFS]]
## Starting, stopping, resuming
See `docs/agents/START.md`.
