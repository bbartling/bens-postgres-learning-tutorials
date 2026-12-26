"""Day 80. Dump the campus, restore it into a second database, compare, and clean up."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

import os
import re
import shutil
import subprocess

import psycopg

from db import connect, settings

COPY = "hvac_restore_test"
NUMBERS = """SELECT (SELECT count(*) FROM hvac.telemetry), (SELECT count(*) FROM hvac.points),
                    (SELECT max(ts) FROM hvac.telemetry), (SELECT round(sum(value), 2) FROM hvac.telemetry)"""


def tool(name: str, *args: str, may_warn: bool = False) -> None:
    if shutil.which(name) is None:
        raise SystemExit(f"{name} is not on PATH. It comes with the PostgreSQL command line tools.")
    cfg = settings()
    env = {**os.environ, "PGHOST": cfg["host"], "PGPORT": cfg["port"], "PGUSER": cfg["user"], "PGPASSWORD": cfg["password"]}
    subprocess.run([name, *args], check=not may_warn, env=env, stderr=subprocess.DEVNULL if may_warn else None)


def tools_are_newer(server_version: int) -> bool:
    """pg_dump 17 writes settings that a version 16 server does not know. pg_restore then complains, and goes on."""
    said = subprocess.run(["pg_dump", "--version"], capture_output=True, text=True, check=True).stdout
    return int(re.search(r"(\d+)", said).group(1)) > server_version // 10000


def main() -> None:
    dump = ROOT / "build" / "campus.dump"
    dump.parent.mkdir(exist_ok=True)
    source = settings()["dbname"]
    with connect() as conn:
        conn.autocommit = True
        before = conn.execute(NUMBERS).fetchone()
        conn.execute(f"DROP DATABASE IF EXISTS {COPY}")
        conn.execute(f"CREATE DATABASE {COPY} TEMPLATE template0")
        try:
            tool("pg_dump", "-Fc", "-n", "hvac", "-d", source, "-f", str(dump))
            print("dump written:", dump.name)
            if tools_are_newer(conn.info.server_version):
                tool("pg_restore", "-d", COPY, str(dump), may_warn=True)     # the comparison below is the judge
            else:
                tool("pg_restore", "--exit-on-error", "-d", COPY, str(dump))
            with psycopg.connect(**{**settings(), "dbname": COPY}) as copy:
                after = copy.execute(NUMBERS).fetchone()
            print("readings before and after:", before[0], after[0])
            print("everything equal:", before == after)
        finally:
            conn.execute(f"DROP DATABASE IF EXISTS {COPY}")
            dump.unlink(missing_ok=True)


if __name__ == "__main__":
    main()
