"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from db import connect
from text_table import print_table


def main() -> None:
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT version()")
            print(cur.fetchone()[0])
            cur.execute(
                """
                SELECT equipment_id, name, serves
                FROM hvac.equipment
                WHERE equipment_type = 'AHU'
                ORDER BY equipment_id
                """
            )
            print_table(["equipment_id", "name", "serves"], cur.fetchall())


if __name__ == "__main__":
    main()
