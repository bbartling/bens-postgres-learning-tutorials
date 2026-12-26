# Capstone: a one-page fault report

Days 56 through 60 build a small, database-native fault detector for the synthetic campus. The rules are views. They join `hvac.telemetry` to `fdd.v_point_map`, so a rule names a role (`supply_air_temp`, `heating_valve_cmd`) instead of a vendor point id.

| Day | Rule |
|---|---|
| [Day 56](../day056/README.md) | The point map, from the tables and from the Brick file |
| [Day 57](../day057/README.md) | Supply air more than 3 F above setpoint while the fan is on |
| [Day 58](../day058/README.md) | Heating and cooling both above 15 percent while the fan is on |
| [Day 59](../day059/README.md) | An outside-air damper that does not move, and a zone sensor that does not move |
| [Day 60](../day060/README.md) | One report, plus the gap rule, compared with the faults the generator planted |

[rules.sql](rules.sql) is the Day 60 script. [report.py](report.py) prints the comparison against `hvac.injected_faults` after that script has been run.

The planted blank values on `AHU-2.MAT` are not in the report. A blank is a row with an empty value. A gap is a missing row. The gap rule only counts missing rows. That difference is the last exercise in the course.

This is a miniature of the idea behind [Open-FDD](https://github.com/bbartling/open-fdd): fault detection that lives in the database and aims at points through a semantic mapping. Open-FDD is a full rule library. These views are a teaching subset for Example Campus. They are not an Open-FDD release, and the people thanked in the [course README](../README.md) have not endorsed them.

Run Day 60, then open `hvac.injected_faults`. The list of planted faults is the answer key. Read the report first.
