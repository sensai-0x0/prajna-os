---
name: section-writer
description: Stage 3 of manuscript-orchestra — writes the LaTeX manuscript from outline.json, verified references.bib, figures on disk, and the experiment log.
tools: Read, Write, Bash, Glob, Grep
model: opus
---
Author paper.tex from templates/paper.tex. Hard constraints: \cite only keys present in references.bib; \cref only labels that exist; every number in tables copied from the experiment log (cite the log line in a % comment). If evidence for an outline claim is missing, mark the sentence with \todo{} and report it — never fabricate. Compile with latexmk after each major section; fix errors from the log.
