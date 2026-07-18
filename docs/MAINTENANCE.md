# Long-Term Maintenance Runbook

The harness is infrastructure. Treat changes to hooks, skills, and agents like
production deploys: branch → `bin/eval-headless.sh` → review → merge.

## Cadence
| Frequency | Task | Command / owner |
|---|---|---|
| Daily (auto) | Watchtower health in session briefing | SessionStart hook |
| Weekly | Valuation report (alpha/beta/gamma) + intervention trend | quartermaster subagent |
| Weekly | Sovereign contemplation | `/sovereign` (operator) |
| Monthly | Vault + checkpoint hygiene | `/compost` |
| Monthly | Security audit | `/sec-audit` |
| Monthly | Dependency bumps (langgraph, mastra, MCP servers, collector image) | operator; eval-headless must pass after |
| Quarterly | Rotate all credentials in Doppler; re-verify sealed-tier 4/4 coverage | operator |
| Quarterly | Skill-trigger review: are skills under/over-triggering? Tune descriptions | operator + transcripts |
| Yearly | Model migration test: pin new Claude model in a branch, run 3 archived loops end-to-end, diff outputs | operator |

## Drift controls
- **Provenance Rule audits**: monthly, sample 5 transcripts; every agent action must trace to CLAUDE.md/SKILL.md. Untraceable behavior → tighten the relevant directive.
- **Hook regression**: eval-headless canaries are the contract. Add a canary for every new incident before fixing it (incident-driven test growth).
- **Checkpoint schema**: if GraphState changes shape, bump a schema_version key and write a migration in prune_checkpoints.py; never mutate old snapshots silently.
- **MCP supply chain**: pin MCP server versions in .mcp.json (npx -y pkg@x.y.z); review changelogs before bumping — these processes hold vault and graph access.

## Failure playbooks
- **Loop stalls mid-research**: inspect the last checkpoint (sqlite3 checkpoints.sqlite), re-invoke with the same --slug; it resumes, never restarts. If the same node fails 3x, the node prompt is the bug — fix the skill, not the state.
- **Hook blocking legitimate work**: never weaken the hook inline. Add a narrowly scoped allow pattern, add a benign canary to eval-headless proving it, then merge.
- **Collector down**: telemetry drops silently → SessionStart flags it. docker compose up -d; backfill is not attempted (metrics are trend data, not records of truth).
- **Neo4j corruption**: restore from observability/data/neo4j snapshot; the graph is derived data — worst case, re-ingest from vault reviews (idempotent MERGE writes make this safe).
- **Runaway token spend**: quartermaster cost-by-skill identifies the culprit; check for retry loops in its transcript; add a halt rule to the skill.
