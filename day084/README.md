# Day 84 — The weekly check, and the bad day

**Module 16 of 16 · Looking after the database**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 83](../day083/README.md)

## Plain English

You now know enough to look after a fault detection database. What is left is a routine, so it does not depend on your memory.

[The runbook](../runbook/README.md) has it on one page: what to do every week, every month and before an upgrade, and what to do when something is wrong. The weekly part is one script, [`runbook/health_check.sql`](../runbook/health_check.sql). It changes nothing. Each row says `ok` or `LOOK`, and the detail says which lesson explains it.

Read today's output carefully. One row says `LOOK`: the newest reading is old. Of course it is, the campus stops in January 2024. On a real site this is the most valuable line of all. The rules run, the dashboard is green, and no data has arrived for three days. Check the data before you trust the verdicts.

A `LOOK` is a question, not an alarm. Find out why, and then either fix it or write down why it is fine.

This is the end of the course. The best next step is a real database: install Open-FDD on a test site, point the health check at it, and work through what it says.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
-- Weekly health check of a fault detection database. It only reads.
-- Run it as a role that may see all activity: a superuser, or a member of pg_monitor.
-- Limits: change the numbers in the CASE lines to what is normal on your site.

SET client_min_messages TO WARNING;

WITH checks(place, check_name, is_ok, detail) AS (
    SELECT 1, 'newest reading', max(ts) > now() - INTERVAL '2 hours',
           'a reading in the last 2 hours? (Day 68)'
    FROM fdd.sample
    UNION ALL
    SELECT 2, 'readings from the future', coalesce(max(ts) <= now() + INTERVAL '10 minutes', true),
           'a clock or a time zone is wrong (Day 67)'
    FROM fdd.sample
    UNION ALL
    SELECT 3, 'connections in use', count(*) < 0.8 * current_setting('max_connections')::int,
           'less than 80 percent of max_connections (Day 81)'
    FROM pg_stat_activity
    UNION ALL
    SELECT 4, 'forgotten transactions', count(*) = 0,
           'idle in transaction for over 5 minutes (Day 76)'
    FROM pg_stat_activity
    WHERE state LIKE 'idle in transaction%' AND state_change < now() - INTERVAL '5 minutes'
    UNION ALL
    SELECT 5, 'waiting for a lock', count(*) = 0,
           'somebody is in the way (Day 76)'
    FROM pg_stat_activity
    WHERE wait_event_type = 'Lock'
    UNION ALL
    SELECT 6, 'dead rows', count(*) = 0,
           'a large table with over 20 percent dead rows (Day 78)'
    FROM pg_stat_user_tables
    WHERE n_dead_tup > 100000 AND n_dead_tup > 0.2 * n_live_tup
    UNION ALL
    SELECT 7, 'broken indexes', count(*) = 0,
           'an index build failed: drop it and build it again (Day 82)'
    FROM pg_index
    WHERE NOT indisvalid
    UNION ALL
    SELECT 8, 'transaction id age', max(age(datfrozenxid)) < 1000000000,
           'over 1 billion: autovacuum cannot keep up, act this week (Day 78)'
    FROM pg_database
    UNION ALL
    SELECT 9, 'settings waiting for a restart', count(*) = 0,
           'a change that is not active yet (Day 81)'
    FROM pg_settings
    WHERE pending_restart
)
SELECT check_name,
       CASE WHEN is_ok THEN 'ok' ELSE 'LOOK' END AS status,
       detail
FROM checks
ORDER BY place;
```

## Expected results

From `lesson.sql`:

```text
check_name           | status |                              detail                               
--------------------------------+--------+-------------------------------------------------------------------
 newest reading                 | LOOK   | a reading in the last 2 hours? (Day 68)
 readings from the future       | ok     | a clock or a time zone is wrong (Day 67)
 connections in use             | ok     | less than 80 percent of max_connections (Day 81)
 forgotten transactions         | ok     | idle in transaction for over 5 minutes (Day 76)
 waiting for a lock             | ok     | somebody is in the way (Day 76)
 dead rows                      | ok     | a large table with over 20 percent dead rows (Day 78)
 broken indexes                 | ok     | an index build failed: drop it and build it again (Day 82)
 transaction id age             | ok     | over 1 billion: autovacuum cannot keep up, act this week (Day 78)
 settings waiting for a restart | ok     | a change that is not active yet (Day 81)
(9 rows)
```

## In Open-FDD

Copy `runbook/` to where you keep a site's notes. Change the limits at the top of the script to what is normal there. A check that cries every week will be ignored in the week it matters.

## Exercise

Write your own check in the same style: is there a rule result with no covered time? Return `check_name`, `status` (`ok` or `LOOK`) and `detail`, for the site `campus`. The detail is how many there are.

## Answer key

<details>
<summary>Answer key</summary>

Three rows from Day 68: the damper rule has no position feedback to compare with. That is a mapping job, not a database problem, and now you can tell the two apart.

```sql
SET client_min_messages TO WARNING;

SELECT 'results without covered time' AS check_name,
       CASE WHEN count(*) = 0 THEN 'ok' ELSE 'LOOK' END AS status,
       count(*) || ' results could not be judged' AS detail
FROM fdd.rule_result
WHERE site_id = 'campus'
  AND coalesce(covered_hours, 0) = 0;
```

```text
check_name          | status |            detail             
------------------------------+--------+-------------------------------
 results without covered time | LOOK   | 3 results could not be judged
(1 row)
```

</details>

[Course home](../README.md) · [← Day 83](../day083/README.md)
