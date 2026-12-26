"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

import pandas as pd


def main() -> None:
    points = pd.read_csv(ROOT / "datasets" / "points.csv")
    print(f"point_rows {len(points)}")
    print(f"ahu_sat {(points['point_id'] == 'AHU-1.SAT').sum()}")


if __name__ == "__main__":
    main()
