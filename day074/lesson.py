"""Day 74. Load a rule's input from the bindings with Open-FDD's own SQL, run the rule, and report every unit."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from open_fdd.rdf_bindings.history_sql import history_insert_sql

from bind_model import bind
from db import connect
from openfdd_run import create_inputs, run_rule
from setup_openfdd import SITE, pack
from text_table import print_table


def main() -> None:
    rules = pack()
    shown = []
    with connect() as conn, conn.cursor() as cur:
        bind(cur, SITE)
        for rule_id in ("AHU-SATDEV", "AHU-SIMUL"):
            load = history_insert_sql(rule_id, samples="fdd.historian")
            if not shown:
                print("Open-FDD's loader only takes units with the stamp:")
                print("   ", next(line.strip() for line in load.splitlines() if "conforms" in line), "\n")
            create_inputs(cur, rules)
            cur.execute(load)
            hours = {row["equipment_id"]: row for row in run_rule(cur, rules, rule_id)}
            cur.execute(
                """SELECT e.equipment_id, v.assessment_status, v.missing_roles
                   FROM fdd.rdf_validation_status AS v JOIN fdd.rdf_equipment AS e USING (site_id, equipment_uri)
                   WHERE v.site_id = %s AND v.computation_id = %s ORDER BY 1""", (SITE, rule_id))
            for equipment, assessment, missing in cur.fetchall():
                row = hours.get(equipment)
                verdict = "NOT ASSESSED" if row is None else "FAULT" if row["fault_hours"] else "PASS"
                shown.append((rule_id, equipment, verdict, "" if row is None else f"{row['fault_hours']:.2f}", missing))
    print_table(["rule", "equipment", "verdict", "fault_hours", "missing"], shown)


if __name__ == "__main__":
    main()
