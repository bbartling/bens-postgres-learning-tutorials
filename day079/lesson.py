"""Day 79. The same question asked in two ways. Compare how many rows PostgreSQL had to read."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from db import connect
from text_table import print_table

SLOW = "SELECT avg(value) FROM hvac.telemetry WHERE point_id = 'AHU-1.SAT' AND ts::date = DATE '2024-01-18'"
FAST = """SELECT avg(value) FROM hvac.telemetry
          WHERE point_id = 'AHU-1.SAT' AND ts >= TIMESTAMP '2024-01-18' AND ts < TIMESTAMP '2024-01-19'"""


def rows_thrown_away(node: dict) -> int:
    """Rows the plan read and did not need, over all its steps."""
    own = node.get("Rows Removed by Filter", 0) + node.get("Rows Removed by Index Recheck", 0)
    return own + sum(rows_thrown_away(child) for child in node.get("Plans", []))


def main() -> None:
    rows = []
    with connect() as conn:
        conn.execute("ANALYZE hvac.telemetry")
        conn.execute("SET max_parallel_workers_per_gather = 0")    # one worker, so the counts are easy to read
        answers = []
        for name, query in (("function on the column", SLOW), ("range on the bare column", FAST)):
            plan = conn.execute("EXPLAIN (ANALYZE, FORMAT JSON) " + query).fetchone()[0][0]["Plan"]
            answers.append(conn.execute(query).fetchone()[0])
            rows.append((name, rows_thrown_away(plan)))
    print_table(["how you ask", "rows read for nothing"], rows)
    print("same answer:", answers[0] == answers[1])


if __name__ == "__main__":
    main()
