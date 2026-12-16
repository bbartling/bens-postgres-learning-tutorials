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
            cur.execute(
                """
                SELECT f.fault_id,
                       f.rule_family,
                       f.equipment_id,
                       COALESCE(sum(r.samples), 0) AS reported_samples
                FROM hvac.injected_faults AS f
                LEFT JOIN fdd.v_fault_report AS r
                    ON r.equipment_id = f.equipment_id
                   AND r.day BETWEEN f.starts_at::date AND f.ends_at::date
                   AND r.rule = CASE f.rule_family
                        WHEN 'SAT_OUT_OF_RANGE' THEN 'sat_out_of_range'
                        WHEN 'SIMULTANEOUS_HEAT_COOL' THEN 'simultaneous_heat_cool'
                        WHEN 'STUCK_DAMPER' THEN 'stuck_damper'
                        WHEN 'SENSOR_FLATLINE' THEN 'sensor_flatline'
                        WHEN 'DATA_GAP' THEN 'data_gap'
                   END
                WHERE f.rule_family <> 'NULL_VALUE'
                GROUP BY f.fault_id, f.rule_family, f.equipment_id, f.starts_at
                ORDER BY f.starts_at
                """
            )
            print("planted faults the report caught")
            print_table(
                ["fault_id", "rule_family", "equipment_id", "reported_samples"],
                cur.fetchall(),
            )


if __name__ == "__main__":
    main()
