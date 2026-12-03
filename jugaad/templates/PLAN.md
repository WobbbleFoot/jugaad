# PLAN: {{PROJECT}}

Orchestrator: Master ({{MASTER_SESSION}}) · Last updated: {{DATE}}

## Goal
{{GOAL}}

## Success criteria
{{SUCCESS_CRITERIA}}

## Constraints
{{CONSTRAINTS}}

## Checks
The commands every lead runs before reporting and Master runs before merging:
{{CHECK_COMMANDS}}

## Phases
| # | Phase | Leads | Exit gate |
|---|---|---|---|
| 0 | Team verification and foundations | Master, all leads | see `docs/phases/phase-0-foundations.md` |
[[each:PHASE]]
| {{N}} | {{PHASE_NAME}} | {{PHASE_LEADS}} | {{PHASE_GATE}} |
[[end:PHASE]]

Details: `docs/phases/phase-N-*.md`.

## Task list
Status: `todo` · `doing` · `review` · `done` · `blocked`

| ID | Task | Owner | Status | Branch |
|---|---|---|---|---|
{{PHASE0_TASK_ROWS}}

Master adds rows for later phases when it opens each one.

## Backlog
{{BACKLOG}}
