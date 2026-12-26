"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph, Literal, URIRef
from rdflib.namespace import RDF, RDFS
from shifty.experimental.result_database import ResultDatabase

from db import connect
from rdf_terms import literal_text
from text_table import print_table

EX = "https://example.org/training-campus#"
BRICK = "https://brickschema.org/schema/Brick#"
HAS_POINT = URIRef(BRICK + "hasPoint")
SAT_CLASS = URIRef(BRICK + "Supply_Air_Temperature_Sensor")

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


def short(term):
    if term is None:
        return None
    text = str(term)
    if text.startswith("<") and "#" in text:
        return "ex:" + text.split("#", 1)[1].rstrip(">")
    return text


def shape_column(database):
    rows = database.connection.execute(
        'SELECT focus, supply_air_temperature FROM "ex:AhuShape" ORDER BY focus'
    ).fetchall()
    return [(short(focus), short(sensor)) for focus, sensor in rows]


def main() -> None:
    folder = ROOT / "build" / "shifty"
    folder.mkdir(parents=True, exist_ok=True)
    original = Graph()
    original.parse(ROOT / "shifty-labs" / "ahu_cases.ttl")
    fixed = Graph()
    fixed += original
    sat2 = URIRef(EX + "SAT2")
    fixed.add((URIRef(EX + "AHU2"), HAS_POINT, sat2))
    fixed.add((sat2, RDF.type, SAT_CLASS))
    fixed.add((sat2, RDFS.label, Literal("AHU-2.SAT")))
    fixed_path = folder / "ahu_cases_fixed.ttl"
    fixed.serialize(destination=fixed_path, format="turtle")

    database_path = folder / "day50.sqlite"
    database_path.unlink(missing_ok=True)
    database = ResultDatabase(database_path)
    database.add_shape_tables(str(ROOT / "shifty-labs" / "ahu_shape.ttl"))
    database.refresh(str(ROOT / "shifty-labs" / "ahu_cases.ttl"))
    print("before")
    print_table(["focus", "supply_air_temperature"], shape_column(database))
    database.refresh(str(fixed_path))
    print("after")
    print_table(["focus", "supply_air_temperature"], shape_column(database))
    database.close()

    extract_path = folder / "day50_campus.sqlite"
    extract_path.unlink(missing_ok=True)
    extract = ResultDatabase(extract_path)
    extract.add_query_table("ahu_supply", QUERY, graph_mode="data")
    extract.refresh(str(ROOT / "semantic-models" / "building.ttl"))
    labeled = [
        (literal_text(ahu), literal_text(sensor))
        for ahu, sensor in extract.connection.execute(
            "SELECT ahu, sensor FROM ahu_supply ORDER BY ahu"
        )
    ]
    extract.close()

    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute("CREATE SCHEMA IF NOT EXISTS lab")
            cur.execute("DROP TABLE IF EXISTS lab.ahu_from_shifty")
            cur.execute(
                """
                CREATE TABLE lab.ahu_from_shifty (
                    ahu TEXT PRIMARY KEY,
                    sensor TEXT NOT NULL
                )
                """
            )
            cur.executemany(
                "INSERT INTO lab.ahu_from_shifty (ahu, sensor) VALUES (%s, %s)",
                labeled,
            )
            cur.execute(
                """
                SELECT m.ahu, round(avg(t.value), 2) AS avg_supply_f
                FROM lab.ahu_from_shifty AS m
                JOIN hvac.telemetry AS t ON t.point_id = m.sensor
                GROUP BY m.ahu
                ORDER BY m.ahu
                """
            )
            print("postgres join")
            print_table(["ahu", "avg_supply_f"], cur.fetchall())
        conn.commit()


if __name__ == "__main__":
    main()
