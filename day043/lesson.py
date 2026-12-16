"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph
from rdflib.namespace import RDF, RDFS

from text_table import print_table

S223 = "http://data.ashrae.org/standard223#"


def local(term: str) -> str:
    text = str(term)
    if "#" in text:
        return text.rsplit("#", 1)[1]
    return text


def main() -> None:
    graph = Graph()
    graph.parse(ROOT / "semantic-models" / "223p-sketch.ttl")
    print(f"triples {len(graph)}")
    rows = []
    for subject in sorted(graph.subjects(RDF.type, None), key=str):
        for kind in graph.objects(subject, RDF.type):
            label = graph.value(subject, RDFS.label)
            rows.append((str(label) if label else "", local(kind)))
    rows.sort()
    print_table(["label", "s223_class"], rows)


if __name__ == "__main__":
    main()
