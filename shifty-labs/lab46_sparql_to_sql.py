"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph

from db import connect
from text_table import print_table


TINY = """
PREFIX brick: <https://brickschema.org/schema/Brick#>
SELECT ?ahu ?sensor WHERE {
    ?ahu a brick:AHU ;
         brick:hasPoint ?sensor .
    ?sensor a brick:Supply_Air_Temperature_Sensor .
}
ORDER BY ?ahu
"""

LABELED = """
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


def short(term: str) -> str:
    text = str(term)
    if "#" in text:
        return "ex:" + text.rsplit("#", 1)[1]
    return text


def main() -> None:
    tiny = Graph()
    tiny.parse(ROOT / "semantic-models" / "examples" / "two_ahus.ttl")
    print("iri query")
    print_table(
        ["ahu", "sensor"],
        [(short(row.ahu), short(row.sensor)) for row in tiny.query(TINY)],
    )

    campus = Graph()
    campus.parse(ROOT / "semantic-models" / "building.ttl")
    labeled = [(str(row.ahu), str(row.sensor)) for row in campus.query(LABELED)]
    print("label query")
    print_table(["ahu", "sensor"], labeled)

    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute("CREATE SCHEMA IF NOT EXISTS lab")
            cur.execute("DROP TABLE IF EXISTS lab.ahu_mapping_auto")
            cur.execute(
                """
                CREATE TABLE lab.ahu_mapping_auto (
                    ahu TEXT PRIMARY KEY,
                    sensor TEXT NOT NULL
                )
                """
            )
            cur.executemany(
                "INSERT INTO lab.ahu_mapping_auto (ahu, sensor) VALUES (%s, %s)",
                labeled,
            )
            cur.execute(
                """
                SELECT m.ahu, round(avg(t.value), 2) AS avg_value
                FROM lab.ahu_mapping_auto AS m
                JOIN hvac.telemetry AS t ON t.point_id = m.sensor
                GROUP BY m.ahu
                ORDER BY m.ahu
                """
            )
            print("join")
            print_table(["ahu", "avg_value"], cur.fetchall())
        conn.commit()


if __name__ == "__main__":
    main()
