#!/usr/bin/env bash
# Stop hook: block task completion if a manuscript in flight has unresolved citations.
# Exit 2 forces the agent to continue and repair before declaring done.
set -uo pipefail
ROOT="${CLAUDE_PROJECT_DIR:-$(pwd)}"
shopt -s nullglob
FAIL=0
for tex in "$ROOT"/vault/10-internal/manuscripts/*/paper.tex; do
  dir="$(dirname "$tex")"
  bib="$dir/references.bib"
  # every \cite{key} must exist in references.bib
  keys=$(grep -oE "\\\\cite[tp]?\{[^}]+\}" "$tex" | sed -E "s/.*\{([^}]+)\}.*/\1/" | tr "," "\n" | sort -u)
  for k in $keys; do
    if [ -f "$bib" ] && ! grep -q "@[a-zA-Z]*{$k," "$bib"; then
      echo "Citation verification failed: \\cite{$k} in $tex has no entry in references.bib. Resolve via the literature-review skill (verified BibTeX only — never fabricate an entry)." >&2
      FAIL=1
    fi
  done
  # undefined \cref targets
  if [ -f "$dir/paper.log" ] && grep -q "Reference .* undefined" "$dir/paper.log"; then
    echo "LaTeX log reports undefined references in $dir — recompile and fix before stopping." >&2
    FAIL=1
  fi
done
[ "$FAIL" -eq 1 ] && exit 2
exit 0
