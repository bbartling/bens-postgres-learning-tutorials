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
    query = """
        PREFIX brick: <https://brickschema.org/schema/Brick#>
        SELECT (count(?sensor) AS ?n) WHERE {
            ?sensor a brick:Supply_Air_Temperature_Sensor .
        }
    """
    row = list(graph.query(query))[0]
    print(f"supply_sensors {int(row.n)}")


if __name__ == "__main__":
    main()
