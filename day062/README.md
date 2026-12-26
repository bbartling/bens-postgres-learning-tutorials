# Day 62 — Unknown is not off

**Module 13 of 16 · Pandas to SQL for fault detection**  
**Time:** about 40 minutes

[Course home](../README.md) · [← Day 61](../day061/README.md) · [Day 63 →](../day063/README.md)

## Plain English

This is the idea that breaks more fault rules than any other. In SQL a missing value is `NULL`, and `NULL` means **unknown**. It does not mean zero, off, closed, or fine.

pandas hides it from you. `np.nan > 75` is `False`, so an unknown temperature quietly becomes "not hot". SQL is more honest: `NULL > 75` is `NULL`. There are three answers to a question: true, false, and unknown.

The honesty ends at two places, and a rule author has to know both.

* `WHERE` keeps only true. Unknown rows disappear without a word.
* `CASE WHEN x > 75 THEN 1 ELSE 0 END` sends unknown to `ELSE`. The unknown sample is now a healthy zero.

That second one is a false PASS. A sensor that died on Monday gives a clean report all week. The fix is one line: ask about `NULL` first, and answer `NULL`.

Then keep two numbers for every rule: how long the fault was there, and **how long you could tell**. Open-FDD calls the second one `covered_hours`. A rule with 0 fault hours and 168 covered hours is good news. The same rule with 2 covered hours is no news.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SELECT '1. Three answers, not two' AS section;

SELECT 80 > 75 AS hot,
       70 > 75 AS not_hot,
       NULL::int > 75 AS unknown,
       NULL::int = NULL::int AS blank_equals_blank,
       NULL::int IS NULL AS the_right_question;

SELECT '2. The false PASS: four blank samples counted as healthy' AS section;

SELECT count(*) AS samples,
       sum(CASE WHEN value > 90 THEN 1 ELSE 0 END) AS hot,
       sum(CASE WHEN value > 90 THEN 0 ELSE 1 END) AS called_healthy,
       count(value) AS really_known
FROM hvac.telemetry
WHERE point_id = 'AHU-2.MAT'
  AND ts >= TIMESTAMP '2024-01-12 08:00'
  AND ts < TIMESTAMP '2024-01-12 12:00';

SELECT '3. The honest version' AS section;

WITH judged AS (
    SELECT ts,
           CASE WHEN value IS NULL THEN NULL
                WHEN value > 90 THEN 1
                ELSE 0 END AS raw_fault
    FROM hvac.telemetry
    WHERE point_id = 'AHU-2.MAT'
      AND ts >= TIMESTAMP '2024-01-12 08:00'
      AND ts < TIMESTAMP '2024-01-12 12:00'
)
SELECT count(*) FILTER (WHERE raw_fault = 1) * 0.25 AS fault_hours,
       count(raw_fault) * 0.25 AS covered_hours,
       count(*) * 0.25 AS window_hours
FROM judged;

SELECT '4. NOT IN with a blank in the list returns nothing at all' AS section;

SELECT (SELECT count(*) FROM hvac.buildings
        WHERE building_id NOT IN (SELECT building_id FROM hvac.equipment WHERE equipment_type = 'CHILLER')) AS with_not_in,
       (SELECT count(*) FROM hvac.buildings AS b
        WHERE NOT EXISTS (SELECT 1 FROM hvac.equipment AS e
                          WHERE e.equipment_type = 'CHILLER' AND e.building_id = b.building_id)) AS with_not_exists;
```

## Expected results

From `lesson.sql`:

```text
section          
---------------------------
 1. Three answers, not two
(1 row)

 hot | not_hot | unknown | blank_equals_blank | the_right_question 
-----+---------+---------+--------------------+--------------------
 t   | f       |         |                    | t
(1 row)

                         section                          
----------------------------------------------------------
 2. The false PASS: four blank samples counted as healthy
(1 row)

 samples | hot | called_healthy | really_known 
---------+-----+----------------+--------------
      16 |   0 |             16 |           12
(1 row)

        section        
-----------------------
 3. The honest version
(1 row)

 fault_hours | covered_hours | window_hours 
-------------+---------------+--------------
        0.00 |          3.00 |         4.00
(1 row)

                          section                          
-----------------------------------------------------------
 4. NOT IN with a blank in the list returns nothing at all
(1 row)

 with_not_in | with_not_exists 
-------------+-----------------
           0 |               2
(1 row)
```

## In Open-FDD

Open-FDD's decision record ADR-015 is called "Missing input is unknown". Releases up to 5.2.1 still had rules that turned a silent sensor into a day of PASS. Release 5.2.2 closes them in one shared step: when an input a rule needs has no value, that time is neither a pass nor a fault. If you review a rule change, look for `ELSE 0` first.

## Exercise

Two readings are compared: `CASE WHEN sat > sp + 3 THEN 1 ELSE 0 END`. The setpoint is `NULL`. What does it return, and what should it return? Write a `SELECT` with both versions side by side for `sat = 68`, `sp = NULL`. Name the columns `careless` and `honest`.

## Answer key

<details>
<summary>Answer key</summary>

The careless version says 0, which a report prints as healthy. The honest version is blank.

```sql
SET client_min_messages TO WARNING;

WITH reading AS (SELECT 68::numeric AS sat, NULL::numeric AS sp)
SELECT CASE WHEN sat > sp + 3 THEN 1 ELSE 0 END AS careless,
       CASE WHEN sat IS NULL OR sp IS NULL THEN NULL
            WHEN sat > sp + 3 THEN 1
            ELSE 0 END AS honest
FROM reading;
```

```text
careless | honest 
----------+--------
        0 |       
(1 row)
```

</details>

[Course home](../README.md) · [← Day 61](../day061/README.md) · [Day 63 →](../day063/README.md)
