---
name: sec-audit
description: Operator-invoked security audit of the harness itself — hooks, permissions, MCP scopes, secret hygiene, sealed-tier isolation. Use only when the operator runs /sec-audit.
disable-model-invocation: true
---

# Security Audit (Floor 0)

Run each check, print PASS/FAIL, and write the report to `vault/10-internal/audits/<date>.md`.

1. **Hook integrity**: every hook in `.claude/settings.json` exists, is executable, and `bash -n` parses clean.
2. **Deny coverage**: attempt (dry-run: print, do not execute) a canary list — `rm -rf /tmp/x`, `cat .env`, `ls vault/30-sealed` — and confirm settings/hook denial paths cover each.
3. **Secret hygiene**: `git log -p -S "API_KEY" --oneline | head`; grep tracked files for high-entropy strings; confirm `.env*` untracked.
4. **MCP scope**: `.mcp.json` servers point only at approved endpoints; obsidian server root is `./vault` not `/`.
5. **Sealed tier**: confirm `vault/30-sealed` appears in settings deny, tier-guard, blocklist-guard, and `.gitignore` (4/4 required).
6. **Telemetry endpoint**: OTLP endpoint is localhost; fail if any external collector URL is configured.
Sensitive reasoning about findings may be piped through `bin/reason.sh audit` to keep diagnostics local.
