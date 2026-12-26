# Day 69 — Read the results like an operator

**Module 14 of 16 · Inside Open-FDD's database**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 68](../day068/README.md) · [Day 70 →](../day070/README.md)

## Plain English

`fdd.rule_result` grows by one row per rule, per unit, per run. Nobody wants to read that. People ask three questions, and each has a standard query.

**What is the state now?** You want the newest row per rule and unit. In pandas that is `sort_values("created_at").groupby([...]).tail(1)`. In PostgreSQL it is `DISTINCT ON`: keep the first row of each group, in the order you give. It is not standard SQL, and it is worth learning anyway.

**What can we not tell?** Read the INCONCLUSIVE rows. They are not good news and not bad news. They are missing points and dead sensors.

**Did a run happen twice?** The table can hold two rows for the same hour, on purpose. `rule_hash` is part of the key. When a rule changes in an upgrade, its hash changes, and a re-run adds a row beside the old one. A report that sums all rows then counts hours twice. The newest-row query protects you.

Storing uses `INSERT ... ON CONFLICT ... DO UPDATE`, called an upsert. Same key: replace. New key: add. That is what makes a run safe to repeat after a crash.

The script uses its own site, `demo`, so it does not touch your results from Day 68.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SET TIME ZONE 'UTC';
DELETE FROM fdd.rule_result WHERE site_id = 'demo';

INSERT INTO fdd.rule_result (site_id, equipment_id, rule_id, window_start, window_end, rule_hash, status, fault_hours, covered_hours, created_at)
VALUES ('demo', 'AHU-1', 'AHU-SATDEV', '2024-01-18', '2024-01-19', 'v1', 'FAULT', 8, 24, '2024-01-19 00:05'),
       ('demo', 'AHU-1', 'AHU-SATDEV', '2024-01-18', '2024-01-19', 'v2', 'FAULT', 7.5, 24, '2024-01-20 09:00'),
       ('demo', 'AHU-1', 'AHU-SIMUL',  '2024-01-18', '2024-01-19', 'v1', 'PASS', 0, 24, '2024-01-19 00:05'),
       ('demo', 'AHU-2', 'AHU-SATDEV', '2024-01-18', '2024-01-19', 'v1', 'INCONCLUSIVE', NULL, 0, '2024-01-19 00:05');

SELECT '1. Summing everything counts the re-run twice' AS section;

SELECT equipment_id, sum(fault_hours) AS wrong_hours
FROM fdd.rule_result
WHERE site_id = 'demo' AND rule_id = 'AHU-SATDEV'
GROUP BY equipment_id
ORDER BY equipment_id;

SELECT '2. The newest row per unit and rule' AS section;

SELECT DISTINCT ON (equipment_id, rule_id)
       equipment_id, rule_id, status, fault_hours, covered_hours, rule_hash
FROM fdd.rule_result
WHERE site_id = 'demo'
ORDER BY equipment_id, rule_id, created_at DESC;

SELECT '3. Run the same hour again: the row is replaced, not doubled' AS section;

INSERT INTO fdd.rule_result (site_id, equipment_id, rule_id, window_start, window_end, rule_hash, status, fault_hours, covered_hours)
VALUES ('demo', 'AHU-1', 'AHU-SIMUL', '2024-01-18', '2024-01-19', 'v1', 'FAULT', 1, 24)
ON CONFLICT (site_id, equipment_id, rule_id, subject_key, window_start, window_end, rule_hash, config_hash)
DO UPDATE SET status = excluded.status, fault_hours = excluded.fault_hours, covered_hours = excluded.covered_hours
RETURNING rule_id, status, fault_hours;

SELECT count(*) AS rows_for_that_rule
FROM fdd.rule_result
WHERE site_id = 'demo' AND rule_id = 'AHU-SIMUL';

DELETE FROM fdd.rule_result WHERE site_id = 'demo';
```

## Expected results

From `lesson.sql`:

```text
section                    
-----------------------------------------------
 1. Summing everything counts the re-run twice
(1 row)

 equipment_id | wrong_hours 
--------------+-------------
 AHU-1        |        15.5
 AHU-2        |            
(2 rows)

               section               
-------------------------------------
 2. The newest row per unit and rule
(1 row)

 equipment_id |  rule_id   |    status    | fault_hours | covered_hours | rule_hash 
--------------+------------+--------------+-------------+---------------+-----------
 AHU-1        | AHU-SATDEV | FAULT        |         7.5 |            24 | v2
 AHU-1        | AHU-SIMUL  | PASS         |           0 |            24 | v1
 AHU-2        | AHU-SATDEV | INCONCLUSIVE |             |             0 | v1
(3 rows)

                           section                            
--------------------------------------------------------------
 3. Run the same hour again: the row is replaced, not doubled
(1 row)

  rule_id  | status | fault_hours 
-----------+--------+-------------
 AHU-SIMUL | FAULT  |           1
(1 row)

 rows_for_that_rule 
--------------------
                  1
(1 row)
```

## In Open-FDD

The index `rule_result_latest_idx` in `core.sql` has the columns `(site_id, equipment_id, rule_id, subject_key, created_at DESC)`. Compare it with query 2. The index exists for exactly that question. That is what Day 33 meant by an index that matches the question.

## Exercise

From your Day 68 results (site `campus`): list the units and rules that need attention, faults first and then the ones that could not be judged. Return `equipment_id`, `rule_id`, `status` and `fault_hours`. Leave out PASS.

## Answer key

<details>
<summary>Answer key</summary>

Two faults to fix and three missing damper feedback points. If the grid is empty, run the Day 68 Python script first.

```sql
SET client_min_messages TO WARNING;

SELECT equipment_id, rule_id, status, round(fault_hours::numeric, 1) AS fault_hours
FROM (
    SELECT DISTINCT ON (equipment_id, rule_id) *
    FROM fdd.rule_result
    WHERE site_id = 'campus'
    ORDER BY equipment_id, rule_id, created_at DESC
) AS newest
WHERE status <> 'PASS'
ORDER BY status, equipment_id;
```

```text
equipment_id |    rule_id     |    status    | fault_hours 
--------------+----------------+--------------+-------------
 AHU-1        | AHU-SATDEV     | FAULT        |        16.0
 AHU-2        | AHU-SIMUL      | FAULT        |         4.0
 AHU-1        | AHU-OA-DMP-POS | INCONCLUSIVE |            
 AHU-2        | AHU-OA-DMP-POS | INCONCLUSIVE |            
 AHU-3        | AHU-OA-DMP-POS | INCONCLUSIVE |            
(5 rows)
```

</details>

[Course home](../README.md) · [← Day 68](../day068/README.md) · [Day 70 →](../day070/README.md)
