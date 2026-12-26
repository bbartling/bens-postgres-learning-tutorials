"""Day 71. Read the SHACL shapes and print the table that each rule asks for."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from bind_model import read_shapes


def main() -> None:
    for rule, slots in read_shapes().items():
        table = "needs_" + rule.lower().replace("-", "_")
        print(f"-- {rule}")
        print(f"CREATE TABLE {table} (")
        print("    equipment text PRIMARY KEY,")
        lines = [f"    {slot.role} text{' NOT NULL' if slot.at_least else ''}" for slot in slots]
        print(",\n".join(lines))
        print(");\n")


if __name__ == "__main__":
    main()
