# Day 80 — Back up, and prove that it restores

**Module 16 of 16 · Looking after the database**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 79](../day079/README.md) · [Day 81 →](../day081/README.md)

## Plain English

A backup you have never restored is a hope. This lesson makes one, restores it into a second database, and compares the two. Do the same on every site, on a calendar.

`pg_dump` writes one database to one file while everybody keeps working. The file is a consistent picture of the moment it started. Use the custom format (`-Fc`): it is compressed, and `pg_restore` can take single tables out of it.

```bash
pg_dump    -Fc -d hvac_learning -f campus.dump
createdb   restore_test
pg_restore -d restore_test campus.dump
```

What it does **not** contain: roles and passwords. Those belong to the server, not to the database. Save them with `pg_dumpall --globals-only`.

Ask two questions for every site and write down the answers. **How much may we lose?** With one dump per night, up to a day. **How long may it be down?** Restoring 100 GB takes hours, not minutes. If the answers are "minutes" and "minutes", you need continuous archiving (a base backup plus the write-ahead log, which can return to any second) or a hosted service that does it for you.

Four rules from other people's bad days:

* A backup on the same disk is not a backup.
* TimescaleDB: restore into the **same extension version**, and call `timescaledb_pre_restore()` before and `timescaledb_post_restore()` after.
* Use tools of the same major version as the server. `pg_dump` 17 on a version 16 server writes a setting the old server does not know, and the restore complains.
* Compare numbers after the restore, not "no error".

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SELECT '1. What a restore must bring back: the numbers to compare' AS section;

SELECT (SELECT count(*) FROM hvac.telemetry) AS readings,
       (SELECT count(*) FROM hvac.points) AS points,
       (SELECT max(ts) FROM hvac.telemetry) AS newest,
       (SELECT round(sum(value), 2) FROM hvac.telemetry) AS checksum;
```

## Python

From the repository root, with the virtual environment active: `python day080/lesson.py`.

```python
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
```

## Expected results

From `lesson.sql`:

```text
section                          
-----------------------------------------------------------
 1. What a restore must bring back: the numbers to compare
(1 row)

 readings | points |       newest        |  checksum  
----------+--------+---------------------+------------
   122952 |     61 | 2024-01-28 23:45:00 | 5352852.34
(1 row)
```

From `lesson.py`:

```text
dump written: campus.dump
readings before and after: 122952 122952
everything equal: True
```

## In Open-FDD

Back up before every upgrade, also when the release notes say nothing changes in the database. Tuning (`fdd.rule_config`) and results are small and cannot be downloaded again. If the readings are too large for a nightly dump, dump those two tables every night anyway: `pg_dump -Fc -t fdd.rule_config -t fdd.rule_result`.

## Exercise

A site makes a dump every night at 01:00. The disk dies at 16:30. How many hours of data are lost? Let PostgreSQL subtract the two times. Name the column `hours_lost`.

## Answer key

<details>
<summary>Answer key</summary>

15.5 hours. Say that number out loud to the owner before it happens, and let the owner decide if it is acceptable.

```sql
SET client_min_messages TO WARNING;

SELECT round(extract(epoch FROM TIME '16:30' - TIME '01:00') / 3600, 1) AS hours_lost;
```

```text
hours_lost 
------------
       15.5
(1 row)
```

</details>

[Course home](../README.md) · [← Day 79](../day079/README.md) · [Day 81 →](../day081/README.md)
