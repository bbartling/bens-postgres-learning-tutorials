"""Install Open-FDD's own tables beside the campus, and load the campus into them.

Run once before Day 66, and again whenever you want a clean copy:

    python python/setup_openfdd.py

It takes the schema from the published open-fdd package, so the tables are the ones a real site has:

* fdd.point        one row per sensor or command, with its role and unit conversion
* fdd.sample       the readings, in the unit the building sent (a teaching table: a real site has its own history table)
* fdd.input_sample the readings in SI units, which is what the rules read
* fdd.rule_result  what each rule said
* fdd.rdf_*        the bindings contract of Module 15

The campus keeps building-local time without a zone. Open-FDD wants a real instant, so this script reads it as America/Chicago.
"""

from __future__ import annotations

import csv
import json
import sys
from importlib.resources import files
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from db import connect

SITE = "campus"
ZONE = "America/Chicago"
DATA = files("open_fdd") / "data"

# What the campus calls a point -> what Open-FDD calls that role.
ROLE = {
    "supply_air_temp": "discharge_air_temperature",
    "supply_air_temp_sp": "discharge_air_temperature_setpoint",
    "return_air_temp": "return_air_temperature",
    "mixed_air_temp": "mixed_air_temperature",
    "heating_valve_cmd": "heating_valve_position_command",
    "cooling_valve_cmd": "cooling_valve_position_command",
    "oa_damper_cmd": "outdoor_air_intake_damper_position_command",
    "fan_status": "supply_fan_operating_status",
    "zone_air_temp": "zone_air_temperature",
    "discharge_air_temp": "terminal_unit_discharge_air_temperature",
    "vav_damper_cmd": "damper_position_command",
    "outside_air_temp": "outdoor_air_intake_temperature",
    "chw_supply_temp": "supply_chilled_water_temperature",
    "chw_return_temp": "return_chilled_water_temperature",
    "hw_supply_temp": "supply_hot_water_temperature",
    "hw_return_temp": "return_hot_water_temperature",
}
# Unit on the point -> (SI unit, scale, offset). value_si = value * scale + offset.
SI = {"°F": ("DEG_C", 5 / 9, -32 * 5 / 9), "%": ("PERCENT", 1.0, 0.0), "0/1": ("bool", 1.0, 0.0)}


def pack() -> dict:
    return json.loads((DATA / "pack-postgres.json").read_text(encoding="utf-8"))


def points() -> list[tuple]:
    rows = []
    with (ROOT / "datasets" / "points.csv").open(encoding="utf-8", newline="") as handle:
        for p in csv.DictReader(handle):
            role = ROLE.get(p["kind"])
            if p["kind"] == "run_status":
                role = "chiller_operating_status" if p["equipment_id"].startswith("CH") else "boiler_operating_status"
            unit, scale, offset = SI[p["unit"]]
            rows.append((SITE, p["point_id"], p["equipment_id"], role, "bool" if unit == "bool" else "numeric", unit, p["unit"], scale, offset))
    return rows


def install() -> None:
    with connect() as conn, conn.cursor() as cur:
        cur.execute("SET client_min_messages TO WARNING")
        for table in ("rule_result", "rule_config", "point", "sample", "rdf_equipment", "rdf_point_bindings",
                      "rdf_validation_status", "rdf_topology_edges", "rdf_design_params", "binding_subject_map"):
            cur.execute(f"DROP TABLE IF EXISTS fdd.{table} CASCADE")
        cur.execute((DATA / "core.sql").read_text(encoding="utf-8"))
        cur.execute((DATA / "rdf_projection.sql").read_text(encoding="utf-8"))
        cur.execute(pack()["helpers_sql"])
        cur.execute("""
            CREATE TABLE fdd.sample (
                site_id   text NOT NULL,
                point_key text NOT NULL,
                ts        timestamptz NOT NULL,
                value     double precision,
                PRIMARY KEY (site_id, point_key, ts)
            )""")
        cur.executemany("""
            INSERT INTO fdd.point (site_id, point_key, equipment_id, role, kind, unit, source_unit, si_scale, si_offset)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)""", points())
        cur.execute(f"""
            INSERT INTO fdd.sample (site_id, point_key, ts, value)
            SELECT '{SITE}', point_id, ts AT TIME ZONE '{ZONE}', value FROM hvac.telemetry""")
        cur.execute("""
            CREATE OR REPLACE VIEW fdd.input_sample AS
            SELECT s.site_id, s.point_key, s.ts, s.value * p.si_scale + p.si_offset AS value
            FROM fdd.sample AS s
            JOIN fdd.point AS p USING (site_id, point_key)
            WHERE s.value IS NOT NULL""")
        # The shape Open-FDD's bindings loader asks for (Day 74): the raw reading, looked up by the name the historian uses.
        cur.execute("""
            CREATE OR REPLACE VIEW fdd.historian AS
            SELECT site_id, point_key AS external_ref_id, ts AS timestamp_utc, value
            FROM fdd.sample WHERE value IS NOT NULL""")
        cur.execute("SELECT (SELECT count(*) FROM fdd.point), (SELECT count(*) FROM fdd.sample)")
        n_points, n_samples = cur.fetchone()
    with connect() as conn:
        conn.autocommit = True
        conn.execute("ANALYZE fdd.sample")
    print(f"fdd.point {n_points}")
    print(f"fdd.sample {n_samples}")


if __name__ == "__main__":
    install()
