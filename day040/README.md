# Day 40 — Load an API-shaped payload

**Module 8 of 12 · Python integration**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 39](../day039/README.md) · [Day 41 →](../day041/README.md)

## Plain English

A history API is usually JSON over HTTP: a list of samples, each with a point name, a timestamp, and a value. This lesson serves `datasets/api_sample.json` on your own machine at `127.0.0.1` port 8765, fetches it, and lands it in `lab.api_samples`. Nothing leaves the laptop. The file is synthetic.

Land vendor data in a staging table. Do not insert it straight into the historian on the first try. Staging lets you count rows, reject duplicates, and look at one bad timestamp before it is mixed into a year of trends.

`ON CONFLICT DO NOTHING` is the duplicate rule. The script inserts the payload twice. The primary key is `(point_id, ts)`, so the second insert does not double the table. That is the difference between a reload and a mess.

The SQL script below inserts the same six rows by hand, for a pgAdmin-only pass. The Python script is the one that actually does the HTTP GET.

## Step by step in pgAdmin

1. Open pgAdmin 4 and connect to the local server.
2. Right-click the database `hvac_learning` and choose **Query Tool**.
3. Paste the script below, or use **File, Open** on `lesson.sql` in this folder.
4. Press **F5**.
5. Read the result grids from top to bottom. A grid whose only column is `section` is a heading for the next grid.

## SQL

The script is [`lesson.sql`](lesson.sql). It is copied here so you can read it without leaving this page.

```sql
SET client_min_messages TO WARNING;

CREATE SCHEMA IF NOT EXISTS lab;

DROP TABLE IF EXISTS lab.api_samples;

CREATE TABLE lab.api_samples (
    point_id TEXT NOT NULL,
    ts TIMESTAMP NOT NULL,
    value NUMERIC(8, 2) NOT NULL,
    PRIMARY KEY (point_id, ts)
);

INSERT INTO lab.api_samples (point_id, ts, value)
VALUES
    ('AHU-1.SAT', '2024-01-28 22:00:00', 69.40),
    ('AHU-1.SAT', '2024-01-28 22:15:00', 69.10),
    ('AHU-2.SAT', '2024-01-28 22:00:00', 68.80),
    ('AHU-2.FAN', '2024-01-28 22:00:00', 0),
    ('VAV-A3.ZT', '2024-01-28 22:00:00', 73.20),
    ('SITE.OAT', '2024-01-28 22:00:00', 27.50);

SELECT '1. Staged samples' AS section;

SELECT point_id, ts, value
FROM lab.api_samples
ORDER BY point_id, ts;

SELECT '2. A second insert of one row does not add a row' AS section;

INSERT INTO lab.api_samples (point_id, ts, value)
VALUES ('SITE.OAT', '2024-01-28 22:00:00', 27.50)
ON CONFLICT (point_id, ts) DO NOTHING;

SELECT count(*) AS rows_after_reload FROM lab.api_samples;
```

## Python

From the repository root, with the virtual environment active, run `py day040\\lesson.py`. On macOS or Linux, run `python day040/lesson.py`.

```python
"""Lesson script. Run from anywhere. The path below finds the repository root."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import threading
import urllib.request

from db import connect
from text_table import print_table

PORT = 8765


class Handler(BaseHTTPRequestHandler):
    payload = b""

    def do_GET(self):
        body = Handler.payload
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        return


def main() -> None:
    Handler.payload = (ROOT / "datasets" / "api_sample.json").read_bytes()
    server = ThreadingHTTPServer(("127.0.0.1", PORT), Handler)
    thread = threading.Thread(target=server.serve_forever, daemon=True)
    thread.start()
    try:
        with urllib.request.urlopen(f"http://127.0.0.1:{PORT}/history", timeout=5) as response:
            payload = json.load(response)
    finally:
        server.shutdown()
        server.server_close()

    samples = payload["samples"]
    print(f"source {payload['source']}")
    print(f"fetched {len(samples)}")
    with connect() as conn:
        with conn.cursor() as cur:
            cur.execute("CREATE SCHEMA IF NOT EXISTS lab")
            cur.execute("DROP TABLE IF EXISTS lab.api_samples")
            cur.execute(
                """
                CREATE TABLE lab.api_samples (
                    point_id TEXT NOT NULL,
                    ts TIMESTAMP NOT NULL,
                    value NUMERIC(8, 2) NOT NULL,
                    PRIMARY KEY (point_id, ts)
                )
                """
            )
            for sample in samples:
                cur.execute(
                    """
                    INSERT INTO lab.api_samples (point_id, ts, value)
                    VALUES (%s, %s, %s)
                    ON CONFLICT (point_id, ts) DO UPDATE SET value = EXCLUDED.value
                    """,
                    (sample["point_id"], sample["ts"], sample["value"]),
                )
            # A second load must not double the rows.
            for sample in samples:
                cur.execute(
                    """
                    INSERT INTO lab.api_samples (point_id, ts, value)
                    VALUES (%s, %s, %s)
                    ON CONFLICT (point_id, ts) DO NOTHING
                    """,
                    (sample["point_id"], sample["ts"], sample["value"]),
                )
            cur.execute(
                """
                SELECT point_id, ts::text, value
                FROM lab.api_samples
                ORDER BY point_id, ts
                """
            )
            print_table(["point_id", "ts", "value"], cur.fetchall())
        conn.commit()


if __name__ == "__main__":
    main()
```

## Expected results

These are the Data Output grids from this course's run against the sample campus. pgAdmin puts `CREATE TABLE` and other command tags in the Messages tab, so those tags are not repeated here. Row values should match. A `version()` string or an `EXPLAIN` cost can differ on another PostgreSQL build.

```text
section      
-------------------
 1. Staged samples
(1 row)

 point_id  |         ts          | value 
-----------+---------------------+-------
 AHU-1.SAT | 2024-01-28 22:00:00 | 69.40
 AHU-1.SAT | 2024-01-28 22:15:00 | 69.10
 AHU-2.FAN | 2024-01-28 22:00:00 |  0.00
 AHU-2.SAT | 2024-01-28 22:00:00 | 68.80
 SITE.OAT  | 2024-01-28 22:00:00 | 27.50
 VAV-A3.ZT | 2024-01-28 22:00:00 | 73.20
(6 rows)

                     section                      
--------------------------------------------------
 2. A second insert of one row does not add a row
(1 row)

 rows_after_reload 
-------------------
                 6
(1 row)
```

```text
source example-campus-teaching-api
fetched 6
point_id  | ts                  | value
----------+---------------------+------
AHU-1.SAT | 2024-01-28 22:00:00 | 69.40
AHU-1.SAT | 2024-01-28 22:15:00 | 69.10
AHU-2.FAN | 2024-01-28 22:00:00 | 0.00 
AHU-2.SAT | 2024-01-28 22:00:00 | 68.80
SITE.OAT  | 2024-01-28 22:00:00 | 27.50
VAV-A3.ZT | 2024-01-28 22:00:00 | 73.20
(6 rows)
```

## Exercise

From Python, read the payload file and print how many samples it has and which point ids appear, sorted. You do not need the HTTP server for the count.

## Answer key

<details>
<summary>Answer key</summary>

Six samples, five point ids. AHU-1.SAT appears twice, at two timestamps.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS samples
FROM (
    VALUES
        ('AHU-1.SAT'),
        ('AHU-1.SAT'),
        ('AHU-2.SAT'),
        ('AHU-2.FAN'),
        ('VAV-A3.ZT'),
        ('SITE.OAT')
) AS payload(point_id);
```

```text
samples 
---------
       6
(1 row)
```

```python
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
```

```text
samples 6
points AHU-1.SAT,AHU-2.FAN,AHU-2.SAT,SITE.OAT,VAV-A3.ZT
```

</details>

[Course home](../README.md) · [← Day 39](../day039/README.md) · [Day 41 →](../day041/README.md)
