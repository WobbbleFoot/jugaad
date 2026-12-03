# LOG: decisions and events

**Append-only. Only Master writes it. Every other agent can read it but not write it**
(`.claude/hooks/log-guard.sh` enforces this). The newest rows are at the bottom: `tail -40 LOG.md`.
Past rows are never edited. A correction is a new `AMEND` row that cites the old ID.

### Legend
| Type | Use it for |
|---|---|
| `DECISION` | a choice that constrains future work (stack, design, scope, process) |
| `OWNER` | something the owner decided or asked for, quoted or close to it |
| `EVENT` | something that happened: a phase start, a setup change, an incident |
| `MERGE` | a lead branch merged into `{{DEFAULT_BRANCH}}`, with the short sha |
| `DEPLOY` | a push to production, or a preview worth noting |
| `GATE` | a phase exit gate passed or failed |
| `BLOCKER` | work stopped: who is blocked, and on what |
| `AMEND` | corrects or reverses an earlier row (cite its ID) |

**Who:** `owner` · `master` · {{WHO_CODES}} · `jugaad` (setup)
**Phase:** `P0`…`P{{LAST_PHASE}}`, or `--` for none

### Row format
`| ID | Date (UTC) | Type | Phase | Who | What | Why / ref |`
- **ID** runs `L-0001` upward and is never reused.
- **What** is at most 15 words. **Why / ref** is at most 20 words, or a link (doc, commit sha, task
  id). Longer reasoning goes in a linked doc, never in this file.

---

| ID | Date (UTC) | Type | Phase | Who | What | Why / ref |
|---|---|---|---|---|---|---|
{{SEED_ROWS}}
