# Starting the {{PROJECT}} team

Run every command from a pane inside the Herdr session `{{HERDR_SESSION}}`. Plain `herdr` opens your
default session, not this one.

## One-time setup

1. Open the project's Herdr session:
   ```bash
   herdr --session {{HERDR_SESSION}}
   ```
[[if:WORKTREES]]
2. Create a worktree for each writing lead, from the project root:
   ```bash
   cd {{ROOT}}
[[each:WRITING_LEAD]]
   herdr worktree create --cwd "$PWD" --branch lead/{{AGENT}} \
     --path ../{{ROOT_NAME}}.{{AGENT}} --label {{AGENT}} --no-focus
[[end:WRITING_LEAD]]
   ```
   If Herdr refuses, use plain git for each lead instead:
   `git worktree add ../{{ROOT_NAME}}.<lead> lead/<lead>`.
[[end:WORKTREES]]

## Starting a work session

Do this the first time. After a power-off, Herdr usually restores the panes for you (see below).

1. Run `herdr --session {{HERDR_SESSION}}`.
2. Make one pane per agent and start each agent from its folder:

   | Pane folder | Command |
   |---|---|
[[each:AGENT_SESSION]]
   | `{{RUNS_IN}}` | `{{LAUNCH}}` |
[[end:AGENT_SESSION]]

   Type each `-n` name exactly. It's the address the agents use to message each other.
   `herdr agent list` shows who's running.
3. Type `resume` in the `{{MASTER_SESSION}}` pane.[[if:PLANMODE]] Master reads the plan, tells you where
   things stand, and submits its session plan.
4. [[if:!MASTER_APPROVES]]Approve each plan in its agent's pane and choose auto mode: Master's first, then each
   lead's when Master sends it a task. While an agent waits for approval, Herdr shows its pane as
   `blocked`.[[end:!MASTER_APPROVES]][[if:MASTER_APPROVES]]Approve Master's plan and choose auto mode. Master approves the leads' plans.[[end:MASTER_APPROVES]][[end:PLANMODE]]

## Before you power off

1. Tell `{{MASTER_SESSION}}`: "wrap up: have the leads update their handoffs, then update yours and
   commit."
2. Wait until `herdr agent list` shows every agent idle or done.
3. Choose how you want to come back. Leave the agents running and Herdr reopens their conversations
   after the restart. Run `/exit` in each one and they come back as plain shells, ready for fresh
   sessions.

Skipping these steps doesn't lose files. Worktrees, branches and commits stay on disk. You only
lose the agents' notes on what they were in the middle of. Herdr saves its layout when the system
shuts down normally, but a power cut can lose its last few minutes of layout changes.

## After you power back on

Run `herdr --session {{HERDR_SESSION}}`. Herdr restores the saved layout: the same panes in the same
folders. With Herdr's Claude Code integration installed (`herdr integration status` shows
`claude: current`), it also reopens each pane's last conversation with `claude --resume <id>`.

1. Run `herdr agent list`, and in any pane run `/list-agents`. Check that every agent is back under
   its prefixed name.
2. A pane that came back as a plain shell, or under the wrong name, needs a fresh start: run
   `/exit` if anything is running there, then its command from the table above.
3. Type `resume` in the `{{MASTER_SESSION}}` pane. The agents pick up from `PLAN.md`[[if:LOG]],
   `LOG.md`[[end:LOG]] and `docs/agents/handoffs/`, so a fresh session loses nothing that was
   written down.

If you prefer clean sessions over reopened ones, `/exit` every agent and start them all from the
table. To reopen an old conversation by hand, run `claude --resume` in that agent's folder and pick
it from the list. Don't use `claude --continue` in a folder that several agents share, because it
can open the wrong agent's conversation.

## Day to day

| You want to | Do this |
|---|---|
| Change plans or start work | Tell `{{MASTER_SESSION}}` |
| Be questioned about a plan | Type `/grill-me` in Master's pane, or say "grill me" |
[[if:LOG]]
| See recent decisions | `tail -40 LOG.md` |
[[end:LOG]]
[[if:CHAT]]
| Ask about the code or the web | Ask `{{PREFIX}}-chat`, which can't change anything |
[[end:CHAT]]
