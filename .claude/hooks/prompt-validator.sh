#!/usr/bin/env bash
# UserPromptSubmit: reject high-blast-radius prompts that lack a /plan prefix.
# Exit 2 blocks the prompt; stderr is shown to the user.
set -uo pipefail
INPUT="$(cat)"
PROMPT="$(echo "$INPUT" | jq -r ".prompt // empty")"

if echo "$PROMPT" | grep -qiE "(refactor (all|every)|rewrite the (whole|entire)|delete (all|every)|migrate everything|across (the|all) (repo|codebase|vault))"; then
  if ! echo "$PROMPT" | grep -q "^/plan"; then
    echo "BLOCKED (Floor 2): bulk-modification intent detected without /plan prefix. Re-issue as: /plan <your request> so a reviewable plan is produced before execution." >&2
    exit 2
  fi
fi
exit 0
