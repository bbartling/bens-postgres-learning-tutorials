"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph, URIRef
from rdflib.namespace import RDF
from pyshacl import validate

BRICK_AHU = URIRef("https://brickschema.org/schema/Brick#AHU")
BRICK_SAT = URIRef("https://brickschema.org/schema/Brick#Supply_Air_Temperature_Sensor")
EX = "https://example.org/training-campus#"


def main() -> None:
    graph = Graph()
    graph.parse(ROOT / "semantic-models" / "examples" / "ahu_missing_sat.ttl")
    graph.add((URIRef(EX + "AHU9_SAT"), RDF.type, BRICK_SAT))
    graph.add((URIRef(EX + "AHU9"), URIRef("https://brickschema.org/schema/Brick#hasPoint"), URIRef(EX + "AHU9_SAT")))
    ok, _, _ = validate(graph, shacl_graph=str(ROOT / "semantic-models" / "shapes.ttl"), inference="none")
    print(f"repaired_conforms {ok}")
    # Silence unused constant if a reader wonders why AHU is imported.
    assert BRICK_AHU


if __name__ == "__main__":
    main()
