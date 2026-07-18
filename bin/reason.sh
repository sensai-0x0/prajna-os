#!/usr/bin/env bash
# Local Sovereign pivot: pipe Floor-0 reasoning through Ollama/Hermes.
# Nothing sent here ever touches a cloud API.
# Usage: reason.sh <mode: sovereign|audit|compost> [input-file]
set -euo pipefail
MODE="${1:?mode required: sovereign|audit|compost}"
INPUT_FILE="${2:-/dev/stdin}"
HOST="${OLLAMA_HOST:-http://localhost:11434}"
MODEL="${SOVEREIGN_MODEL:-hermes3}"

case "$MODE" in
  sovereign)
    SYS="You are the Sovereign loop of a private Agentic OS. Input: weekly telemetry JSON (tasks automated, hours reclaimed, manual interventions, action-to-talk ratio, hook blocks). Write a private markdown contemplation for the operator. Begin the file with YAML frontmatter: tier: 1, provenance: sovereign-local, week: <ISO week>. Analyze whether interventions are rising (allostatic overload / Air-Gap breach signature). Reflect through Wu Wei and the Sovereign-vs-peacekeeper distinction: is the operator tuned to tactical closure or strategic synthesis? Be concrete, cite the numbers, no flattery. End with exactly one attention-residue clearing prompt.";;
  audit)
    SYS="You are a local security analyst. Input: raw audit findings from the harness. Classify each finding by severity (CRITICAL/HIGH/MED/LOW), note exploit path and remediation. Output markdown. Do not omit findings.";;
  compost)
    SYS="You are a context hygiene analyst. Input: listings of stale queue items, archives, checkpoints. Recommend keep/archive/delete per item with a one-line reason. Output markdown table.";;
  *) echo "unknown mode: $MODE" >&2; exit 1;;
esac

PAYLOAD=$(jq -n --arg model "$MODEL" --arg sys "$SYS" --arg content "$(cat "$INPUT_FILE")" \
  "{model:\$model, stream:false, messages:[{role:\"system\",content:\$sys},{role:\"user\",content:\$content}]}")

curl -s "$HOST/api/chat" -d "$PAYLOAD" | jq -r ".message.content"
