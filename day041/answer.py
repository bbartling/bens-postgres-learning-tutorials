"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from rdflib import Graph


def main() -> None:
    graph = Graph()
    graph.parse(ROOT / "semantic-models" / "building.ttl")
    count = len(list(graph.query(
        """
        PREFIX brick: <https://brickschema.org/schema/Brick#>
        SELECT ?vav WHERE { ?vav a brick:Variable_Air_Volume_Box }
        """
    )))
    print(f"vavs {count}")


if __name__ == "__main__":
    main()
