# Algorithmic Valuation Model

Computed weekly by the quartermaster from Watchtower data. Success is measured,
not felt.

## Variables
- **alpha — Programmatic Efficiency** = (baseline_tokens − actual_tokens) × blended_rate + cache_savings. Baseline: recorded token cost of the same loop class before optimization (append baselines to this file as they are established).
- **beta — Reclaimed Executive Capacity** = Σ(hours_reclaimed_by_task_class × operator_rate). Task-class hour estimates (audit yearly against reality): literature review 6h, LaTeX assembly 3h, blog translation 1.5h, figure production 2h.
- **gamma — Risk Insulation Premium** = Σ(hook_blocks × severity_weight). Weights: sealed-tier attempt 8, destructive shell 5, credential pattern 5, protected push 3, bulk-edit-without-plan 1. Priced at conservative remediation cost ($250/weighted point default — tune to context).

## Report format (vault/10-internal/valuation/<ISO-week>.md)
Frontmatter: tier 1, provenance quartermaster.
Table: alpha, beta, gamma, total; trend vs 4-week mean; top-3 cost skills;
intervention count + WoW delta (feeds the sovereign overload detection).

## Honesty rules
- Never let the agent estimate its own hours_reclaimed without the task-class table.
- Re-baseline alpha after any model migration (new models shift the denominator).
- A rising gamma is ambiguous: more attacks blocked or more agent misbehavior — the quartermaster must break it down by rule before claiming it as value.
