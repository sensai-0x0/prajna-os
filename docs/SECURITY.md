# Security Model

## Threat model
1. **Prompt injection via retrieved papers** — primary threat. Mitigations: MCP-only retrieval (raw curl is hook-blocked), untrusted-input directives in CLAUDE.md and lit-reviewer, operator gate before anything ships, publish/push operator-only.
2. **Data exfiltration of Tier 2/3** — sealed-tier quadruple enforcement (settings deny, tier-guard, blocklist-guard, gitignore) + WebFetch denied in managed settings + collector scrubbing.
3. **Destructive agency** — blocklist-guard (rm -rf, sudo, dd, protected-branch push), permission deny lists, /plan gate for bulk edits, managed-settings as the immutable floor that project settings cannot override.
4. **Credential leakage** — Doppler runtime injection; .env read-denied, hook-blocked, and gitignored; printenv / echo-$KEY patterns blocked; quarterly rotation.
5. **Supply chain (MCP/hooks)** — pinned versions, eval-headless as the change gate, /sec-audit monthly.

## Layered enforcement order
managed-settings.json (cannot be overridden) → settings.json deny → PreToolUse hooks (exit 2) → CLAUDE.md directives (probabilistic, last line of defense). Rule: anything that MUST hold is enforced deterministically at a layer above the model.

## Incident response
Contain (revoke Doppler tokens, docker compose down, stop claude sessions) →
inspect (OTel JSONL logs + transcripts are the flight recorder) → add a canary to
eval-headless reproducing the incident → fix → verify the canary passes → write a
post-mortem to vault/10-internal/audits/.
