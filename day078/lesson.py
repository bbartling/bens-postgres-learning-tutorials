"""Day 78. Watch a table grow by updating it, and see what each kind of VACUUM does to the file."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from db import connect


def main() -> None:
    with connect() as conn:
        conn.autocommit = True    # VACUUM cannot run inside a transaction
        conn.execute("DROP TABLE IF EXISTS lab.busy")
        conn.execute("CREATE TABLE lab.busy (id int, value numeric) WITH (autovacuum_enabled = off)")
        conn.execute("INSERT INTO lab.busy SELECT n, n FROM generate_series(1, 50000) AS n")
        start = conn.execute("SELECT pg_relation_size('lab.busy')").fetchone()[0]

        def show(what: str) -> None:
            size = conn.execute("SELECT pg_relation_size('lab.busy')").fetchone()[0]
            print(f"{what:<34} {size / start:.1f} x the first size")

        show("50,000 rows")
        conn.execute("UPDATE lab.busy SET value = value + 1")
        show("after updating every row once")
        conn.execute("VACUUM lab.busy")
        show("after VACUUM")
        conn.execute("UPDATE lab.busy SET value = value + 1")
        show("after a second update")
        conn.execute("VACUUM FULL lab.busy")
        show("after VACUUM FULL")
        conn.execute("DROP TABLE lab.busy")


if __name__ == "__main__":
    main()
