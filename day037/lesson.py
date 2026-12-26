"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

import pandas as pd

from db import engine
from text_table import print_table


def main() -> None:
    query = """
        SELECT p.equipment_id,
               round(avg(t.value), 2) AS mean_f
        FROM hvac.telemetry AS t
        JOIN hvac.points AS p ON p.point_id = t.point_id
        WHERE p.kind = 'zone_air_temp'
          AND t.ts >= TIMESTAMP '2024-01-09'
          AND t.ts < TIMESTAMP '2024-01-10'
        GROUP BY p.equipment_id
        ORDER BY p.equipment_id
    """
    frame = pd.read_sql_query(query, engine())
    rows = [(row.equipment_id, f"{row.mean_f:.2f}") for row in frame.itertuples(index=False)]
    print_table(["equipment_id", "mean_f"], rows)
    print(f"rows {len(frame)}")


if __name__ == "__main__":
    main()
