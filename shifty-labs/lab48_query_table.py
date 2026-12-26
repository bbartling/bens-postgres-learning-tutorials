"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from shifty.experimental.result_database import ResultDatabase

from rdf_terms import literal_text
from text_table import print_table

QUERY = """
PREFIX brick: <https://brickschema.org/schema/Brick#>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
SELECT ?ahu ?sensor WHERE {
    ?ahu_iri a brick:AHU ;
             rdfs:label ?ahu ;
             brick:hasPoint ?sensor_iri .
    ?sensor_iri a brick:Supply_Air_Temperature_Sensor ;
                rdfs:label ?sensor .
}
ORDER BY ?ahu
"""


def main() -> None:
    folder = ROOT / "build" / "shifty"
    folder.mkdir(parents=True, exist_ok=True)
    database_path = folder / "day48.sqlite"
    database_path.unlink(missing_ok=True)
    database = ResultDatabase(database_path)
    database.add_query_table("ahu_supply", QUERY, graph_mode="data")
    database.refresh(str(ROOT / "semantic-models" / "building.ttl"))
    raw = database.connection.execute(
        "SELECT ahu, sensor FROM ahu_supply ORDER BY ahu"
    ).fetchall()
    print("stored N-Triples text")
    print_table(["ahu", "sensor"], raw)
    print("literals stripped")
    print_table(
        ["ahu", "sensor"],
        [(literal_text(ahu), literal_text(sensor)) for ahu, sensor in raw],
    )
    database.close()


if __name__ == "__main__":
    main()
