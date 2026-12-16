"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from pathlib import Path

import pandas as pd

from db import connect


def main() -> None:
    csv_path = ROOT / "datasets" / "equipment.csv"
    frame = pd.read_csv(csv_path)
    print(f"csv_rows {len(frame)}")
    print("csv_columns " + ",".join(frame.columns))
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT count(*) FROM hvac.equipment")
            print(f"sql_rows {cur.fetchone()[0]}")
    export_dir = ROOT / "datasets" / "exports"
    export_dir.mkdir(parents=True, exist_ok=True)
    ahu = frame.loc[frame["equipment_type"] == "AHU", ["equipment_id", "serves"]]
    ahu = ahu.sort_values("equipment_id")
    out = export_dir / "ahu_list.csv"
    ahu.to_csv(out, index=False)
    print(f"wrote {out.relative_to(ROOT).as_posix()} rows {len(ahu)}")


if __name__ == "__main__":
    main()
