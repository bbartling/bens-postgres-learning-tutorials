"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from shifty.experimental.result_database import ResultDatabase

from text_table import print_table


def short(term):
    if term is None:
        return None
    text = str(term)
    if text.startswith("<") and "#" in text:
        return "ex:" + text.split("#", 1)[1].rstrip(">")
    return text


def main() -> None:
    folder = ROOT / "build" / "shifty"
    folder.mkdir(parents=True, exist_ok=True)
    database_path = folder / "day49.sqlite"
    database_path.unlink(missing_ok=True)
    database = ResultDatabase(database_path)
    database.add_shape_tables(str(ROOT / "shifty-labs" / "ahu_shape.ttl"))
    database.refresh(str(ROOT / "shifty-labs" / "ahu_cases.ttl"))
    connection = database.connection
    print("singleton column")
    rows = connection.execute(
        'SELECT focus, supply_air_temperature FROM "ex:AhuShape" ORDER BY focus'
    ).fetchall()
    print_table(
        ["focus", "supply_air_temperature"],
        [(short(focus), short(sensor)) for focus, sensor in rows],
    )
    print("every qualifying value")
    values = connection.execute(
        """
        SELECT v.focus, s.value
        FROM _shifty_result_values AS s
        JOIN _shifty_result_validation AS v ON v.result_id = s.result_id
        ORDER BY v.focus, s.value
        """
    ).fetchall()
    print_table(["focus", "value"], [(short(focus), short(value)) for focus, value in values])
    print("binding status")
    status = connection.execute(
        """
        SELECT focus, status, value_count, missing
        FROM _shifty_result_binding_status
        ORDER BY focus
        """
    ).fetchall()
    print_table(
        ["focus", "status", "value_count", "missing"],
        [(short(focus), state, count, missing) for focus, state, count, missing in status],
    )
    database.close()


if __name__ == "__main__":
    main()
