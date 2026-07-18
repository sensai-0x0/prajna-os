#!/usr/bin/env python3
"""Compact the SQLite checkpoint store: keep the newest N snapshots per thread."""
import argparse, sqlite3
from pathlib import Path

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--keep-latest", type=int, default=5)
    ap.add_argument("--per-thread", action="store_true")
    ap.add_argument("--db", default=str(Path(__file__).with_name("checkpoints.sqlite")))
    a = ap.parse_args()
    con = sqlite3.connect(a.db)
    cur = con.cursor()
    cur.execute("""
        DELETE FROM checkpoints WHERE rowid IN (
          SELECT rowid FROM (
            SELECT rowid, ROW_NUMBER() OVER (
              PARTITION BY thread_id ORDER BY rowid DESC) rn
            FROM checkpoints) WHERE rn > ?)""", (a.keep_latest,))
    deleted = cur.rowcount
    con.commit(); con.execute("VACUUM"); con.close()
    print(f"pruned {deleted} checkpoint rows")

if __name__ == "__main__":
    main()
