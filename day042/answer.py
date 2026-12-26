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
    count = 0
    for row in graph.query(
        """
        PREFIX brick: <https://brickschema.org/schema/Brick#>
        SELECT ?sensor WHERE { ?sensor a brick:Zone_Air_Temperature_Sensor }
        """
    ):
        count += 1
    print(f"zone_sensors {count}")


if __name__ == "__main__":
    main()
