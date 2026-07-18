#!/usr/bin/env bash
# PostToolUse[Edit|Write]: deterministic formatting outside the context window.
# Never blocks (exit 0 always) — formatting is the harness's job, not the model's.
set -uo pipefail
INPUT="$(cat)"
FP="$(echo "$INPUT" | jq -r ".tool_input.file_path // .tool_input.path // empty")"
[ -z "$FP" ] || [ ! -f "$FP" ] && exit 0

case "$FP" in
  *.tex) command -v latexindent >/dev/null && latexindent -w -s "$FP" >/dev/null 2>&1 ;;
  *.py)  command -v ruff >/dev/null && ruff format "$FP" >/dev/null 2>&1 ;;
  *.ts|*.tsx|*.js|*.json|*.md)
         command -v npx >/dev/null && npx --yes prettier --write "$FP" >/dev/null 2>&1 ;;
  *.bib) command -v bibtool >/dev/null && bibtool -s -i "$FP" -o "$FP" >/dev/null 2>&1 ;;
esac
exit 0
