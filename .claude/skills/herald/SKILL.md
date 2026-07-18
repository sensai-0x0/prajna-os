---
name: herald
description: Translate an approved academic manuscript into a public, Tier-0 blog post for network broadcast. Use only after the operator has approved a manuscript and asks to broadcast, announce, blog, or publish findings publicly. High-signal zero-fluff style.
---

# Herald

## Boundary
Read inputs only from the approved manuscript abstract + core findings summary. Write only to `vault/00-public/blog/`. Never read Tier 1 experiment logs, Tier 2, or Tier 3 while this skill is active — if broader context seems needed, stop and ask the operator.

## Style contract
- 600–900 words. Lead with the systemic implication, not the method.
- No mathematical proofs; at most one equation if it *is* the finding.
- Short declarative sentences. No hype adjectives. No "in this post we will".
- End with: what changes for the reader, and one honest limitation.

## Output frontmatter
```yaml
tier: 0
status: queued-for-review
provenance: herald-skill
title:
slug:
date:
tags: []            # 3-6, lowercase
seo_description:    # <=155 chars
canonical_paper:    # path to the approved PDF
```
Queue in `vault/00-public/blog/` with `status: queued-for-review`. The operator flips status to `approved`; the publish skill (operator-invoked) ships it.
