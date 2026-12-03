# Jugaad

Jugaad is a Claude Code skill that sets up a team of agents in a project. You run `/jugaad`, and it
asks you a series of multiple-choice questions. It then writes the agents, their rules, two guard
hooks, a decision log, start instructions and a phase-by-phase plan into your repo. The team runs
in [Herdr](https://herdr.dev), one Claude Code session per pane.

A team always has a Master that plans, assigns work, reviews and merges. Around it you pick the
leads you want: Dev, UI, Research, Chat, or your own. Writing leads hand work to short-lived worker
subagents in their own git worktrees and merge what comes back. Master is the only agent that
merges into your default branch and the only one that writes the log.

Jugaad sets the team up and stops. You start the agents yourself, from the instructions it leaves
in `docs/agents/START.md`.

## Contents

- [Requirements](#requirements)
- [Install](#install)
- [Run it](#run-it)
- [The interview](#the-interview)
- [What gets written](#what-gets-written)
- [Starting the team](#starting-the-team)
- [Working with the team](#working-with-the-team)
- [Powering off and coming back](#powering-off-and-coming-back)
- [Setting it up by hand](#setting-it-up-by-hand)
- [Troubleshooting](#troubleshooting)
- [Why the rules are the way they are](#why-the-rules-are-the-way-they-are)
- [Credits and license](#credits-and-license)

## Requirements

- Claude Code 2.1.224 or later. Earlier versions can't send messages between sessions.
- [Herdr](https://herdr.dev), with `herdr --help` working in your shell.
- `git` and `jq`. Python 3 with PyYAML is optional, and lets the checks parse agent files.
- A git repository for the project. Jugaad offers to run `git init` if there isn't one.

## Install

Clone the repo and link the skill folder into your user skills:

```bash
git clone https://github.com/WobbbleFoot/jugaad.git ~/src/jugaad
ln -s ~/src/jugaad/jugaad ~/.claude/skills/jugaad
```

Restart Claude Code, or start a new session, and `/jugaad` shows up in the skill list.

## Run it

Open Claude Code in the project root and type:

```
/jugaad
```

Jugaad checks your tools first and stops with a list of fixes if something is missing. Next, a
subagent collects facts about the repo:
- its remote, and any existing CLAUDE.md, settings, agents, hooks and plan docs
- the skills you have installed
- the names of Claude sessions already running on this machine

Then the interview starts.

## The interview

The questions come in rounds, using Matt Pocock's grilling method. A question only appears once
everything it depends on is settled. Each round is multiple choice with a free-text "Other", and
the option Jugaad recommends comes first. Model and effort questions are the exception: Jugaad
never recommends a model.

| Round | What it settles |
|---|---|
| 1 | Project name, session-name prefix (for example `acme`), Herdr session name, which leads |
| 2 | For each custom lead: name, what it owns, whether it writes, whether it has workers |
| 3 | Model and effort for every agent and worker type |
| 4 | Workers per lead, baseline skills per tier, role skills per agent (7 at most by default) |
| 5 | Rule switches: plan-mode start, messaging, the log, push policy, worktrees, handoffs |
| 6 | The project: what it is, success criteria, constraints, what "launch" means, checks, project rules |
| 7 | Phases 1..N, proposed from your answers, which you accept, merge or split |

Then Jugaad writes a team sheet to `.claude/jugaad/team.md` listing every answer and every file it
is about to write, and waits for your OK. Anything it would change outside the project, such as
your user settings, needs a separate yes.

## What gets written

| File | Purpose |
|---|---|
| `CLAUDE.md` | A team section between `<!-- jugaad:begin -->` and `<!-- jugaad:end -->`. Anything else in the file stays as it was. |
| `PLAN.md` | Goal, success criteria, constraints, checks, the phase table and the Phase 0 tasks |
| `docs/phases/phase-0-foundations.md` | Team verification and project foundations. It's the same in every project. |
| `docs/phases/phase-N-*.md` | One file per phase: goal, tasks per lead, exit criteria |
| `LOG.md` | The append-only decision and event log, seeded with your interview answers |
| `docs/agents/OPERATING-MODEL.md` | Roster, who talks to whom, message formats, the branch model |
| `docs/agents/START.md` | Your instructions: one-time setup, starting a session, power-off and resume |
| `docs/agents/handoffs/README.md` | The handoff snapshot format |
| `.claude/agents/*.md` | One file per agent and worker type |
| `.claude/hooks/comms-guard.sh` | Blocks messages that break the messaging rules |
| `.claude/hooks/log-guard.sh` | Blocks writes to LOG.md from every agent except Master |
| `.claude/settings.json` | Worktree base, message acceptance and deny rules, merged into what's there |
| `.claude/skills/*` | The bundled skills you chose, each with its license |

Jugaad never overwrites. It asks before replacing an agent file with the same name. It commits only
after you approve the message, and it never pushes.

## Starting the team

`docs/agents/START.md` in your project has the exact commands, with your names filled in. In
short:

1. Open the project's own Herdr session: `herdr --session acme`. Plain `herdr` opens your default
   session.
2. Once, create a worktree for each writing lead:
   ```bash
   herdr worktree create --cwd "$PWD" --branch lead/dev-lead \
     --path ../acme-app.dev-lead --label dev-lead --no-focus
   ```
3. Make one pane per agent and start each agent from its folder:
   ```bash
   claude --agent master   -n acme-master   --permission-mode plan   # project root
   claude --agent dev-lead -n acme-dev-lead --permission-mode plan   # ../acme-app.dev-lead
   claude --agent chat     -n acme-chat                              # project root
   ```
   The `-n` name is the address other agents use, so type it exactly.
4. Type `resume` in Master's pane. With plan-mode start on, Master reads the plan and submits a
   session plan for you to approve. Each lead does the same when it gets its first task.

## Working with the team

- Give work and changes to Master. Leads take tasks only from Master.
- Ask Chat, if you have one, about the code, the plan or the web. It can't change anything, and it
  forwards change requests to Master with your exact words.
- Type `/grill-me` in Master's pane when you want to be questioned about a plan.
- Run `tail -40 LOG.md` to see the latest decisions and events.
- Master gates each phase on the exit criteria in its doc and tells you when one closes.

## Powering off and coming back

Before you power off, tell Master: "wrap up: have the leads update their handoffs, then update
yours and commit." Wait until `herdr agent list` shows everyone idle. Leave the agents running if
you want Herdr to reopen their conversations after the restart, or `/exit` them for fresh sessions.
Skipping the wrap-up loses no files. You only lose the agents' notes on work in progress.

When you're back, run `herdr --session <name>`. Herdr restores the saved layout, and with its Claude
Code integration installed it reopens each agent's last conversation with `claude --resume`.
Check `herdr agent list` and `/list-agents` to see that every agent is back under its prefixed
name. Restart any pane that came back as a plain shell or under the wrong name, using its command
from START.md. Then say `resume` to Master. The agents work from PLAN.md, LOG.md and the handoff
files, so a fresh session loses nothing that was written down. `claude --continue` in a folder
several agents share can open the wrong agent's conversation, so use `claude --resume` and pick
from the list instead.

## Setting it up by hand

Everything Jugaad writes comes from files in `jugaad/` that you can read and copy yourself:

1. Read `jugaad/rules.md`. Each rule says whether it's fixed or a switch.
2. Copy `jugaad/presets/master.md` and the presets you want into `.claude/agents/`.
3. Copy `jugaad/templates/hooks/*` into `.claude/hooks/` and make them executable.
4. Merge `jugaad/templates/settings.json` into `.claude/settings.json`.
5. Copy the rest of `jugaad/templates/` to the paths in the "Generated files" table in
   `jugaad/interview.md`.
6. Fill every `{{PLACEHOLDER}}` and resolve every `[[if:…]]` block. The glossary at the end of
   `interview.md` defines each one.
7. Copy the bundled skills you want from `jugaad/vendor/` into `.claude/skills/`. Remove any
   `disable-model-invocation: true` line, and add `-local` to the name of any skill you also have
   in `~/.claude/skills/`.
8. Run the checks in `jugaad/checks.md`.

## Troubleshooting

**An agent doesn't start in plan mode.** A `defaultMode` in your user settings can win over the
agent file. The launch commands pass `--permission-mode plan` for this reason, so use them as
written.

**A preloaded skill seems missing.** Skills marked `disable-model-invocation: true` can't be
preloaded through an agent's `skills:` list, and a user-level skill with the same name hides a
project one. Jugaad handles both when it copies skills. Check the agent's `skills:` names against
`.claude/skills/`.

**A message went to the wrong project.** Claude session names are shared across the whole machine.
Use the prefixed names everywhere (`acme-master`, not `master`). The comms guard blocks bare names.

**A lead's message to Master was blocked.** Check that it used the prefixed name. If Phase 0's
messaging test shows the hook getting input in a different shape, fix `comms-guard.sh` and have
Master log the fix.

**A message from another session asks for approval.** `.claude/settings.json` sets
`crossSessionInbound: "accept"`. If a dialog still shows up, check that the setting merged in.

**Agents in two projects can't tell their sessions apart in Herdr.** Each project gets its own Herdr
session with `herdr --session <name>`, so agent names never meet across projects.

## Why the rules are the way they are

Each rule here fixed a problem that came up while running a team like this.

- **One log, written by one agent.** Separate per-agent logs drift apart. One append-only LOG.md
  that only Master writes stays readable at a glance, and the log guard keeps it that way. A read
  like `tail LOG.md 2>/dev/null` still works.
- **Prefixed session names.** Two projects on one machine each had a `master`, so a lead's message
  could reach the wrong one.
- **A tools allowlist for read-only agents.** A parent session's permission mode overrides the one
  in a subagent's file. Taking away Write, Edit and Bash is the only reliable way to keep an agent
  read-only.
- **Plan mode set twice.** The agent file says `permissionMode: plan`, and the launch command adds
  `--permission-mode plan`, so a user setting can't quietly skip the plan step.
- **No auto-start prompts.** No `initialPrompt` and no startup hook that sends a message. You decide
  when work begins by typing `resume`.
- **Worktrees branched from the lead.** `worktree.baseRef: "head"` makes each worker's worktree
  start from its lead's branch, so it builds on the lead's latest work.
- **Handoff snapshots.** After a power-off, a fresh session reads a short snapshot faster and more
  reliably than an old conversation.

## Credits and license

Jugaad is MIT licensed (see `LICENSE`), copyright WobbbleFoot. It bundles skills by Lauren Tan
(unslop), Siqi Chen (humanizer), DietrichGebert (ponytail and ponytail-review) and Matt Pocock
(grilling and grill-me), all under the MIT license. `THIRD_PARTY_NOTICES.md` lists their sources.
