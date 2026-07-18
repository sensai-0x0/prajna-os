# Vault — Floor 3 Memory
| Dir | Tier | Agents |
|---|---|---|
| 00-public | 0 | herald writes; all read |
| 10-internal | 1 | pipeline read/write |
| 20-client-coded | 2 | operator only (hook-enforced) |
| 30-sealed | 3 | nobody; quadruple-enforced (settings deny, tier-guard, blocklist-guard, gitignore) |
| inbox | 1 | operator drops raw thoughts; scribe consumes |
| queue | 1 | structured hypotheses awaiting/under research |
| contemplations | 1 | sovereign loop output (local-only generation) |
| rejections | 1 | non-novel hypotheses with collision evidence |
Every note carries frontmatter: tier, status, provenance.
