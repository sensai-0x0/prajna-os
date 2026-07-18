---
name: manuscript-orchestra
description: Produce a peer-review-grade LaTeX manuscript from a completed literature review and experiment log, using the PaperOrchestra multi-agent pattern (outline → plotting → section writing → adversarial refinement → latexmk PDF). Use whenever the operator asks to draft, write, or compile a paper, manuscript, preprint, or when a research loop reaches the writing stage.
---

# Manuscript Orchestra

## Pipeline (delegate each stage to the matching subagent in .claude/agents/)
1. **outline-agent** → reads `vault/10-internal/reviews/<slug>.md` + experiment log + `templates/paper.tex` constraints. Emits `manuscripts/<slug>/outline.json`: section tree, per-section claims, visualization plan (figure id, data source, chart type, intended message).
2. **plotting-agent** → one Python script per figure under `manuscripts/<slug>/figures/`, matplotlib (no seaborn), colorblind-safe palette, vector PDF output. After each render, critique the image (axes labeled? legend legible? message obvious?) and iterate max 3 rounds. Write a caption sidecar `<fig>.caption.md`.
3. **section-writer** → drafts Abstract, Intro, Method, Experiments, Conclusion into `paper.tex`. Only `\cite` keys present in `references.bib`; only `\cref{fig:...}` for figures that exist on disk. Build comparison tables directly from the experiment log — never invent numbers.
4. **refinement-agent** → adversarial review against the venue checklist in `references/review-rubric.md`. Verdict per issue: MUST-FIX / SHOULD-FIX / NIT. Apply MUST-FIX edits, re-review; halt rule: if two consecutive rounds produce no MUST-FIX, stop. Never soften a critique to pass your own gate.
5. **Compile**: `latexmk -pdf -interaction=nonstopmode paper.tex` in the manuscript dir. Fix errors from the log; the Stop hook will verify citations before you may finish.
6. Notify the operator with: PDF path, 5-bullet summary of claims, and the unresolved SHOULD-FIX list. **Do not** publish, push, or broadcast — those are operator-gated skills.

## State
All intermediate state lives in `manuscripts/<slug>/state.json` (outline hash, figure list, review rounds). Update it after every stage so an interrupted run resumes at the last completed stage.
