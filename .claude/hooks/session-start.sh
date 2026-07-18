#!/usr/bin/env bash
# SessionStart: inject live context so the agent never needs a manual briefing.
# stdout is appended to the model context.
set -uo pipefail
ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"

echo "== Agentic OS Session Briefing =="
echo "-- Git --"
git -C "$ROOT" status --short --branch 2>/dev/null | head -20

echo "-- Research inbox (raw thoughts awaiting scribe) --"
ls -1t "$ROOT/vault/inbox" 2>/dev/null | head -10

echo "-- Active queue (promoted hypotheses) --"
ls -1t "$ROOT/vault/queue" 2>/dev/null | head -10

echo "-- Last LangGraph checkpoint --"
if [ -f "$ROOT/orchestration/langgraph/checkpoints.sqlite" ]; then
  sqlite3 "$ROOT/orchestration/langgraph/checkpoints.sqlite" \
    "SELECT thread_id, checkpoint_id FROM checkpoints ORDER BY rowid DESC LIMIT 3;" 2>/dev/null || echo "(unreadable)"
else
  echo "(no checkpoints yet)"
fi

echo "-- Watchtower --"
if curl -s -o /dev/null -m 1 http://localhost:13133 2>/dev/null; then
  echo "OTel collector: UP"
else
  echo "OTel collector: DOWN — telemetry will be dropped. Flag this to the operator."
fi
exit 0
