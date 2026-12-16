"""Create the campus tables and load the CSVs.

From the repository root, with PostgreSQL running and the password set:

    set PGPASSWORD=postgres          # Windows Command Prompt
    $env:PGPASSWORD = "postgres"     # Windows PowerShell
    export PGPASSWORD=postgres       # macOS or Linux

    python python/load_postgres.py

The default connection is localhost:5432, database hvac_learning, user postgres.
Create that empty database first. windows-setup/README.md walks through it.

Pass --data-only if you already ran sql/schema.sql in pgAdmin.
"""

from __future__ import annotations

import argparse
import os
import shutil
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from db import connect

ROOT = Path(__file__).resolve().parents[1]


def apply_schema() -> None:
    psql = shutil.which("psql")
    schema = ROOT / "sql" / "schema.sql"
    if psql is None:
        raise SystemExit(
            "psql was not found on PATH. Open sql/schema.sql in the pgAdmin "
            "Query Tool, run it against hvac_learning, then run this script again "
            "with --data-only."
        )
    env = os.environ.copy()
    env.setdefault("PGPASSWORD", "postgres")
    env.setdefault("PGHOST", "localhost")
    env.setdefault("PGPORT", "5432")
    env.setdefault("PGUSER", "postgres")
    env.setdefault("PGDATABASE", "hvac_learning")
    subprocess.run(
        [psql, "-v", "ON_ERROR_STOP=1", "-f", str(schema)],
        check=True,
        env=env,
    )


def copy_csv(cur, table: str, columns: list[str], path: Path) -> None:
    column_list = ", ".join(columns)
    sql = (
        f"COPY {table} ({column_list}) FROM STDIN WITH "
        "(FORMAT csv, HEADER true, NULL '')"
    )
    with path.open("rb") as handle:
        with cur.copy(sql) as copy:
            while chunk := handle.read(1024 * 1024):
                copy.write(chunk)


def load_data() -> None:
    data = ROOT / "datasets"
    with connect() as conn:
        with conn.cursor() as cur:
            for table in (
                "hvac.telemetry",
                "hvac.injected_faults",
                "hvac.points",
                "hvac.equipment",
                "hvac.buildings",
            ):
                cur.execute(f"TRUNCATE {table} CASCADE")
            copy_csv(
                cur,
                "hvac.buildings",
                ["building_id", "name", "floors", "area_sqft"],
                data / "buildings.csv",
            )
            copy_csv(
                cur,
                "hvac.equipment",
                [
                    "equipment_id",
                    "building_id",
                    "name",
                    "equipment_type",
                    "parent_equipment_id",
                    "serves",
                ],
                data / "equipment.csv",
            )
            copy_csv(
                cur,
                "hvac.points",
                [
                    "point_id",
                    "equipment_id",
                    "name",
                    "kind",
                    "unit",
                    "brick_class",
                    "description",
                ],
                data / "points.csv",
            )
            copy_csv(
                cur,
                "hvac.injected_faults",
                [
                    "fault_id",
                    "rule_family",
                    "equipment_id",
                    "point_id",
                    "starts_at",
                    "ends_at",
                    "description",
                ],
                data / "faults.csv",
            )
            copy_csv(
                cur,
                "hvac.telemetry",
                ["ts", "point_id", "value"],
                data / "telemetry.csv",
            )
            # CSV column order is ts, point_id, value. The table column order
            # is point_id, ts, value. COPY uses the named column list above,
            # so the order in the file is the order in that list.
            cur.execute("SELECT count(*) FROM hvac.buildings")
            buildings = cur.fetchone()[0]
            cur.execute("SELECT count(*) FROM hvac.equipment")
            equipment = cur.fetchone()[0]
            cur.execute("SELECT count(*) FROM hvac.points")
            points = cur.fetchone()[0]
            cur.execute("SELECT count(*) FROM hvac.telemetry")
            samples = cur.fetchone()[0]
            cur.execute("SELECT count(*) FROM hvac.injected_faults")
            faults = cur.fetchone()[0]
        conn.commit()
    print(f"buildings {buildings}")
    print(f"equipment {equipment}")
    print(f"points {points}")
    print(f"telemetry {samples}")
    print(f"injected_faults {faults}")


def main() -> None:
    parser = argparse.ArgumentParser(description="Load the synthetic campus.")
    parser.add_argument(
        "--data-only",
        action="store_true",
        help="Skip sql/schema.sql and only load CSVs.",
    )
    args = parser.parse_args()
    if not args.data_only:
        apply_schema()
    load_data()


if __name__ == "__main__":
    main()
