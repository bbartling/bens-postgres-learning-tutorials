"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from pyshacl import validate


def messages(report: str) -> None:
    for line in report.splitlines():
        stripped = line.strip()
        if stripped.startswith("Conforms:") or stripped.startswith("Message:"):
            print(stripped)


def main() -> None:
    shapes = str(ROOT / "semantic-models" / "shapes.ttl")
    campus_ok, _, campus_text = validate(
        str(ROOT / "semantic-models" / "building.ttl"),
        shacl_graph=shapes,
        inference="none",
    )
    broken_ok, _, broken_text = validate(
        str(ROOT / "semantic-models" / "examples" / "ahu_missing_sat.ttl"),
        shacl_graph=shapes,
        inference="none",
    )
    print(f"campus_conforms {campus_ok}")
    messages(campus_text)
    print(f"broken_conforms {broken_ok}")
    messages(broken_text)


if __name__ == "__main__":
    main()
