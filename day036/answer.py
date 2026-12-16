"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from db import connect


def main() -> None:
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute(
                "SELECT count(*) FROM hvac.equipment WHERE equipment_type = 'VAV'"
            )
            print(f"vavs {cur.fetchone()[0]}")


if __name__ == "__main__":
    main()
