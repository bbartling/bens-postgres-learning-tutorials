# Day 82 — Change a live table without stopping the site

**Module 16 of 16 · Looking after the database**  
**Time:** about 50 minutes

[Course home](../README.md) · [← Day 81](../day081/README.md) · [Day 83 →](../day083/README.md)

## Plain English

Sooner or later you must change a table that is in use: a new column, a new rule about its values, a new index. The change itself is easy. The lock is the problem.

`ALTER TABLE` needs the table for itself, even if only for a millisecond. If a long report is reading, your `ALTER` waits, **and everybody who comes after you waits behind it**. One harmless command has stopped the site. The cure is a timeout, so you give up instead of forming a queue:

```sql
SET lock_timeout = '2s';
```

PostgreSQL has one great gift here: **changes to tables can be rolled back**. Put all steps in one transaction. If step 3 fails, steps 1 and 2 never happened. Few databases can do that.

The habits:

* Adding a column with a constant default is instant, also on a billion rows.
* A new `CHECK` or foreign key reads the whole table. Do it in two steps: `NOT VALID` first (only new rows are checked, instant), `VALIDATE CONSTRAINT` later (reads, but blocks nobody).
* `CREATE INDEX` blocks writing. `CREATE INDEX CONCURRENTLY` does not. It cannot run in a transaction, and if it fails it leaves an invalid index that you must drop.
* Write each change as a numbered file, and write in the database which file ran last. A change nobody can repeat is a change nobody can test.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SET lock_timeout = '2s';
DROP TABLE IF EXISTS lab.live_point;
CREATE TABLE lab.live_point AS SELECT point_id, unit FROM hvac.points;

SELECT '1. Three steps in one transaction, and the third is a mistake' AS section;

DO $$
BEGIN
    ALTER TABLE lab.live_point ADD COLUMN si_scale double precision NOT NULL DEFAULT 1;
    UPDATE lab.live_point SET si_scale = 5 / 9.0 WHERE unit = '°F';
    ALTER TABLE lab.live_point ADD CONSTRAINT scale_is_one CHECK (si_scale = 1);   -- wrong on purpose
EXCEPTION WHEN check_violation THEN
    NULL;   -- the block is undone as a whole
END $$;

SELECT count(*) AS columns_after_the_failure
FROM information_schema.columns
WHERE table_schema = 'lab' AND table_name = 'live_point';

SELECT '2. The right way: column, data, rule for new rows, then check the old ones' AS section;

BEGIN;
ALTER TABLE lab.live_point ADD COLUMN si_scale double precision NOT NULL DEFAULT 1;
UPDATE lab.live_point SET si_scale = 5 / 9.0 WHERE unit = '°F';
ALTER TABLE lab.live_point ADD CONSTRAINT scale_is_positive CHECK (si_scale > 0) NOT VALID;
COMMIT;

SELECT conname, convalidated FROM pg_constraint WHERE conname = 'scale_is_positive';

ALTER TABLE lab.live_point VALIDATE CONSTRAINT scale_is_positive;

SELECT conname, convalidated FROM pg_constraint WHERE conname = 'scale_is_positive';
```

## Expected results

From `lesson.sql`:

```text
section                            
---------------------------------------------------------------
 1. Three steps in one transaction, and the third is a mistake
(1 row)

 columns_after_the_failure 
---------------------------
                         2
(1 row)

                                  section                                   
----------------------------------------------------------------------------
 2. The right way: column, data, rule for new rows, then check the old ones
(1 row)

      conname      | convalidated 
-------------------+--------------
 scale_is_positive | f
(1 row)

      conname      | convalidated 
-------------------+--------------
 scale_is_positive | t
(1 row)
```

## In Open-FDD

`core.sql` is written so it can run twice: `CREATE TABLE IF NOT EXISTS`, and a version number in `fdd.schema_meta`. Look for that number before an upgrade: `SELECT core_version FROM fdd.schema_meta`. If a release note says "no database step", it means this number does not change.

## Exercise

Which version of the Open-FDD schema is installed next to the campus? Return `core_version`.

## Answer key

<details>
<summary>Answer key</summary>

Write it in the site's notes. The first question in every support call is "which version?"

```sql
SET client_min_messages TO WARNING;

SELECT core_version
FROM fdd.schema_meta;
```

```text
core_version 
--------------
            5
(1 row)
```

</details>

[Course home](../README.md) · [← Day 81](../day081/README.md) · [Day 83 →](../day083/README.md)
