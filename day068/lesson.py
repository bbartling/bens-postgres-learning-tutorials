"""Day 68. Take three rules from the published open-fdd package, run them on every air handler, and store the results."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from db import connect
from openfdd_run import create_inputs, fill_history, run_rule
from setup_openfdd import SITE, pack
from text_table import print_table

RULES = ("AHU-SATDEV", "AHU-SIMUL", "AHU-OA-DMP-POS")


def status(row: dict) -> str:
    """The three answers a rule can give. No covered time is never a pass."""
    if row["fault_hours"] is None or not row["covered_hours"]:
        return "INCONCLUSIVE"
    return "FAULT" if row["fault_hours"] > 0 else "PASS"


def main() -> None:
    rules = pack()
    shown = []
    with connect() as conn, conn.cursor() as cur:
        cur.execute("DELETE FROM fdd.rule_result WHERE site_id = %s", (SITE,))
        cur.execute("SELECT min(ts), max(ts) FROM fdd.sample WHERE site_id = %s", (SITE,))
        start, end = cur.fetchone()
        for equipment in ("AHU-1", "AHU-2", "AHU-3"):
            create_inputs(cur, rules)
            fill_history(cur, SITE, equipment)
            for rule_id in RULES:
                row = run_rule(cur, rules, rule_id)[0]
                verdict = status(row)
                cur.execute(
                    """INSERT INTO fdd.rule_result
                           (site_id, equipment_id, rule_id, window_start, window_end, status, fault_hours, covered_hours, fault_pct, engine)
                       VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, 'course')""",
                    (SITE, equipment, rule_id, start, end, verdict, row["fault_hours"], row["covered_hours"], row["fault_pct"]))
                hours = "" if row["fault_hours"] is None else f"{row['fault_hours']:.2f}"
                shown.append((equipment, rule_id, verdict, hours, f"{row['covered_hours']:.2f}"))
    print_table(["equipment", "rule", "status", "fault_hours", "covered_hours"], shown)


if __name__ == "__main__":
    main()
