#!/usr/bin/env bash
# PreToolUse[Edit|Write|MultiEdit]: enforce the data classification matrix on file writes.
set -uo pipefail
INPUT="$(cat)"
FP="$(echo "$INPUT" | jq -r ".tool_input.file_path // .tool_input.path // empty")"
[ -z "$FP" ] && exit 0

case "$FP" in
  *vault/30-sealed*) echo "BLOCKED (Floor 3): Tier 3 sealed enclave is off-limits to all agents." >&2; exit 2;;
  *vault/20-client-coded*) echo "BLOCKED (Floor 3): Tier 2 is operator-write-only." >&2; exit 2;;
  *.env*|*secrets/*) echo "BLOCKED (Floor 0): secret material." >&2; exit 2;;
esac
exit 0
