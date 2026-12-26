"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

import pandas as pd

from db import engine


def main() -> None:
    frame = pd.read_sql_query(
        """
        SELECT value
        FROM hvac.telemetry
        WHERE point_id = 'VAV-A1.ZT'
        """,
        engine(),
    )
    print(f"samples {len(frame)}")
    print(f"median_f {frame['value'].median():.2f}")


if __name__ == "__main__":
    main()
