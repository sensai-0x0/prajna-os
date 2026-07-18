"""Durable, checkpointed deep-research loop for the Agentic OS.

State machine: ideate -> novelty_gate -> retrieve -> synthesize -> (figures || writing handled
by Claude Code subagents) -> human_gate -> archive.

Run:
    python3 research_graph.py --slug my-hypothesis            # start or resume
    python3 research_graph.py --slug my-hypothesis --approve  # release the human gate
Checkpoints: SQLite (local sovereign default). Swap PostgresSaver for clustered deploys.
"""
from __future__ import annotations

import argparse
import json
import operator
import subprocess
from pathlib import Path
from typing import Annotated, TypedDict

from langgraph.checkpoint.sqlite import SqliteSaver
from langgraph.graph import END, StateGraph
from langgraph.types import interrupt

ROOT = Path(__file__).resolve().parents[2]
CKPT = str(Path(__file__).with_name("checkpoints.sqlite"))


class GraphState(TypedDict, total=False):
    slug: str
    hypothesis: str
    methodology: str
    # Annotated reducers: parallel branches append, never clobber.
    bibtex: Annotated[list[str], operator.add]
    figures: Annotated[list[str], operator.add]
    review_comments: Annotated[list[dict], operator.add]
    novelty: dict
    synthesis_path: str
    approved: bool


def _claude(prompt: str, agent: str | None = None) -> str:
    """Delegate a step to Claude Code headless mode. The harness (hooks, skills,
    permissions) governs the call exactly as in interactive use."""
    cmd = ["claude", "-p", prompt, "--output-format", "text"]
    if agent:
        cmd = ["claude", "-p", f"Use the {agent} subagent. {prompt}", "--output-format", "text"]
    out = subprocess.run(cmd, capture_output=True, text=True, cwd=ROOT, timeout=3600)
    if out.returncode != 0:
        raise RuntimeError(f"claude -p failed: {out.stderr[-2000:]}")
    return out.stdout


def ideate(state: GraphState) -> GraphState:
    q = json.loads((ROOT / "vault/queue" / f"{state[slug]}.json").read_text())
    return {"hypothesis": q["hypothesis"], "methodology": q.get("methodology", "")}


def novelty_gate(state: GraphState) -> GraphState:
    _claude(f"Run the literature-review skill novelty check only (steps 1-3) for vault/queue/{state[slug]}.json; write verdict JSON to vault/queue/{state[slug]}.novelty.json", agent="lit-reviewer")
    verdict = json.loads((ROOT / "vault/queue" / f"{state[slug]}.novelty.json").read_text())
    return {"novelty": verdict}


def route_novelty(state: GraphState) -> str:
    return "retrieve" if state["novelty"].get("verdict") == "novel" else "reject"


def reject(state: GraphState) -> GraphState:
    return {}


def retrieve(state: GraphState) -> GraphState:
    _claude(f"Complete literature-review skill steps 4-7 for {state[slug]}.", agent="lit-reviewer")
    bib = (ROOT / "vault/10-internal/manuscripts" / state["slug"] / "references.bib")
    entries = [e for e in bib.read_text().split("@") if e.strip()] if bib.exists() else []
    return {"bibtex": [f"@{e}" for e in entries]}


def synthesize(state: GraphState) -> GraphState:
    path = f"vault/10-internal/reviews/{state[slug]}.md"
    return {"synthesis_path": path}


def manuscript(state: GraphState) -> GraphState:
    _claude(f"Run the manuscript-orchestra skill for {state[slug]} through stage 5 (compiled PDF). Do not broadcast.")
    return {}


def human_gate(state: GraphState) -> GraphState:
    # Durable pause: persists in the checkpoint until the operator resumes with approval.
    decision = interrupt({
        "artifact": f"vault/10-internal/manuscripts/{state[slug]}/paper.pdf",
        "question": "Approve manuscript? (resume with --approve, or edit state to inject corrections)",
    })
    return {"approved": bool(decision)}


def archive(state: GraphState) -> GraphState:
    return {}


def build():
    g = StateGraph(GraphState)
    for name, fn in [("ideate", ideate), ("novelty_gate", novelty_gate), ("reject", reject),
                     ("retrieve", retrieve), ("synthesize", synthesize),
                     ("manuscript", manuscript), ("human_gate", human_gate), ("archive", archive)]:
        g.add_node(name, fn)
    g.set_entry_point("ideate")
    g.add_edge("ideate", "novelty_gate")
    g.add_conditional_edges("novelty_gate", route_novelty, {"retrieve": "retrieve", "reject": "reject"})
    g.add_edge("reject", END)
    g.add_edge("retrieve", "synthesize")
    g.add_edge("synthesize", "manuscript")
    g.add_edge("manuscript", "human_gate")
    g.add_edge("human_gate", "archive")
    g.add_edge("archive", END)
    return g


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--slug", required=True)
    ap.add_argument("--approve", action="store_true")
    args = ap.parse_args()

    with SqliteSaver.from_conn_string(CKPT) as saver:
        app = build().compile(checkpointer=saver)
        cfg = {"configurable": {"thread_id": args.slug}}
        if args.approve:
            from langgraph.types import Command
            for ev in app.stream(Command(resume=True), cfg):
                print(list(ev.keys()))
        else:
            for ev in app.stream({"slug": args.slug}, cfg):
                print(list(ev.keys()))


if __name__ == "__main__":
    main()
