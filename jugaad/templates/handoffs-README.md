# Handoffs

Each writing agent has one file here, named `<agent>.md`. Master also keeps the files for
read-only agents. Each file is a snapshot, not a history: overwrite it every time.[[if:LOG]] The history
lives in LOG.md.[[end:LOG]]

```
# <agent> handoff · <YYYY-MM-DD HH:MM UTC>
Phase: P<n> · Branch: <branch> @ <sha>
In flight: <task ids, one line each>
Workers out: <branch names and status>
Next step: <the very next action>
Watch out: <gotchas, half-done things>
```
