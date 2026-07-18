# Observability — The Watchtower (Floor 5)

## Data flow
Claude Code (OTLP env in .claude/settings.json) → local OTel collector
(attribute scrubbing → batch) → Prometheus (metrics) + JSONL file (logs) →
Grafana at http://localhost:3000. Everything binds to 127.0.0.1.

## What Claude Code emits natively
- claude_code.token.usage (by type: input/output/cache) — cost attribution
- claude_code.cost.usage — spend
- claude_code.session.count, claude_code.lines_of_code.count
- tool-decision logs (accept/reject) — hook-block analytics

## Golden signals and alert thresholds (Grafana)
| Signal | Query sketch | Alert |
|---|---|---|
| Daily spend | sum(rate(claude_code_cost_usage[1d])) | above budget/day |
| Hook blocks by rule | count logs where decision=reject, by rule | first occurrence of a novel rule firing |
| Checkpoint resumes | counter incremented by research_graph | more than 3 resumes on one thread (thrash) |
| Manual interventions | quartermaster weekly json | +30% WoW → sovereign flag |
| Collector health | up{job="otel-collector"} | down 5m |

## Valuation pipeline
quartermaster reads Prometheus + logs → observability/reports/weekly-metrics.json
→ alpha/beta/gamma report in vault/10-internal/valuation/ (see docs/VALUATION.md)
→ the sovereign loop consumes the same JSON locally. One telemetry source, three consumers.

## Privacy stance
The attributes/scrub processor deletes prompt content and key-like attributes at
the collector edge — defense in depth even though everything is localhost. Log
retention: 10x50MB rotation (~2 months). No external exporter may be added
without passing /sec-audit check 6.
