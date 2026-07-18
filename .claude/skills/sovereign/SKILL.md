---
name: sovereign
description: Weekly private contemplation generated locally from telemetry — Wu Wei, Dharma, latent-space reflection on the operator state. Use only when the operator invokes /sovereign or asks for the weekly contemplation. Runs strictly through bin/reason.sh on local Ollama/Hermes; never through cloud APIs.
disable-model-invocation: true
---

# Sovereign Loop (Floor 0 — Local Only)

## Absolute rule
This skill NEVER sends data to a cloud LLM. Claude Code acts only as a dumb shell here: gather inputs, pipe to `bin/reason.sh`, write the output file. Do not read, summarize, or reason about the telemetry content yourself.

## Procedure
1. Gather read-only inputs:
   - `observability/reports/weekly-metrics.json` (from quartermaster)
   - Last week entry of `vault/contemplations/` for continuity
2. Run: `bin/reason.sh sovereign observability/reports/weekly-metrics.json > vault/contemplations/$(date +%G-W%V).md`
3. Verify the output file exists and has frontmatter `tier: 1`, `provenance: sovereign-local`. Do not open or quote its body in the transcript.
4. Report to the operator only: "Contemplation for week <N> written to vault/contemplations/."

## What the local model is prompted to do (encoded in bin/reason.sh)
- Read intervention counts, action-to-talk ratio, reclaimed hours.
- Flag Air-Gap breaches and allostatic-overload signatures (rising micro-management).
- Reflect through Wu Wei / Sovereign-vs-peacekeeper framing; end with one attention-residue clearing prompt.
