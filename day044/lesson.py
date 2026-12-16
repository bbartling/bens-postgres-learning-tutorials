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
    query = (ROOT / "semantic-models" / "queries" / "ahu_supply_sensors.rq").read_text(encoding="utf-8")
    rows = [(str(row.ahu), str(row.sensor)) for row in graph.query(query)]
    print_table(["ahu", "sensor"], rows)


if __name__ == "__main__":
    main()
