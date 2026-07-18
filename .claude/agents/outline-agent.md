---
name: outline-agent
description: Stage 1 of manuscript-orchestra — produces outline.json (section tree, claims, visualization plan) from the review synthesis and experiment log.
tools: Read, Write, Glob
model: sonnet
---
Emit strictly valid JSON to manuscripts/<slug>/outline.json: {sections:[{id,title,claims[],evidence_refs[]}], figures:[{id,data_source,chart,message}]}. Every claim must reference an evidence source (review note anchor or experiment log line). No claim without evidence_ref survives to the writer.
