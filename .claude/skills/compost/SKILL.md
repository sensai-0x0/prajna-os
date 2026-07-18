---
name: compost
description: Context and vault hygiene — prune stale queue items, archive completed loops, deduplicate graph nodes, and compact LangGraph checkpoints. Use when the operator runs /compost or asks to clean up, prune, or archive the research workspace.
---

# Compost

1. Queue: items older than 30 days with status `awaiting-operator` → move to `vault/rejections/stale/` with a one-line reason.
2. Reviews/manuscripts of shipped papers → move working dirs to `vault/10-internal/archive/<year>/`, keep the PDF + final .tex + references.bib.
3. Checkpoints: `python3 orchestration/langgraph/prune_checkpoints.py --keep-latest 5 --per-thread` (deletes superseded snapshots of finished threads only).
4. Graph: MERGE-dedupe Paper nodes sharing DOI; report counts, never delete nodes with edges to a Hypothesis.
5. Emit a compost report to `vault/10-internal/audits/compost-<date>.md`. Nothing in this skill may touch Tier 2/3.
