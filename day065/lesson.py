"""Day 65. The rule of lesson.sql written in pandas, and a check that both give the same hours."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

import numpy as np
import pandas as pd

from db import connect, engine
from text_table import print_table


def rule(wide: pd.DataFrame) -> tuple[float, float]:
    """Fault hours and covered hours of one air handler. Columns: sat, sp, fan. Index: time."""
    unknown = wide[["sat", "sp", "fan"]].isna().any(axis=1)
    raw = pd.Series(np.select([wide.fan == 0, unknown, (wide.sat - wide.sp).abs() > 3], [0, np.nan, 1], 0), index=wide.index)
    hours = -wide.index.to_series().diff(-1).dt.total_seconds() / 3600
    same = raw.eq(raw.shift())                      # NaN never equals NaN, as in SQL
    streak = (~same).cumsum()
    streak_hours = hours.groupby(streak).cumsum()
    return hours[(raw == 1) & (streak_hours >= 0.5)].sum(), hours[raw.notna()].sum()


def main() -> None:
    tall = pd.read_sql_query(
        """SELECT p.equipment_id, p.kind, t.ts, t.value::float AS value
           FROM hvac.telemetry AS t JOIN hvac.points AS p USING (point_id)
           WHERE p.kind IN ('supply_air_temp', 'supply_air_temp_sp', 'fan_status')""", engine())
    names = {"supply_air_temp": "sat", "supply_air_temp_sp": "sp", "fan_status": "fan"}
    pandas_rows = []
    for equipment, rows in tall.groupby("equipment_id"):
        wide = rows.pivot(index="ts", columns="kind", values="value").rename(columns=names)
        fault, covered = rule(wide)
        pandas_rows.append((equipment, f"{fault:.2f}", f"{covered:.2f}"))
    print_table(["equipment_id", "fault_hours", "covered_hours"], pandas_rows)

    query = (Path(__file__).parent / "lesson.sql").read_text(encoding="utf-8")
    query = query[query.index("WITH wide"):]
    with connect() as conn:
        sql_rows = [tuple(str(cell) for cell in row) for row in conn.execute(query)]
    print("SQL and pandas agree:", sql_rows == pandas_rows)


if __name__ == "__main__":
    main()
