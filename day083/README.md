# Day 83 — Keep it safe

**Module 16 of 16 · Looking after the database**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 82](../day082/README.md) · [Day 84 →](../day084/README.md)

## Plain English

A building's trend data tells when people come and go, and it belongs to a client. Treat it like that.

**The network.** Port 5432 never faces the internet. Automated scans find an open one within hours. Let the application talk to the database on a private network, and reach it yourself through a VPN or an SSH tunnel.

**The door.** The file `pg_hba.conf` says who may come from where, and how they prove it. Rules are read from top to bottom, and the first match wins. The word to look for is `trust`: it means no password. The method you want is `scram-sha-256`.

**The keys.** One login per program and per person, so you can take one away. Passwords live in the environment or a secret store, never in the code. A password that was once committed to Git is public, also after you delete it. Change it.

**The text box.** SQL injection is the oldest trick and still the most common. If a program builds a query by gluing in what the user typed, the user can type SQL. The cure is not cleaning the text. The cure is to never glue: send the query and the value separately. In psycopg that is `%s` and a second argument.

The Python script shows both ways, with a name typed by somebody who is not your friend.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SELECT '1. Superusers: the shorter this list, the better' AS section;

SELECT count(*) >= 1 AS at_least_one,
       count(*) FILTER (WHERE rolname LIKE 'fdd%' OR rolname LIKE '%app%') AS applications_that_are_superusers
FROM pg_roles
WHERE rolsuper;

SELECT '2. How new passwords are stored' AS section;

SELECT current_setting('password_encryption') AS method;
```

## Python

From the repository root, with the virtual environment active: `python day083/lesson.py`.

```python
"""Day 83. The same search, once with glued text and once with a parameter."""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "python"))

from db import connect

TYPED = "nothing' OR 'a' = 'a"    # what somebody typed into the search box


def main() -> None:
    with connect() as conn:
        glued = f"SELECT count(*) FROM hvac.points WHERE point_id = '{TYPED}'"
        print("glued into the query, points shown:", conn.execute(glued).fetchone()[0])

        safe = "SELECT count(*) FROM hvac.points WHERE point_id = %s"
        print("sent as a parameter, points shown: ", conn.execute(safe, (TYPED,)).fetchone()[0])


if __name__ == "__main__":
    main()
```

## Expected results

From `lesson.sql`:

```text
section                      
--------------------------------------------------
 1. Superusers: the shorter this list, the better
(1 row)

 at_least_one | applications_that_are_superusers 
--------------+----------------------------------
 t            |                                0
(1 row)

             section             
---------------------------------
 2. How new passwords are stored
(1 row)

    method     
---------------
 scram-sha-256
(1 row)
```

From `lesson.py`:

```text
glued into the query, points shown: 61
sent as a parameter, points shown:  0
```

## In Open-FDD

Two questions to ask about any fault detection product, including your own: does each screen and each API route ask who you are, and does the database login behind it have only the rights it needs? The first one keeps strangers out. The second one limits the damage when the first one fails.

## Exercise

Does anybody except a superuser have rights on the campus readings? List the grantees of `hvac.telemetry` that are not `postgres`. Use `information_schema.role_table_grants`. Return one number named `others`.

## Answer key

<details>
<summary>Answer key</summary>

Zero on a fresh course database. On a real site this list should be short, and you should know every name on it.

```sql
SET client_min_messages TO WARNING;

SELECT count(DISTINCT grantee) AS others
FROM information_schema.role_table_grants
WHERE table_schema = 'hvac'
  AND table_name = 'telemetry'
  AND grantee <> 'postgres';
```

```text
others 
--------
      0
(1 row)
```

</details>

[Course home](../README.md) · [← Day 82](../day082/README.md) · [Day 84 →](../day084/README.md)
