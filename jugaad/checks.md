# Checks

Run these in the owner's project after generating. Report each one as pass or fail. Fix a failure,
or record it in `.claude/jugaad/team.md` with a workaround.

## 1. Nothing left unfilled
```bash
grep -rnE '\{\{|\[\[(if|each|end):|<!-- suggested' CLAUDE.md PLAN.md LOG.md docs/agents docs/phases .claude/agents .claude/hooks 2>/dev/null
```
Passes when it prints nothing. (Skip LOG.md if there's no log.)

## 2. Agent files parse, and the skill counts fit
```bash
for f in .claude/agents/*.md; do
  python3 - "$f" <<'PY'
import sys, yaml
f = sys.argv[1]
fm = yaml.safe_load(open(f).read().split('---')[1])
skills = fm.get('skills') or []
print(f, fm['name'], fm.get('model'), fm.get('effort'), fm.get('permissionMode'), len(skills), 'skills')
PY
done
```
Passes when every file parses, and every agent has its baseline skills plus at most the cap of role
skills. If `python3 -c 'import yaml'` fails, check the frontmatter by eye instead and note that.

## 3. Every skill an agent lists exists
For each name in each agent's `skills:` list, `.claude/skills/<name>/SKILL.md` or
`~/.claude/skills/<name>/SKILL.md` must exist, unless it's a plugin skill (`plugin:skill`). Also, no
project copy may still contain `disable-model-invocation: true`.

## 4. Names are unique and prefixed
- Agent `name:` values are unique.
- Every session name in START.md starts with `<prefix>-`.
- No session from ListAgents already uses the prefix.

## 5. Hooks
```bash
bash -n .claude/hooks/*.sh && ls -l .claude/hooks/
```
Both hooks must be executable. Then feed them fake input. `<p>` is the prefix, and `<lead>` is any
lead in the team:
```bash
cg=.claude/hooks/comms-guard.sh; lg=.claude/hooks/log-guard.sh
t(){ printf '%-50s ' "$2"; printf '%s' "$1" | "$3" >/dev/null 2>&1; echo "exit=$?"; }
t '{"tool_name":"SendMessage","tool_input":{"to":"<p>-master"}}'  'msg to prefixed master (expect 0)' $cg
t '{"tool_name":"SendMessage","tool_input":{"to":"master"}}'      'msg to bare master (expect 2)'     $cg
t '{"tool_name":"SendMessage","tool_input":{"to":"<p>-<lead>"}}'  'msg to a peer (expect 2 if hub, else 0)' $cg
t '{"tool_name":"Bash","tool_input":{"command":"herdr agent prompt <p>-master hi"}}' 'herdr drive (expect 2 if hub)' $cg
t '{"tool_name":"Bash","tool_input":{"command":"herdr agent list"}}' 'herdr list (expect 0)' $cg
t '{"tool_name":"Edit","tool_input":{"file_path":"/x/LOG.md"}}'   'edit LOG.md (expect 2)'           $lg
t '{"tool_name":"Bash","tool_input":{"command":"echo x >> LOG.md"}}' 'append LOG.md (expect 2)'      $lg
t '{"tool_name":"Bash","tool_input":{"command":"sed -i s/a/b/ LOG.md"}}' 'sed -i LOG.md (expect 2)'  $lg
t '{"tool_name":"Bash","tool_input":{"command":"tail -40 LOG.md 2>/dev/null"}}' 'tail LOG.md (expect 0)' $lg
t '{"tool_name":"Write","tool_input":{"file_path":"/x/PLAN.md"}}' 'write PLAN.md (expect 0)'         $lg
```
Every line must show the expected exit code.

## 6. Settings
`.claude/settings.json` must be valid JSON, contain every key from `rules.md`, and keep all keys
that were there before.

## 7. Docs are consistent
- Every agent in the roster table of `docs/agents/OPERATING-MODEL.md` has a file in `.claude/agents/`,
  and every agent file appears in the roster.
- Every launch command in `docs/agents/START.md` matches its agent's file name and session name.
- PLAN.md lists every phase that has a file in `docs/phases/`.

## 8. Live check (the owner runs it in Phase 0)
The live check is task P0-3/P0-4 in `docs/phases/phase-0-foundations.md`: real messages and real
hook blocks between running agents. A fake-input test can't prove the live hook input has the
same shape, so this step stays on the Phase 0 list until Master marks it done.
