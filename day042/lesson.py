"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph

from text_table import print_table


def short_class(term: str) -> str:
    text = str(term)
    if "#" in text:
        return text.rsplit("#", 1)[1]
    return text


def main() -> None:
    graph = Graph()
    graph.parse(ROOT / "semantic-models" / "building.ttl")
    rows = graph.query(
        """
        PREFIX brick: <https://brickschema.org/schema/Brick#>
        PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
        SELECT ?equip_label ?class (count(?point) AS ?points) WHERE {
            ?equip a ?class ;
                   rdfs:label ?equip_label ;
                   brick:hasPoint ?point .
            FILTER NOT EXISTS { ?equip brick:isPointOf ?owner }
            FILTER(STRSTARTS(STR(?class), STR(brick:)))
        }
        GROUP BY ?equip_label ?class
        ORDER BY ?equip_label
        """
    )
    table = [(str(row.equip_label), short_class(row["class"]), int(row.points)) for row in rows]
    print_table(["equipment", "brick_class", "points"], table)


if __name__ == "__main__":
    main()
