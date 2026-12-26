# Day 81 — The settings that matter

**Module 16 of 16 · Looking after the database**  
**Time:** about 40 minutes

[Course home](../README.md) · [← Day 80](../day080/README.md) · [Day 82 →](../day082/README.md)

## Plain English

PostgreSQL has more than 300 settings. A fault detection server needs about six. The defaults are chosen so the server starts on a tiny machine, so a larger one stays mostly unused until you change them.

| Setting | Start with | Why |
|---|---|---|
| `shared_buffers` | 25 % of RAM | PostgreSQL's own cache |
| `effective_cache_size` | 60 % of RAM | a hint for the planner, it reserves nothing |
| `work_mem` | 16 to 64 MB | memory for **each** sort or hash, in each query, on each connection |
| `maintenance_work_mem` | 256 MB to 1 GB | building indexes, `VACUUM` |
| `max_connections` | 100 or less | every connection costs memory |
| `random_page_cost` | 1.1 on SSD | the default is for spinning disks and avoids indexes |

`work_mem` is the one that brings servers down. 256 MB looks harmless. With 40 connections, each running a rule with four sorts, it is 40 GB.

Every setting has a **context** that says how it takes effect:

* `postmaster`: restart the server. Plan it.
* `sighup`: reload the configuration. Nobody notices.
* `superuser` and `user`: change it for one session, one role, or one database. The first one needs a superuser.

Change one thing at a time with `ALTER SYSTEM SET ...`. It writes to a file you can find again, unlike an edit somebody made in 2021. On TimescaleDB, the tool `timescaledb-tune` suggests a good first set.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SELECT '1. What each one needs to take effect' AS section;

SELECT name, context, unit
FROM pg_settings
WHERE name IN ('shared_buffers', 'effective_cache_size', 'work_mem', 'maintenance_work_mem',
               'max_connections', 'random_page_cost', 'log_min_duration_statement')
ORDER BY context, name;

SELECT '2. Give one session more memory for a heavy report' AS section;

SET work_mem = '64MB';
SELECT current_setting('work_mem') AS in_this_session;
RESET work_mem;

SELECT '3. Is something waiting for a restart?' AS section;

SELECT count(*) AS waiting_for_restart
FROM pg_settings
WHERE pending_restart;
```

## Expected results

From `lesson.sql`:

```text
section                
---------------------------------------
 1. What each one needs to take effect
(1 row)

            name            |  context   | unit 
----------------------------+------------+------
 max_connections            | postmaster | 
 shared_buffers             | postmaster | 8kB
 log_min_duration_statement | superuser  | ms
 effective_cache_size       | user       | 8kB
 maintenance_work_mem       | user       | kB
 random_page_cost           | user       | 
 work_mem                   | user       | kB
(7 rows)

                      section                       
----------------------------------------------------
 2. Give one session more memory for a heavy report
(1 row)

 in_this_session 
-----------------
 64MB
(1 row)

RESET
                section                 
----------------------------------------
 3. Is something waiting for a restart?
(1 row)

 waiting_for_restart 
---------------------
                   0
(1 row)
```

## In Open-FDD

If Open-FDD's rule run is slow and `EXPLAIN` shows `Sort Method: external merge  Disk`, the sort did not fit into `work_mem`. Raise it for the application's role only: `ALTER ROLE fdd_app SET work_mem = '64MB'`. The rest of the server keeps the careful default.

## Exercise

You want PostgreSQL to log every query slower than one second. Does `log_min_duration_statement` need a restart? Answer with a query that returns `name` and `needs_restart` as true or false.

## Answer key

<details>
<summary>Answer key</summary>

No restart. `ALTER SYSTEM SET log_min_duration_statement = '1s'; SELECT pg_reload_conf();` and the slow queries write themselves down.

```sql
SET client_min_messages TO WARNING;

SELECT name, context = 'postmaster' AS needs_restart
FROM pg_settings
WHERE name = 'log_min_duration_statement';
```

```text
name            | needs_restart 
----------------------------+---------------
 log_min_duration_statement | f
(1 row)
```

</details>

[Course home](../README.md) · [← Day 80](../day080/README.md) · [Day 82 →](../day082/README.md)
