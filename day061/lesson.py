"""Day 61. The same three questions in pandas and in SQL, and a check that the answers are equal."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

import pandas as pd

from db import engine


def main() -> None:
    db = engine()
    tall = pd.read_sql_query(
        """SELECT p.equipment_id, p.kind, t.ts, t.value::float AS value
           FROM hvac.telemetry AS t JOIN hvac.points AS p USING (point_id)""", db)

    # pivot
    one = tall[tall.equipment_id == "AHU-1"].pivot(index="ts", columns="kind", values="value")
    wide = pd.read_sql_query(
        """SELECT t.ts, (max(t.value) FILTER (WHERE p.kind = 'supply_air_temp'))::float AS sat
           FROM hvac.telemetry AS t JOIN hvac.points AS p USING (point_id)
           WHERE p.equipment_id = 'AHU-1' GROUP BY t.ts ORDER BY t.ts""", db, index_col="ts")
    print("pivot equal:", wide.sat.equals(one.supply_air_temp.rename("sat")))

    # groupby
    zones = tall[tall.kind == "zone_air_temp"]
    means = zones.groupby("equipment_id").value.mean().round(2)
    sql = pd.read_sql_query(
        """SELECT p.equipment_id, round(avg(t.value), 2)::float AS mean_f
           FROM hvac.telemetry AS t JOIN hvac.points AS p USING (point_id)
           WHERE p.kind = 'zone_air_temp' GROUP BY 1""", db, index_col="equipment_id").mean_f
    print("groupby equal:", (sql - means).abs().max() < 0.011)

    # shift: with and without the group
    sat = tall[tall.kind == "supply_air_temp"].sort_values(["equipment_id", "ts"])
    right = sat.groupby("equipment_id").value.shift(1)
    wrong = sat.value.shift(1)
    print("rows without a previous sample, grouped:", int(right.isna().sum()))
    print("rows without a previous sample, not grouped:", int(wrong.isna().sum()))


if __name__ == "__main__":
    main()
