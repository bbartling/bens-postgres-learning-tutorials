# Runbook: looking after a fault detection database

One page for the person on duty. The lesson behind each line is in brackets. Copy this folder to your site notes and fill in the blanks.

| This site | |
|---|---|
| PostgreSQL and TimescaleDB version | |
| Open-FDD schema (`SELECT core_version FROM fdd.schema_meta`) | |
| Points, interval, how long readings are kept | |
| Where the backups are, and when the last restore was tested | |
| How much data may be lost, how long it may be down | |

## Every week, 10 minutes

1. Run [`health_check.sql`](health_check.sql). Every `LOOK` gets an answer: fixed, or written down why it is fine. ([Day 84](../day084/README.md))
2. Free disk space. Act at 70 percent. ([Day 77](../day077/README.md))
3. Is last night's backup there, and is it about as large as the one before? ([Day 80](../day080/README.md))
4. Which rules are INCONCLUSIVE, and is the list getting longer? A sensor died. ([Day 69](../day069/README.md))

## Every month, an hour

1. **Restore a backup into a second database and compare the numbers.** ([Day 80](../day080/README.md))
2. The five queries with the most total time. ([Day 79](../day079/README.md))
3. Growth: in how many months is the disk full? ([Day 77](../day077/README.md))
4. Who has a login? Remove the ones nobody needs. ([Day 75](../day075/README.md), [Day 83](../day083/README.md))
5. Install the PostgreSQL minor release (16.x to 16.y): new program, same data folder, a restart. Read its release notes first.

## Before an upgrade of Open-FDD, PostgreSQL or TimescaleDB

1. Read the release notes for the words *database*, *migration* and *permission*.
2. Write down the versions and the counts of the four `fdd` tables. ([Day 66](../day066/README.md))
3. Make a backup, and check that the file is there. ([Day 80](../day080/README.md))
4. Upgrade the test site. Wait for two runs. Compare the results with the last ones, rule by rule.
5. Then the real site. Know how you go back **before** you start.

A PostgreSQL **major** upgrade (16 to 17) changes the data folder: use `pg_upgrade`, or dump and restore. For TimescaleDB, upgrade the extension first, and check which PostgreSQL versions it supports.

## When something is wrong

| What you see | First look | Lesson |
|---|---|---|
| The dashboard hangs | `pg_stat_activity`: who is waiting, who is in the way? | [Day 76](../day076/README.md) |
| `too many connections` | who holds them? Do not raise the limit first | [Day 76](../day076/README.md), [Day 81](../day081/README.md) |
| `permission denied for table ...` | grant that one right to that one role | [Day 75](../day075/README.md) |
| Disk full | stop the loaders, then drop old chunks. **Never delete files in the data folder, above all not `pg_wal`** | [Day 77](../day077/README.md), [Day 55](../day055/README.md) |
| A query became slow overnight | `ANALYZE` the table, then `EXPLAIN (ANALYZE, BUFFERS)` | [Day 79](../day079/README.md) |
| All rules say PASS with 0 hours | covered hours, and the newest reading | [Day 62](../day062/README.md), [Day 63](../day063/README.md) |
| All rules say INCONCLUSIVE | the run proof (fan status) and the point roles | [Day 68](../day068/README.md), [Day 73](../day073/README.md) |
| Fault hours doubled after an upgrade | two rows with different `rule_hash`: take the newest | [Day 69](../day069/README.md) |
| Everything is off by some hours | the time zone | [Day 67](../day067/README.md) |

Before you restart anything, save what you see: the output of the health check, `pg_stat_activity`, and the last page of the server log. A restart often makes the problem go away, together with the reason.
