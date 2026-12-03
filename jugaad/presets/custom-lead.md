# Custom lead: what to ask

Ask these in one round for each custom lead, multiple choice with "Other". Then build the agent
file from the closest preset: `dev-lead.md` for a lead that writes, `research-lead.md` for a
read-only lead. Change the name, the description, the role brief and the suggested skills to fit.

| # | Question | Options |
|---|---|---|
| C.1 | Agent name (lowercase, `[a-z][a-z0-9-]*`, no prefix) | a name drafted from the owner's description (Recommended) / Other |
| C.2 | What does it own? | a 3 to 5 line role brief you draft (Recommended) / Other |
| C.3 | Can it write to the repo? | Yes: its own worktree and branch `lead/<name>` / No: read-only, no Write, Edit or Bash |
| C.4 | Does it get workers? | Yes, a `<name>-worker` type built from `dev-worker.md` (writes) or `research-worker.md` (read-only) / No |

Model and effort for the lead and its workers are asked in round 3, with no recommendation. Role
skills are asked in round 4.

A custom lead follows every rule in `rules.md`:
- prefixed session name
- comms-guard hook
- log-guard if it writes
- plan-mode start if that switch is on
- REPORT format and handoff file
