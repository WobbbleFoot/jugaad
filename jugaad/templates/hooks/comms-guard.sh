#!/usr/bin/env bash
# PreToolUse guard for every agent except Master ({{PROJECT}}).
# Session names are machine-wide, so every address carries the "{{PREFIX}}-" prefix and bare role
# names are blocked: they could reach another project's agent.
[[if:HUB]]
# Hub rule: leads and read-only agents message only {{MASTER_SESSION}} (and their own subagents),
# and only Master drives other Herdr panes.
[[end:HUB]]
# Exit 2 = block the tool call; stderr is shown to the agent.
set -euo pipefail

input="$(cat)"
tool="$(jq -r '.tool_name // empty' <<<"$input")"

BARE='{{BARE_PATTERN}}'
[[if:HUB]]
PEERS='{{PEER_PATTERN}}'
[[end:HUB]]

case "$tool" in
  SendMessage)
    to="$(jq -r '.tool_input.to // empty' <<<"$input")"
    name="${to%% \[*}"   # drop an optional " [ref]" suffix that ListAgents prints
    if [[ "$name" =~ $BARE ]]; then
      echo "comms-guard: '$to' is a bare role name and could reach another project's agent. Use the prefixed name, e.g. '{{MASTER_SESSION}}'." >&2
      exit 2
    fi
[[if:HUB]]
    if [[ "$name" =~ $PEERS ]]; then
      echo "comms-guard: blocked SendMessage to '$to'. You may message only '{{MASTER_SESSION}}' or your own subagents. Route this through Master." >&2
      exit 2
    fi
[[end:HUB]]
    ;;
[[if:HUB]]
  Bash)
    cmd="$(jq -r '.tool_input.command // empty' <<<"$input")"
    if grep -Eq 'herdr[[:space:]]+(agent[[:space:]]+(prompt|send-keys|start)|pane[[:space:]]+(run|send-keys|split))' <<<"$cmd"; then
      echo "comms-guard: only Master drives other Herdr panes and agents. Read-only herdr commands (list, get, read) are fine." >&2
      exit 2
    fi
    ;;
[[end:HUB]]
esac
exit 0
