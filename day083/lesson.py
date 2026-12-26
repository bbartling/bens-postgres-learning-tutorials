"""Day 83. The same search, once with glued text and once with a parameter."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from db import connect

TYPED = "nothing' OR 'a' = 'a"    # what somebody typed into the search box


def main() -> None:
    with connect() as conn:
        glued = f"SELECT count(*) FROM hvac.points WHERE point_id = '{TYPED}'"
        print("glued into the query, points shown:", conn.execute(glued).fetchone()[0])

        safe = "SELECT count(*) FROM hvac.points WHERE point_id = %s"
        print("sent as a parameter, points shown: ", conn.execute(safe, (TYPED,)).fetchone()[0])


if __name__ == "__main__":
    main()
