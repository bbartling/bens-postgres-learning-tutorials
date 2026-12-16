"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

import json


def main() -> None:
    payload = json.loads((ROOT / "datasets" / "api_sample.json").read_text(encoding="utf-8"))
    points = sorted({row["point_id"] for row in payload["samples"]})
    print(f"samples {len(payload['samples'])}")
    print("points " + ",".join(points))


if __name__ == "__main__":
    main()
