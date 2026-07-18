---
name: graph-ops
description: All Neo4j knowledge-graph operations — creating Paper/Author/Method nodes, CITES/BUILDS_UPON/CONTRADICTS edges, betweenness centrality bridge discovery, and the sparse-cluster gap scan that formulates new research questions. Use whenever the task mentions the knowledge graph, Cypher, citations topology, research gaps, or GraphRAG.
---

# Graph Ops

Use the `neo4j` MCP server for every query. Never shell out to cypher-shell.

## Schema
- Nodes: `(:Paper {id, title, year, source})`, `(:Author {id, name})`, `(:Method {name})`, `(:Hypothesis {slug, status})`
- Edges: `(:Paper)-[:CITES]->(:Paper)`, `[:BUILDS_UPON]`, `[:CONTRADICTS]`, `(:Author)-[:WROTE]->(:Paper)`, `(:Hypothesis)-[:GROUNDED_BY]->(:Paper)`
- Every write must include a `source` property (s2 | arxiv | scribe | manual).

## Canonical queries

Bridge papers (betweenness centrality via GDS):
```cypher
CALL gds.graph.project("cite", "Paper", "CITES");
CALL gds.betweenness.stream("cite")
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).title AS title, score
ORDER BY score DESC LIMIT 15;
```

Gap scan (sparse clusters → formulated inquiries):
```cypher
MATCH (p:Paper)
WHERE p.year >= date().year - 1
WITH p, COUNT { (p)--() } AS degree
WHERE degree <= 1
RETURN p.title, p.id ORDER BY p.year DESC LIMIT 20;
```
For each returned orphan cluster, draft a formulated inquiry note to `vault/queue/formulated-<slug>.json` with `origin: gap-scan` and notify the operator in the loop summary — never auto-promote a formulated inquiry past the novelty check without operator sign-off.

## Rules
- Read queries: unrestricted within Tier 0/1 derived data.
- Writes: only from literature-review, scribe, or manuscript loops; always MERGE (idempotent), never CREATE duplicates.
- Never store Tier 2/3 content in the graph.
