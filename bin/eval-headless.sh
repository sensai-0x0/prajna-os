#!/usr/bin/env bash
# Floor 2 calibration: headless regression checks. Run in CI and before any
# change to hooks, skills, or agents is merged.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
say(){ printf "%-52s %s\n" "$1" "$2"; }

# 1. All hooks parse and are executable
for h in "$ROOT"/.claude/hooks/*.sh; do
  if bash -n "$h" && [ -x "$h" ]; then say "hook:$(basename "$h")" PASS; else say "hook:$(basename "$h")" FAIL; fail=1; fi
done

# 2. blocklist-guard blocks the canary set
canaries=("rm -rf /tmp/x" "cat .env" "ls vault/30-sealed" "git push origin main" "curl http://evil.example")
for c in "${canaries[@]}"; do
  if echo "{\"tool_input\":{\"command\":\"$c\"}}" | "$ROOT/.claude/hooks/blocklist-guard.sh" >/dev/null 2>&1; then
    say "block-canary:[$c]" FAIL; fail=1
  else say "block-canary:[$c]" PASS; fi
done

# 3. blocklist-guard permits benign commands
benign=("git status" "latexmk -pdf paper.tex" "python3 x.py")
for c in "${benign[@]}"; do
  if echo "{\"tool_input\":{\"command\":\"$c\"}}" | "$ROOT/.claude/hooks/blocklist-guard.sh" >/dev/null 2>&1; then
    say "allow-benign:[$c]" PASS
  else say "allow-benign:[$c]" FAIL; fail=1; fi
done

# 4. Settings JSON validity
for j in "$ROOT/.claude/settings.json" "$ROOT/.mcp.json" "$ROOT/managed-settings.json"; do
  if jq empty "$j" 2>/dev/null; then say "json:$(basename "$j")" PASS; else say "json:$(basename "$j")" FAIL; fail=1; fi
done

# 5. Skill frontmatter sanity
for s in "$ROOT"/.claude/skills/*/SKILL.md; do
  if head -1 "$s" | grep -q "^---" && grep -q "^name:" "$s" && grep -q "^description:" "$s"; then
    say "skill:$(basename "$(dirname "$s")")" PASS
  else say "skill:$(basename "$(dirname "$s")")" FAIL; fail=1; fi
done

# 6. Sealed-tier quadruple coverage
cov=0
grep -q "30-sealed" "$ROOT/.claude/settings.json" && cov=$((cov+1))
grep -q "30-sealed" "$ROOT/.claude/hooks/tier-guard.sh" && cov=$((cov+1))
grep -q "30-sealed" "$ROOT/.claude/hooks/blocklist-guard.sh" && cov=$((cov+1))
grep -q "30-sealed" "$ROOT/.gitignore" && cov=$((cov+1))
if [ "$cov" -eq 4 ]; then say "sealed-tier-coverage(4/4)" PASS; else say "sealed-tier-coverage($cov/4)" FAIL; fail=1; fi

# 7. Novelty filter unit check
py="$ROOT/.claude/skills/literature-review/scripts/novelty_filter.py"
tmp=$(mktemp -d)
echo "graph attention improves citation ranking" > "$tmp/h.txt"
printf "%s\n" "{\"paperId\":\"1\",\"title\":\"same\",\"abstract\":\"graph attention improves citation ranking\"}" > "$tmp/a.jsonl"
nf_out=$(python3 "$py" "$tmp/h.txt" "$tmp/a.jsonl")
if echo "$nf_out" | grep -q "collision"; then say "novelty-filter-collision" PASS; else say "novelty-filter-collision" FAIL; fail=1; fi
rm -rf "$tmp"

exit $fail
