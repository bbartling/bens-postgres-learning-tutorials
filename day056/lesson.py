"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph

from db import connect
from text_table import print_table

QUERY = """
PREFIX brick: <https://brickschema.org/schema/Brick#>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
SELECT ?equipment ?point ?klass WHERE {
    ?equip rdfs:label ?equipment ;
           brick:hasPoint ?point_iri .
    ?point_iri rdfs:label ?point ;
               a ?klass .
    FILTER (STRSTARTS(STR(?klass), STR(brick:)))
}
ORDER BY ?point
"""


def local_name(term) -> str:
    text = str(term)
    if "#" in text:
        return text.rsplit("#", 1)[1]
    return text


def main() -> None:
    graph = Graph()
    graph.parse(ROOT / "semantic-models" / "building.ttl")
    rows = [
        (str(row.equipment), str(row.point), local_name(row.klass))
        for row in graph.query(QUERY)
    ]
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute("CREATE SCHEMA IF NOT EXISTS fdd")
            cur.execute("DROP TABLE IF EXISTS fdd.rdf_point_map")
            cur.execute(
                """
                CREATE TABLE fdd.rdf_point_map (
                    equipment_id TEXT NOT NULL,
                    point_id TEXT PRIMARY KEY,
                    brick_class TEXT NOT NULL
                )
                """
            )
            cur.executemany(
                """
                INSERT INTO fdd.rdf_point_map (equipment_id, point_id, brick_class)
                VALUES (%s, %s, %s)
                """,
                rows,
            )
            cur.execute(
                """
                SELECT
                    (SELECT count(*) FROM fdd.rdf_point_map) AS graph_points,
                    (SELECT count(*) FROM hvac.points) AS table_points,
                    (
                        SELECT count(*)
                        FROM fdd.rdf_point_map AS g
                        JOIN hvac.points AS p ON p.point_id = g.point_id
                        WHERE p.equipment_id = g.equipment_id
                          AND p.brick_class = g.brick_class
                    ) AS matching_points
                """
            )
            print_table(
                ["graph_points", "table_points", "matching_points"],
                cur.fetchall(),
            )
        conn.commit()


if __name__ == "__main__":
    main()
