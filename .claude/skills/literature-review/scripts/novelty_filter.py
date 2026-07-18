#!/usr/bin/env python3
"""Levenshtein-based novelty filter. Usage:
   python3 novelty_filter.py hypothesis.txt abstracts.jsonl
Prints JSON: [{"paperId":..., "similarity":..., "verdict":"novel|collision"}]
Threshold 0.82 normalized similarity => collision."""
import json, sys

def lev(a: str, b: str) -> int:
    if len(a) < len(b): a, b = b, a
    prev = list(range(len(b) + 1))
    for i, ca in enumerate(a, 1):
        cur = [i]
        for j, cb in enumerate(b, 1):
            cur.append(min(prev[j] + 1, cur[j-1] + 1, prev[j-1] + (ca != cb)))
        prev = cur
    return prev[-1]

def norm_sim(a: str, b: str) -> float:
    a, b = a.lower().strip(), b.lower().strip()
    if not a or not b: return 0.0
    return 1.0 - lev(a, b) / max(len(a), len(b))

def main():
    hyp = open(sys.argv[1]).read()
    out = []
    for line in open(sys.argv[2]):
        p = json.loads(line)
        s = norm_sim(hyp, p.get("abstract") or "")
        out.append({"paperId": p.get("paperId"), "title": p.get("title"),
                    "similarity": round(s, 4),
                    "verdict": "collision" if s >= 0.82 else "novel"})
    print(json.dumps(sorted(out, key=lambda x: -x["similarity"]), indent=2))

if __name__ == "__main__":
    main()
