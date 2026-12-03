# Interview

Work this tree in rounds, following `vendor/grilling/SKILL.md`. A question joins a round only when
everything it depends on is settled. Ask the whole frontier at once, at most 4 questions per
AskUserQuestion call (use several calls in a row if the frontier is bigger). Put the recommended
option first with "(Recommended)", except for model and effort questions, which have no
recommendation. The owner can always answer "Other" in free text.

Facts come from the step 3 subagent and are never asked. When a fact changes a question (an
existing CLAUDE.md, a colliding skill name, a public remote), say so in the question.

## Round 1: project and team shape

| # | Question | Options | Depends on |
|---|---|---|---|
| 1.1 | Project name used in docs | the folder name (Recommended) / Other | - |
| 1.2 | Session-name prefix | short form of the folder name, e.g. `acme` (Recommended) / Other. Must not match a live session prefix. | - |
| 1.3 | Herdr session name | same as the prefix (Recommended) / Other | - |
| 1.4 | Which leads? (multi-select) | Dev Lead, UI Lead, Research Lead, Chat. No option is preselected or recommended. Custom leads come next. | - |
| 1.5 | Custom leads? | None (Recommended) / one or more, named in "Other" | - |

## Round 2: each custom lead
For each custom lead, ask the questions in `presets/custom-lead.md`.

## Round 3: models and effort (no recommendations)

| # | Question | Options |
|---|---|---|
| 3.x | Model for `<agent>` | Opus, Sonnet, Fable, Haiku (current versions), or Other |
| 3.y | Effort for `<agent>` | low, medium, high, max, or Other |

Ask both for Master, each lead, and each worker type in play (dev-worker, ui-worker,
research-worker, custom workers). Group two agents per call so every round has at most 4 questions.

## Round 4: workers and skills

| # | Question | Options |
|---|---|---|
| 4.1 | Does `<writing lead>` get workers? | Yes, workers in their own worktrees (Recommended) / No, the lead does the work |
| 4.2 | Does `<read-only lead>` get read-only research workers? | Yes (Recommended) / No |
| 4.3 | Baseline skills per tier | the defaults table in `rules.md` (Recommended) / change per tier |
| 4.4 | Role skills for `<agent>`, up to the cap | the preset's suggestions that are installed (Recommended) / pick from the installed list / none |
| 4.5 | Role-skill cap | 7 (Recommended) / Other |

Suggest only installed skills, and say which preset suggestions are missing. If an installed
skill is marked `disable-model-invocation`, treat it like the bundled ones: a project copy without
the flag, renamed `-local` if it would be shadowed.

## Round 5: rule switches (see rules.md)

| # | Question | Options |
|---|---|---|
| 5.1 | Plan-mode start for Master and leads | On, the owner approves every plan (Recommended) / On, the owner approves Master and Master approves the leads / Off |
| 5.2 | Communication | Hub: leads talk only to Master (Recommended) / Open: anyone to anyone |
| 5.3 | LOG.md | Master-only append-only log with a guard (Recommended) / No log |
| 5.4 | Push policy for the default branch | Free before launch, the owner's go after (Recommended) / Always ask the owner / Free |
| 5.5 | Worktrees for writing leads | Yes, a worktree per writing lead (Recommended) / No |
| 5.6 | Handoff files | Yes (Recommended) / No |

## Round 6: the project (for PLAN.md and the phase docs)
Read any existing plan or design docs first. Ask only what they don't answer.

| # | Question | Options |
|---|---|---|
| 6.1 | What is the project and who is it for? | your one-line summary from the docs (Recommended) / Other |
| 6.2 | What does "done" look like? | 3 to 5 measurable success criteria you draft (Recommended) / Other |
| 6.3 | Hard constraints (stack, hosting, budget, deadlines, things to avoid) | what the repo and docs imply (Recommended) / Other |
| 6.4 | What counts as "launch" for the push policy? | the end of the last phase (Recommended) / a named phase / Other |
| 6.5 | Checks every lead runs before reporting | the test, lint and build commands found in the repo (Recommended) / Other |
| 6.6 | Project rules every agent must follow | rules drafted from 6.1 to 6.3 and existing docs (Recommended) / Other |
| 6.7 | Backlog items to park for later | none (Recommended) / Other |

## Round 7: phases
Propose phases 1..N from rounds 1 to 6, as one question per phase or one question with the whole
list:
- the phase name
- its goal in one line
- which leads work in it
- 2 to 4 exit criteria

The options are: Accept (Recommended) / Merge with the next phase / Split / Other. Repeat until the
owner accepts the list. Then, for each phase, draft the tasks per lead and confirm them in the same
way. Phase 0 is fixed (`templates/phase-0.md`). Only its "Project foundations" tasks come from this
interview.

## Generated files

| Path | From | Notes |
|---|---|---|
| `CLAUDE.md` | `templates/claude-md-section.md` | merged between `jugaad:begin/end` markers |
| `LOG.md` | `templates/LOG.md` | skip if 5.3 = No log |
| `PLAN.md` | `templates/PLAN.md` | merge with an existing plan: ask first |
| `docs/phases/phase-0-foundations.md` | `templates/phase-0.md` | |
| `docs/phases/phase-<n>-<slug>.md` | `templates/phase-n.md` | one per phase |
| `docs/agents/OPERATING-MODEL.md` | `templates/OPERATING-MODEL.md` | |
| `docs/agents/START.md` | `templates/START.md` | |
| `docs/agents/handoffs/README.md` | `templates/handoffs-README.md` | skip if 5.6 = No |
| `.claude/agents/master.md` | `presets/master.md` | always |
| `.claude/agents/<lead>.md` | `presets/<lead>.md` or `presets/custom-lead.md` | per lead |
| `.claude/agents/<worker>.md` | `presets/<worker>.md` | per worker type in play |
| `.claude/hooks/comms-guard.sh` | `templates/hooks/comms-guard.sh` | |
| `.claude/hooks/log-guard.sh` | `templates/hooks/log-guard.sh` | skip if 5.3 = No log |
| `.claude/settings.json` | keys in `rules.md` | merged |
| `.claude/skills/<skill>[-local]/` | `vendor/<skill>/` | per chosen bundled skill, with LICENSE |
| `.claude/jugaad/team.md` | the team sheet | kept as the record of the setup |

## Placeholder glossary

Values:

| Placeholder | Meaning |
|---|---|
| `{{PROJECT}}` | project name (1.1) |
| `{{PREFIX}}` | session-name prefix without the dash (1.2) |
| `{{HERDR_SESSION}}` | Herdr session name (1.3) |
| `{{ROOT}}` | absolute path of the project root |
| `{{ROOT_NAME}}` | the root folder's name. A lead worktree lives at `../{{ROOT_NAME}}.<lead>` |
| `{{DEFAULT_BRANCH}}` | e.g. `main` |
| `{{DATE}}` | today, YYYY-MM-DD |
| `{{MASTER_SESSION}}` | `{{PREFIX}}-master` |
| `{{LEADS}}` | comma list of lead session names, e.g. `acme-dev-lead, acme-chat` |
| `{{PEER_PATTERN}}` | regex of every prefixed non-Master session: `^{{PREFIX}}-(dev-lead\|chat\|…)$` |
| `{{BARE_PATTERN}}` | regex of every bare agent name: `^(master\|dev-lead\|chat\|…)$` |
| `{{WHO_CODES}}` | LOG who-codes, one per lead, e.g. `` `dev` · `ui` `` |
| `{{LAST_PHASE}}` | number of the last phase |
| `{{LAUNCH_POINT}}` | what counts as launch (6.4) |
| `{{GOAL}}` / `{{SUCCESS_CRITERIA}}` / `{{CONSTRAINTS}}` | 6.1 / 6.2 as a bullet list / 6.3 as a bullet list |
| `{{CHECK_COMMANDS}}` | 6.5 as a fenced bash block |
| `{{PROJECT_RULES}}` | 6.6 as a bullet list |
| `{{BACKLOG}}` | 6.7 as a bullet list, or "None yet." |
| `{{SEED_ROWS}}` | LOG rows: one `OWNER` row per interview decision, one `EVENT` row for the setup |
| `{{PHASE0_TASK_ROWS}}` | task-table rows for Phase 0, IDs `P0-1`… |
| `{{FOUNDATION_TASKS}}` | numbered Phase 0 foundation tasks from round 7, each with an owner |

Per agent (in presets, and inside `[[each:AGENT]]` / `[[each:AGENT_SESSION]]` / `[[each:WRITING_LEAD]]`):

| Placeholder | Meaning |
|---|---|
| `{{AGENT}}` | agent file name without `.md`, e.g. `dev-lead` |
| `{{AGENT_TITLE}}` | display name, e.g. `Dev Lead` |
| `{{SESSION}}` | `{{PREFIX}}-{{AGENT}}`; for workers, `-` (subagents have no session name) |
| `{{MODEL}}` / `{{EFFORT}}` | model id and effort (round 3) |
| `{{BASELINE_SKILLS}}` / `{{ROLE_SKILLS}}` | YAML list items (`  - name`) using final skill names. If both are empty, drop the `skills:` key |
| `{{ROLE_BRIEF}}` | 3 to 6 lines on what this agent owns in this project (rounds 2, 6, 7) |
| `{{WORKER}}` | this lead's worker type, e.g. `dev-worker` |
| `{{READONLY_WORKER}}` | `research-worker` or the custom read-only worker |
| `{{WRITES}}` | `yes` / `no` / `yes, own worktree` |
| `{{RUNS_IN}}` | folder the agent starts from: `{{ROOT_NAME}}` or `{{ROOT_NAME}}.<lead>`; for workers, `spawned by <lead>` |
| `{{LAUNCH}}` | `claude --agent {{AGENT}} -n {{SESSION}}`, plus ` --permission-mode plan` for Master and leads when PLANMODE is on |

Per phase (inside `[[each:PHASE]]`, and in each `phase-n.md` copy, with `[[each:PHASE_LEAD]]` per lead):
`{{N}}`, `{{PHASE_NAME}}`, `{{PHASE_GOAL}}`, `{{PHASE_LEADS}}`, `{{PHASE_GATE}}` (one-line gate),
`{{LEAD_TASKS}}` (numbered tasks), `{{EXIT_CRITERIA}}` (a checkbox list).

Conditions for `[[if:…]]` blocks (`!` negates):

| Condition | True when |
|---|---|
| `PLANMODE` | 5.1 is one of the "On" answers |
| `MASTER_APPROVES` | 5.1 is "Master approves the leads" |
| `HUB` | 5.2 is the hub |
| `LOG` | 5.3 is on |
| `WORKTREES` | 5.5 is on |
| `HANDOFFS` | 5.6 is on |
| `WORKERS` | the agent being filled has workers |
| `CHAT` | Chat is in the team |
| `PUSH_GATED_AFTER_LAUNCH` / `PUSH_ALWAYS_ASK` / `PUSH_FREE` | the 5.4 choice |

Repeat blocks: `AGENT` (every agent, workers included), `AGENT_SESSION` (Master and each lead or
read-only agent that gets a pane), `WRITING_LEAD`, `PHASE`, `PHASE_LEAD`.
