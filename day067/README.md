# Day 67 — Units and time zones, the two silent mistakes

**Module 14 of 16 · Inside Open-FDD's database**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 66](../day066/README.md) · [Day 68 →](../day068/README.md)

## Plain English

Two mistakes never raise an error. They only make every answer wrong.

**Units.** Open-FDD's rules are written in SI: °C, Pa, L/s. The building sends °F, inches of water, CFM. Each point carries two numbers, and the view does `value * si_scale + si_offset`. For °F that is 5/9 and -17.78. One detail to know: a temperature **difference** has no offset. A 3 °F band is 1.67 °C, not -16.1 °C.

**Time.** PostgreSQL has two timestamp types, and the names are easy to mix up.

* `timestamp` is a clock on the wall. It does not say which wall.
* `timestamptz` is an instant. PostgreSQL stores it as UTC and shows it in your session's zone. It does not store the zone.

The campus of Days 1 to 60 uses the first type. Open-FDD uses the second, and so should anything you build. The reason comes twice a year: in March one local hour does not exist, and in November one happens twice. A trend on wall-clock time then has a hole, or two readings with the same key.

`AT TIME ZONE` converts in both directions, which confuses everyone once. Given a wall clock it returns an instant. Given an instant it returns a wall clock.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

SET TIME ZONE 'UTC';

SELECT '1. A temperature needs the offset, a difference does not' AS section;

SELECT round((55 * p.si_scale + p.si_offset)::numeric, 2) AS setpoint_c,
       round((3 * p.si_scale)::numeric, 2) AS band_c,
       round((3 * p.si_scale + p.si_offset)::numeric, 2) AS band_wrong
FROM fdd.point AS p
WHERE p.point_key = 'AHU-1.SAT';

SELECT '2. The same wall clock is two different instants' AS section;

SELECT TIMESTAMP '2024-01-18 08:00' AT TIME ZONE 'America/Chicago' AS winter_instant,
       TIMESTAMP '2024-07-18 08:00' AT TIME ZONE 'America/Chicago' AS summer_instant;

SELECT '3. How long is a day? Count the 15 minute samples from midnight to midnight' AS section;

SELECT day::date AS day,
       extract(epoch FROM ((day + INTERVAL '1 day') AT TIME ZONE 'America/Chicago')
                        - (day AT TIME ZONE 'America/Chicago'))::int / 900 AS samples
FROM (VALUES (TIMESTAMP '2024-03-09'), ('2024-03-10'), ('2024-11-03')) AS d(day);

SELECT '4. One wall-clock time in November, two instants' AS section;

SELECT i AS instant, i AT TIME ZONE 'America/Chicago' AS wall_clock
FROM (VALUES (TIMESTAMPTZ '2024-11-03 06:30+00'), ('2024-11-03 07:30+00')) AS t(i);
```

## Expected results

From `lesson.sql`:

```text
section                          
----------------------------------------------------------
 1. A temperature needs the offset, a difference does not
(1 row)

 setpoint_c | band_c | band_wrong 
------------+--------+------------
      12.78 |   1.67 |     -16.11
(1 row)

                     section                      
--------------------------------------------------
 2. The same wall clock is two different instants
(1 row)

     winter_instant     |     summer_instant     
------------------------+------------------------
 2024-01-18 14:00:00+00 | 2024-07-18 13:00:00+00
(1 row)

                                   section                                   
-----------------------------------------------------------------------------
 3. How long is a day? Count the 15 minute samples from midnight to midnight
(1 row)

    day     | samples 
------------+---------
 2024-03-09 |      96
 2024-03-10 |      92
 2024-11-03 |     100
(3 rows)

                     section                      
--------------------------------------------------
 4. One wall-clock time in November, two instants
(1 row)

        instant         |     wall_clock      
------------------------+---------------------
 2024-11-03 06:30:00+00 | 2024-11-03 01:30:00
 2024-11-03 07:30:00+00 | 2024-11-03 01:30:00
(2 rows)
```

## In Open-FDD

A rule that needs 96 samples for a full day, like Day 59, is wrong on two days a year. Open-FDD counts elapsed seconds instead of samples, partly for this reason.

## Exercise

Show the first and last campus sample as building-local time. Use `fdd.sample` and `AT TIME ZONE`. Name the columns `first_local` and `last_local`.

## Answer key

<details>
<summary>Answer key</summary>

You get the 8 January 00:00 and 28 January 23:45 of the original CSV back. A round trip like this is the test to run after every import.

```sql
SET client_min_messages TO WARNING;

SELECT min(ts) AT TIME ZONE 'America/Chicago' AS first_local,
       max(ts) AT TIME ZONE 'America/Chicago' AS last_local
FROM fdd.sample;
```

```text
first_local     |     last_local      
---------------------+---------------------
 2024-01-08 00:00:00 | 2024-01-28 23:45:00
(1 row)
```

</details>

[Course home](../README.md) · [← Day 66](../day066/README.md) · [Day 68 →](../day068/README.md)
