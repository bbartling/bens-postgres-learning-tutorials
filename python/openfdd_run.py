"""Run Open-FDD's shipped rules on the campus. Used by Days 68 and 74."""

from __future__ import annotations

TYPE = {"double": "double precision", "text": "text", "timestamp": "timestamptz"}


def create_inputs(cur, pack: dict) -> None:
    """The empty input tables every rule reads. TEMP: they belong to this connection and vanish with it."""
    for table, columns in pack["contract"].items():
        cur.execute(f"DROP TABLE IF EXISTS pg_temp.{table}")
        cur.execute(f"CREATE TEMP TABLE {table} (" + ", ".join(f'"{c["name"]}" {TYPE[c["type"]]}' for c in columns) + ")")


def fill_history(cur, site: str, equipment: str) -> int:
    """Tall to wide: one row per time, one column per role, in SI units. The fan status is also the proof that the unit runs."""
    cur.execute("""
        SELECT role, point_key FROM fdd.point
        WHERE site_id = %s AND equipment_id = %s AND role IS NOT NULL ORDER BY role""", (site, equipment))
    roles = cur.fetchall()
    pivot = ", ".join(f"max(value) FILTER (WHERE point_key = %s) AS {role}" for role, _ in roles)
    names = ", ".join(role for role, _ in roles)
    cur.execute(
        f"""INSERT INTO history (equipment_id, timestamp_utc, {names}, operating_status)
            SELECT %s, ts, {names}, supply_fan_operating_status
            FROM (SELECT ts, {pivot} FROM fdd.input_sample
                  WHERE site_id = %s AND point_key = ANY(%s) GROUP BY ts) AS wide""",
        (equipment, *(key for _, key in roles), site, [key for _, key in roles]),
    )
    return cur.rowcount


def run_rule(cur, pack: dict, rule_id: str) -> list[dict]:
    if pack.get("history_align_sql"):    # Open-FDD 5.2.2 and later: carry each value for an hour, once, before any rule
        cur.execute("CREATE TEMP TABLE aligned AS " + pack["history_align_sql"])
        cur.execute("TRUNCATE history")
        cur.execute("INSERT INTO history SELECT * FROM aligned")
        cur.execute("DROP TABLE aligned")
    cur.execute(pack["rules"][rule_id]["sql"])
    names = [column.name for column in cur.description]
    return [dict(zip(names, row)) for row in cur.fetchall()]
