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
    database_path = folder / "day47.sqlite"
    database_path.unlink(missing_ok=True)
    database = ResultDatabase(database_path)
    database.add_shape_tables(str(ROOT / "shifty-labs" / "ahu_shape.ttl"))
    database.refresh(str(ROOT / "shifty-labs" / "ahu_cases.ttl"))
    connection = database.connection
    shape_rows = connection.execute(
        'SELECT focus, supply_air_temperature FROM "ex:AhuShape" ORDER BY focus'
    ).fetchall()
    print("ex:AhuShape")
    print_table(
        ["focus", "supply_air_temperature"],
        [(short(focus), short(sensor)) for focus, sensor in shape_rows],
    )
    validation = connection.execute(
        "SELECT focus, conforms FROM _shifty_result_validation ORDER BY focus"
    ).fetchall()
    print("validation")
    print_table(["focus", "conforms"], [(short(focus), conforms) for focus, conforms in validation])
    database.close()
    print("shifty 0.7 experimental result database")


if __name__ == "__main__":
    main()
