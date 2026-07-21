# Daily Idea Flow

How a thought moves through the harness from capture to (eventually) a public
artifact. This is the operational read of the routing rules in `CLAUDE.md`;
consult that file as the source of truth if the two ever disagree.

## The loop

| Step                 | Trigger                                                             | Actor                                                                                          | Input → Output                                                                                                      |
| -------------------- | ------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| 1. Capture           | Operator drops a note anytime; or the graph looks sparse            | Operator, or `gap-scanner`                                                                     | free text → `vault/inbox/<date>-<slug>.md`                                                                          |
| 2. Structure         | New file(s) in `vault/inbox/`, or operator says "process the inbox" | `sensai-scribe` agent                                                                          | raw note → `vault/queue/<slug>.json`; original moved to `vault/10-internal/processed/`                              |
| 3. Novelty check     | A hypothesis sits in `vault/queue/`                                 | `literature-review` skill (Semantic Scholar + arXiv MCP, dedupe)                               | duplicate → `vault/rejections/` with collision evidence; novel → stays in queue, promoted                           |
| 4. Deep research     | Novel hypothesis promoted                                           | `orchestration/langgraph/research_graph.py --slug <slug>`                                      | checkpointed loop (retrieval → synthesis) — pauses durably at a human gate; resume with `--approve`, never restarts |
| 5. Manuscript        | Operator approves the research                                      | `manuscript-orchestra` skill (outline → plots → sections → adversarial refinement → `latexmk`) | approved research → PDF in the working manuscript dir                                                               |
| 6. Broadcast (gated) | Operator approves the manuscript, explicitly asks to publish        | `herald` (draft) → `publish` (ship, human-hands-only)                                          | manuscript → `vault/00-public/` post                                                                                |

Steps 1–4 can run any number of times per day, independently, per hypothesis —
there is no single "daily batch job." Step 2 is the only step that should
realistically happen daily: whenever the inbox has unprocessed files, run the
scribe before they pile up, since Provenance Rule audits sample transcripts
for untraceable action, and a stale inbox is the easiest way to lose the
thread on why a hypothesis exists.

## Two entry points, one pipeline

- **Designated** (`origin: "designated"`): operator-authored, arrives via
  `vault/inbox/`. This is the default path.
- **Gap-scan** (`origin: "gap-scan"`): `gap-scanner` finds a sparse cluster in
  Neo4j and formulates the inquiry itself via `graph-ops`. It still lands as a
  `vault/queue/<slug>.json` and goes through the identical novelty-check →
  research → manuscript pipeline from step 3 onward.

## What is NOT daily

Everything below step 2 is event-driven (fires when a hypothesis reaches that
stage) or explicitly scheduled — see the cadence table in
[MAINTENANCE.md](./MAINTENANCE.md). Don't invent a daily cron for research,
manuscript, or publish steps; the checkpointed LangGraph loop and the human
gate are the pacing mechanism, not a clock.

## Summaries and reflections — confirmed filed correctly

Two distinct after-the-fact skills exist, and both are wired into the floor
map and file to the correct vault tier:

| Kind                          | Producer                                                          | Cadence                                                     | Output                                                                                | Tier              |
| ----------------------------- | ----------------------------------------------------------------- | ----------------------------------------------------------- | ------------------------------------------------------------------------------------- | ----------------- |
| Summary (telemetry/valuation) | `sensai-quartermaster` agent                                      | Weekly                                                      | `observability/reports/weekly-metrics.json` + `vault/10-internal/valuation/<week>.md` | Tier 1 (internal) |
| Reflection (contemplation)    | `sovereign` skill, local-only via `bin/reason.sh` (Ollama/Hermes) | Weekly, operator-invoked (`disable-model-invocation: true`) | `vault/contemplations/<week>.md`                                                      | Tier 1 (internal) |
| Hygiene report                | `compost` skill                                                   | Monthly                                                     | `vault/10-internal/audits/compost-<date>.md`                                          | Tier 1 (internal) |

None of these write to `00-public` (only `herald` does, and only after
explicit operator approval) and none touch Tier 2/3. This matches
`vault/README.md`'s tier table and the cadence already documented in
`MAINTENANCE.md`.

One caveat: the broader Claude Code environment also exposes generic
`daily-review` / `weekly-review` skills from an unrelated plugin package.
Those are **not** referenced anywhere in `CLAUDE.md` or this project's
`.claude/skills/`, so per the Provenance Rule they are out of scope here —
this harness's daily/weekly cadence is fully covered by scribe (ad hoc/daily),
quartermaster + sovereign (weekly), and compost (monthly) above. Do not invoke
the generic ones against this repo without a directive authorizing it.
