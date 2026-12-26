"""Run every day's SQL and Python, fill expected-output markers, and check that the pages still show the truth.

From the repository root:

    python tools/run_course.py
    python tools/run_course.py --fill
    python tools/run_course.py --check

Markers in a day's README look like @@EXPECTED:lesson.sql@@ inside a text fence.
--fill replaces each marker with the stdout of that file.
--check compares each output with the page, and each script with its copy on the page. Lines that hold a version, a size or a planner cost
differ from build to build. The days in BUILD_DEPENDENT are run, but their output is not compared.

Days 66 and later need Open-FDD's tables. The runner installs them with python/setup_openfdd.py before the first of those days.
"""

from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
from pathlib import Path

# psql prints these on their own line. pgAdmin puts them in Messages, not Data Output.
# psql command tags, including "CREATE SCHEMA IF NOT EXISTS ...".
# Result grids are indented or start with a header, so they do not match.
COMMAND_TAG = re.compile(
    r"^(SET|DO|BEGIN|COMMIT|ROLLBACK|ANALYZE|CALL|COMMENT|GRANT|REVOKE|"
    r"CREATE|DROP|ALTER|REFRESH|INSERT|UPDATE|DELETE|TRUNCATE|SELECT|VACUUM)\b"
)

ROOT = Path(__file__).resolve().parents[1]
VENV = [ROOT / ".venv" / "bin" / "python", ROOT / ".venv" / "Scripts" / "python.exe"]
PYTHON = next((path for path in VENV if path.exists()), Path(sys.executable))
OPENFDD_FROM = 66
# These lessons read tables that their own Python script fills.
PYTHON_FIRST = {73, 74}
BUILD_DEPENDENT = {1, 31, 32, 33, 35, 36, 51, 54, 77}
OUT = ROOT / "build" / "out"

ENV = os.environ.copy()
ENV.setdefault("PGHOST", "localhost")
ENV.setdefault("PGPORT", "5432")
ENV.setdefault("PGUSER", "postgres")
ENV.setdefault("PGPASSWORD", "postgres")
ENV.setdefault("PGDATABASE", "hvac_learning")
ENV.setdefault("PGCLIENTENCODING", "UTF8")


def grids_only(stdout: str) -> str:
    """Keep result grids. Drop psql command tags and the blank lines they leave."""
    kept = [line for line in stdout.replace("\r\n", "\n").split("\n") if not COMMAND_TAG.match(line)]
    text = "\n".join(kept).strip()
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text + "\n"


def run(cmd: list[str], cwd: Path) -> subprocess.CompletedProcess[str]:
    return subprocess.run(
        cmd,
        cwd=cwd,
        env=ENV,
        text=True,
        capture_output=True,
    )


def days() -> list[Path]:
    found = sorted(path for path in ROOT.glob("day[0-9][0-9][0-9]") if path.is_dir())
    return found


def execute(day: Path) -> tuple[dict[str, str], list[str]]:
    outputs: dict[str, str] = {}
    failures: list[str] = []
    jobs = [
        ("lesson.sql", ["psql", "-v", "ON_ERROR_STOP=1", "-X", "-f", "lesson.sql"]),
        ("answer.sql", ["psql", "-v", "ON_ERROR_STOP=1", "-X", "-f", "answer.sql"]),
        ("lesson.py", [str(PYTHON), "lesson.py"]),
        ("answer.py", [str(PYTHON), "answer.py"]),
    ]
    if int(day.name[3:]) in PYTHON_FIRST:
        jobs.sort(key=lambda job: job[0] != "lesson.py")
    for name, cmd in jobs:
        path = day / name
        if not path.exists():
            continue
        result = run(cmd, day)
        stamp = OUT / day.name
        stamp.mkdir(parents=True, exist_ok=True)
        (stamp / f"{name}.out").write_text(result.stdout, encoding="utf-8")
        (stamp / f"{name}.err").write_text(result.stderr, encoding="utf-8")
        if result.returncode != 0:
            failures.append(f"{day.name}/{name}")
            print(f"FAIL {day.name}/{name}", file=sys.stderr)
            err = (result.stderr or result.stdout)[-2000:]
            print(err, file=sys.stderr)
            continue
        raw = result.stdout.replace("\r\n", "\n")
        outputs[name] = grids_only(raw) if name.endswith(".sql") else raw.rstrip() + "\n"
        print(f"ok   {day.name}/{name}")
    return outputs, failures


def fill(day: Path, outputs: dict[str, str]) -> None:
    readme = day / "README.md"
    text = readme.read_text(encoding="utf-8")
    for name, output in outputs.items():
        marker = f"@@EXPECTED:{name}@@"
        if marker not in text:
            print(f"missing marker {marker} in {day.name}")
            continue
        text = text.replace(marker, output.rstrip("\n"))
    readme.write_text(text, encoding="utf-8")


def squeeze(text: str) -> str:
    """Compare what a reader sees: trailing blanks and the first line's indent do not count."""
    return "\n".join(line.rstrip() for line in text.strip().split("\n"))


def check(day: Path, outputs: dict[str, str]) -> list[str]:
    page = squeeze((day / "README.md").read_text(encoding="utf-8"))
    wrong = [f"{day.name}: the page shows another version of {path.name}"
             for path in sorted([*day.glob("*.sql"), *day.glob("*.py")])
             if squeeze(path.read_text(encoding="utf-8")) not in page]
    if int(day.name[3:]) not in BUILD_DEPENDENT:
        wrong += [f"{day.name}: the output of {name} is not what the page shows"
                  for name, output in outputs.items() if squeeze(output) not in page]
    return wrong


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--fill", action="store_true")
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--only", help="day number, for example 16")
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    chosen = days()
    if args.only:
        folder = ROOT / f"day{int(args.only):03d}"
        chosen = [folder]
    if not chosen:
        raise SystemExit("no day folders")
    failures: list[str] = []
    ready = False
    for day in chosen:
        if int(day.name[3:]) >= OPENFDD_FROM and not ready:
            setup = run([str(PYTHON), "python/setup_openfdd.py"], ROOT)
            if setup.returncode != 0:
                raise SystemExit("python/setup_openfdd.py failed:\n" + setup.stderr[-2000:])
            ready = True
        outputs, failed = execute(day)
        failures.extend(failed)
        if args.fill and not failed:
            fill(day, outputs)
        if args.check:
            for problem in check(day, outputs):
                print("DIFF " + problem, file=sys.stderr)
                failures.append(problem)
    if failures:
        print("FAILED: " + ", ".join(failures), file=sys.stderr)
        raise SystemExit(1)


if __name__ == "__main__":
    main()
