---
name: publish
description: Ship an approved Tier-0 artifact — push the blog post to the public site repo and/or upload the manuscript preprint. Operator-invoked only; never available to autonomous selection.
disable-model-invocation: true
---

# Publish (Operator Gate)

Preconditions (verify all, refuse otherwise):
1. Target file frontmatter has `status: approved` set by the operator (check `git log -1 -- <file>` author is the operator, not the agent).
2. Citation verifier (Stop hook) passes for the linked manuscript.
3. Working tree clean apart from the artifact being shipped.

Then:
- Blog: copy post to the site repo, `git commit -m "post: <slug>"`, push to the site branch (NOT main of this repo).
- Preprint: print the exact upload checklist for the operator; do not upload credentials-gated destinations yourself.
- Log the publication event to Neo4j `(:Broadcast {slug, date})-[:ANNOUNCES]->(:Paper)`.
