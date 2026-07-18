#!/usr/bin/env bash
# SubagentStop: lightweight provenance check — subagent outputs written to the
# vault must carry frontmatter with tier + provenance keys.
set -uo pipefail
ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
recent=$(find "$ROOT/vault/10-internal" "$ROOT/vault/00-public" -name "*.md" -mmin -5 2>/dev/null)
for f in $recent; do
  if ! head -12 "$f" | grep -q "^tier:"; then
    echo "Provenance check: $f is missing YAML frontmatter (tier/status/provenance). Add it before finishing." >&2
    exit 2
  fi
done
exit 0
