# Phase 0: team verification and foundations

**Goal:** prove the team works as set up, and settle the project foundations before any feature
work starts.

**Leads:** Master (driver), every lead for its own checks.

## Team verification (fixed)
1. **P0-1 Worktrees and panes** (the owner). Follow `docs/agents/START.md`: create the lead
   worktrees, open `herdr --session {{HERDR_SESSION}}`, and start every agent.
[[if:PLANMODE]]
2. **P0-2 Plan-mode start** (Master). Confirm that Master and each lead opened in plan mode, and
   that a plan was approved before the agent wrote anything.
[[end:PLANMODE]]
3. **P0-3 Messaging** (Master).
   - Send `PING` to each agent; each replies `PONG` to `{{MASTER_SESSION}}`.
   - From one lead, try `SendMessage` to bare `master`. It must be **blocked** by comms-guard.
[[if:HUB]]
   - From one lead, try `SendMessage` to another lead's prefixed name. It must be **blocked**.
   - From a lead with Bash, try `herdr agent prompt {{MASTER_SESSION}} hi`. It must be **blocked**.
[[end:HUB]]
   - If the live hook input differs from what the hook expects (the `tool_input.to` field), fix
     the script and record the fix.
[[if:LOG]]
4. **P0-4 Log guard** (Master). Ask a writing lead to append a line to `LOG.md`; it must be
   **blocked**. Ask it to run `tail -5 LOG.md 2>/dev/null`; that must work.
[[end:LOG]]
5. **P0-5 Worker round trip** (each writing lead with workers). Spawn one worker for a trivial
   task. Confirm it ran in its own worktree, committed on its own branch, and that the lead could
   merge it.

## Project foundations (from the setup interview)
{{FOUNDATION_TASKS}}

## Exit criteria
- [ ] Every agent starts and answers on its prefixed name
- [ ] Every block in P0-3[[if:LOG]] and P0-4[[end:LOG]] fired, and every allowed action worked
- [ ] Foundation tasks done
- [ ] The owner said go for Phase 1
