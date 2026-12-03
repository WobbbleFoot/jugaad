<!-- jugaad:begin -->
## Agent team (set up by Jugaad, {{DATE}})

{{PROJECT}} is built by a team of Claude Code agents, each running as its own session in the Herdr
session `{{HERDR_SESSION}}`. Master orchestrates. The leads ({{LEADS}}) report to Master. Rules for
each role live in `.claude/agents/<agent>.md`. Who talks to whom and who writes where is in
`docs/agents/OPERATING-MODEL.md`.

### Read order
1. `PLAN.md`: goals, phases, the task table. It decides what happens next.
2. `docs/phases/phase-N-*.md` for the phase in progress.
[[if:LOG]]
3. `LOG.md`: every decision and big event so far. A logged decision stands until Master appends an
   `AMEND` row. Raise disagreements with Master; don't relitigate them.
[[end:LOG]]
4. `docs/agents/OPERATING-MODEL.md`.

### Project rules
{{PROJECT_RULES}}

[[if:LOG]]
### LOG.md
`LOG.md` is the single append-only record of decisions and big events. Only Master writes it, and
for every other agent it's read-only, enforced by `.claude/hooks/log-guard.sh`. Anything that
belongs in the log goes in your REPORT to Master under `Log:`. Run `tail -40 LOG.md` at the start
of each task.

[[end:LOG]]
### Git
- `{{DEFAULT_BRANCH}}` belongs to Master.[[if:WORKTREES]] Each writing lead works in its own
  worktree on `lead/<lead>`, and its workers work on `<area>/<task>` branches in their own worktrees.[[end:WORKTREES]]
- Agents commit locally on their own branches without extra approval. Never force-push
  `{{DEFAULT_BRANCH}}` and never rewrite shared history.
[[if:PUSH_GATED_AFTER_LAUNCH]]
- Master pushes `{{DEFAULT_BRANCH}}` freely before launch ({{LAUNCH_POINT}}), and needs the owner's go for
  every push after it.
[[end:PUSH_GATED_AFTER_LAUNCH]]
[[if:PUSH_ALWAYS_ASK]]
- Every push to `{{DEFAULT_BRANCH}}` needs the owner's go.
[[end:PUSH_ALWAYS_ASK]]
[[if:PUSH_FREE]]
- Master pushes `{{DEFAULT_BRANCH}}` once all checks pass.
[[end:PUSH_FREE]]
- Use conventional commit messages, e.g. `feat(api): …`, `fix(ui): …`, `docs(plan): …`.

### Messaging
Every session name has the `{{PREFIX}}-` prefix. Always use it: a bare name like `master` can reach
another project's agent on this machine.[[if:HUB]] Leads and read-only agents message only
`{{MASTER_SESSION}}` and their own subagents.[[end:HUB]]
<!-- jugaad:end -->
