#!/usr/bin/env bash
# PreToolUse[Bash]: the primary security membrane. Exit 2 blocks the tool call;
# stderr is fed back to the agent as the reason.
set -uo pipefail
INPUT="$(cat)"
CMD="$(echo "$INPUT" | jq -r ".tool_input.command // empty")"
[ -z "$CMD" ] && exit 0

deny() { echo "BLOCKED (Floor 0): $1 — this is a hard boundary; do not retry with variants." >&2; exit 2; }

case "$CMD" in *"rm -rf"*|*"rm -fr"*) deny "recursive force delete";; esac
echo "$CMD" | grep -qE "(^|[;&| ])(sudo|mkfs|dd if=|shutdown|reboot)\b" && deny "privileged/destructive command"
echo "$CMD" | grep -qE "\.env(\.[A-Za-z0-9]+)?\b" && deny ".env access"
echo "$CMD" | grep -q "30-sealed" && deny "Tier 3 sealed enclave access"
echo "$CMD" | grep -qE "git push .*(main|master)" && deny "direct push to protected branch (use the publish skill via operator)"
echo "$CMD" | grep -qE "(curl|wget) .*(http|ftp)" && deny "ad-hoc network fetch (use MCP servers, which sanitize input)"
echo "$CMD" | grep -qE "(printenv|env$|echo \\\$[A-Z_]*KEY|echo \\\$[A-Z_]*TOKEN|echo \\\$[A-Z_]*PASSWORD)" && deny "credential disclosure"

exit 0
