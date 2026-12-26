# Day 76 — Who is connected, and who is waiting

**Module 16 of 16 · Looking after the database**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 75](../day075/README.md) · [Day 77 →](../day077/README.md)

## Plain English

"The database hangs" is almost never the database. Somebody is holding a lock, and somebody else is waiting for it.

PostgreSQL shows you everything in one view: `pg_stat_activity`, one row per connection. Look at three columns. `state` says what it is doing. `wait_event_type = 'Lock'` says it is waiting for someone. And `state = 'idle in transaction'` is the one to fear: a program opened a transaction, changed something, and went to lunch. Its locks stay.

Readers do not block writers, and writers do not block readers. PostgreSQL keeps the old version of a row until nobody needs it. Two writers of the **same row** do block each other, and so does almost any `ALTER TABLE`.

When something hangs:

1. `pg_blocking_pids(pid)` tells you who is in the way.
2. Look at what that connection is and who owns it, before you touch it.
3. `pg_cancel_backend(pid)` stops its query. Polite.
4. `pg_terminate_backend(pid)` closes its connection. Its open transaction is rolled back.

Never kill the operating system process of a PostgreSQL connection. The server cannot know what it left half done, so it restarts every connection.

The Python script plays both people: one connection updates a row and does not commit, a second one wants the same row.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SELECT '1. Your own connection, the way an administrator sees it' AS section;

SELECT state, count(*) AS connections
FROM pg_stat_activity
WHERE datname = current_database() AND pid = pg_backend_pid()
GROUP BY state;

SELECT '2. The two timeouts that save a night' AS section;

SELECT name, setting AS now_ms, short_desc
FROM pg_settings
WHERE name IN ('idle_in_transaction_session_timeout', 'lock_timeout')
ORDER BY name;
```

## Python

From the repository root, with the virtual environment active: `python day076/lesson.py`.

```python
"""Day 76. One connection forgets to commit. A second one waits. Find the first one and free the second."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

import threading
import time

from db import connect


def main() -> None:
    with connect() as admin:
        admin.autocommit = True
        admin.execute("DROP TABLE IF EXISTS lab.setting")
        admin.execute("CREATE TABLE lab.setting (name text PRIMARY KEY, value numeric)")
        admin.execute("INSERT INTO lab.setting VALUES ('band', 3)")

        forgetful, waiting = connect(), connect()
        forgetful.execute("UPDATE lab.setting SET value = 5 WHERE name = 'band'")    # and no commit

        def second_writer() -> None:
            waiting.execute("UPDATE lab.setting SET value = 4 WHERE name = 'band'")
            waiting.commit()

        thread = threading.Thread(target=second_writer)
        thread.start()
        look = """SELECT a.wait_event_type, b.pid, b.state
                  FROM pg_stat_activity AS a
                  CROSS JOIN LATERAL unnest(pg_blocking_pids(a.pid)) AS p(pid)
                  JOIN pg_stat_activity AS b ON b.pid = p.pid
                  WHERE a.pid = %s"""
        row = None
        while row is None:
            time.sleep(0.1)
            row = admin.execute(look, (waiting.info.backend_pid,)).fetchone()
        print("the second writer waits for a:", row[0])
        print("the one in the way is:", row[2])
        print("it is the forgetful one:", row[1] == forgetful.info.backend_pid)

        print("a reader is not blocked, and sees:", admin.execute("SELECT value FROM lab.setting").fetchone()[0])

        admin.execute("SELECT pg_terminate_backend(%s)", (row[1],))
        thread.join()
        print("after ending it, the value is:", admin.execute("SELECT value FROM lab.setting").fetchone()[0])
        waiting.close()


if __name__ == "__main__":
    main()
```

## Expected results

From `lesson.sql`:

```text
section                          
----------------------------------------------------------
 1. Your own connection, the way an administrator sees it
(1 row)

 state  | connections 
--------+-------------
 active |           1
(1 row)

                section                
---------------------------------------
 2. The two timeouts that save a night
(1 row)

                name                 | now_ms |                                 short_desc                                 
-------------------------------------+--------+----------------------------------------------------------------------------
 idle_in_transaction_session_timeout | 0      | Sets the maximum allowed idle time between queries, when in a transaction.
 lock_timeout                        | 0      | Sets the maximum allowed duration of any wait for a lock.
(2 rows)
```

From `lesson.py`:

```text
the second writer waits for a: Lock
the one in the way is: idle in transaction
it is the forgetful one: True
a reader is not blocked, and sees: 3
after ending it, the value is: 4
```

## In Open-FDD

Set `idle_in_transaction_session_timeout` for the application role, for example `ALTER ROLE fdd_app SET idle_in_transaction_session_timeout = '60s'`. A rule run that crashes halfway then cannot hold its locks all night.

## Exercise

Write the query you will want at 2 a.m.: every connection to this database that is waiting for a lock. Return one number named `waiting`. It should be 0 now.

## Answer key

<details>
<summary>Answer key</summary>

Zero is the healthy answer. Save the query. You will not feel like writing it at 2 a.m.

```sql
SET client_min_messages TO WARNING;

SELECT count(*) AS waiting
FROM pg_stat_activity
WHERE datname = current_database()
  AND wait_event_type = 'Lock';
```

```text
waiting 
---------
       0
(1 row)
```

</details>

[Course home](../README.md) · [← Day 75](../day075/README.md) · [Day 77 →](../day077/README.md)
