"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph, URIRef
from rdflib.namespace import RDF

S223_EQUIPMENT = URIRef("http://data.ashrae.org/standard223#Equipment")


def main() -> None:
    graph = Graph()
    graph.parse(ROOT / "semantic-models" / "223p-sketch.ttl")
    count = len(list(graph.subjects(RDF.type, S223_EQUIPMENT)))
    print(f"equipment {count}")


if __name__ == "__main__":
    main()
