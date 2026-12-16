"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph

from text_table import print_table


def main() -> None:
    graph = Graph()
    graph.parse(ROOT / "semantic-models" / "building.ttl")
    print(f"triples {len(graph)}")
    rows = graph.query(
        """
        PREFIX brick: <https://brickschema.org/schema/Brick#>
        PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
        SELECT ?label WHERE {
            ?equip a brick:AHU ;
                   rdfs:label ?label .
        }
        ORDER BY ?label
        """
    )
    print_table(["ahu"], [(str(row.label),) for row in rows])


if __name__ == "__main__":
    main()
