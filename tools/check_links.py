"""Check relative links in Markdown, and reject a few junk patterns.

    python tools/check_links.py
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LINK = re.compile(r"(?<!\!)\[[^\]]+\]\(([^)]+)\)")
BANNED = ("utm_source", "&#x20;", "favicon")
SKIP = {".venv", "build", ".git", "__pycache__"}


def main() -> int:
    errors: list[str] = []
    files = sorted(
        path
        for path in ROOT.rglob("*.md")
        if not SKIP.intersection(path.relative_to(ROOT).parts)
    )
    if not files:
        print("no markdown files")
        return 1
    for path in files:
        text = path.read_text(encoding="utf-8")
        if not text.endswith("\n"):
            errors.append(f"{path}: missing trailing newline")
        for banned in BANNED:
            if banned in text:
                errors.append(f"{path}: contains {banned}")
        for match in LINK.finditer(text):
            target = match.group(1).strip()
            if target.startswith(("http://", "https://", "mailto:")):
                continue
            if target.startswith("#"):
                continue
            relative, _, _anchor = target.partition("#")
            if not relative:
                continue
            resolved = (path.parent / relative).resolve()
            if not resolved.exists():
                errors.append(f"{path}: broken link {target}")
    text_suffixes = {".sql", ".py", ".ttl", ".rq", ".yml", ".yaml", ".txt", ".csv", ".json"}
    text_files = [
        path
        for path in ROOT.rglob("*")
        if path.is_file()
        and not SKIP.intersection(path.relative_to(ROOT).parts)
        and (path.suffix.lower() in text_suffixes or path.name in {"LICENSE", ".gitignore"})
    ]
    for path in text_files:
        raw = path.read_bytes()
        if not raw.endswith(b"\n"):
            errors.append(f"{path}: missing trailing newline")
        if path.name != "check_links.py" and (
            b"utm_source" in raw or b"&#x20;" in raw or b"C:\\Users" in raw
        ):
            errors.append(f"{path}: contains a banned pattern")
    day_dirs = sorted(path.name for path in ROOT.glob("day[0-9][0-9][0-9]") if path.is_dir())
    if day_dirs != [f"day{n:03d}" for n in range(1, 61)]:
        errors.append(f"day folders are {day_dirs}")
    if errors:
        print("\n".join(errors))
        return 1
    print(f"ok {len(files)} markdown files")
    return 0


if __name__ == "__main__":
    sys.exit(main())
