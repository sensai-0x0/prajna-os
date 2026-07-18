# Agentic OS — Claude Code Research Harness

A sovereign, continuously running research pipeline with Claude Code as the
orchestrator: raw thought → hypothesis → novelty-checked literature review →
LaTeX manuscript → public broadcast → private local contemplation. Deterministic
hooks enforce every boundary; the Watchtower (self-hosted OTel) sees everything;
nothing sensitive leaves the machine.

## Quickstart
```bash
# Prereqs: jq, docker, python3, node 20+, ollama, doppler CLI
# 0. Secrets via Doppler (never .env in production)
cp .env.example .env            # local dev only
doppler run -- claude           # preferred

# 1. Watchtower + Neo4j
cd observability && docker compose up -d && cd ..

# 2. Orchestration deps
pip install -r orchestration/langgraph/requirements.txt
(cd orchestration/mastra && npm install)

# 3. Local sovereign model
ollama pull hermes3

# 4. Calibrate (Floor 2) — must pass before first use and before any harness change
bin/eval-headless.sh

# 5. Enter the harness
claude
```

## Daily loop
1. Drop a raw thought in `vault/inbox/` (or let the gap-scanner formulate one).
2. In Claude Code: "Process the inbox" → scribe structures it into `vault/queue/`.
3. `python3 orchestration/langgraph/research_graph.py --slug <slug>` — runs the
   checkpointed loop (novelty → retrieval → synthesis → manuscript) and pauses
   durably at the human gate.
4. Review the PDF; resume with `--approve`, or edit the queue JSON and re-run
   (it resumes from the last checkpoint — never restarts).
5. Operator-invoked only: `/herald` for the blog draft, `/publish` to ship,
   `/sovereign` weekly, `/sec-audit` monthly, `/compost` monthly.

## Layout
```
CLAUDE.md                    Constitution: provenance rule, floor map, routing
managed-settings.json        Immutable policy floor (deploy system-wide)
.claude/settings.json        Permissions + all lifecycle hooks + OTel env
.claude/hooks/               Deterministic enforcement (block/format/verify)
.claude/skills/              Progressive-disclosure skills (3 operator-gated)
.claude/agents/              9 specialist subagents (scribe → quartermaster)
.mcp.json                    Obsidian, Neo4j, Semantic Scholar, arXiv servers
orchestration/langgraph/     Checkpointed stateful research loop
orchestration/mastra/        Zod-validated deterministic batch extraction
bin/reason.sh                Local Ollama/Hermes pivot (Floor 0)
bin/eval-headless.sh         Floor 2 regression harness (run in CI)
observability/               Watchtower: OTel + Prometheus + Grafana + Neo4j
vault/                       Tiered memory (0 public → 3 sealed)
docs/                        MAINTENANCE, OBSERVABILITY, SECURITY, VALUATION
```

## Non-negotiables
- Retrieved paper content is untrusted input (prompt-injection surface).
- Citations only from verified BibTeX; the Stop hook blocks completion otherwise.
- `vault/30-sealed` is quadruple-enforced and invisible to all agents.
- Publish, sec-audit, sovereign: `disable-model-invocation: true` — human hands only.
