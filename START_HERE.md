# Start here: five ideas

Read this page first. It takes ten minutes and gives you the whole map. Every idea has a lesson behind it.

## 1. A table is a list where every row has the same shape

An equipment schedule on a drawing is a table. The columns are the questions, and each row answers them for one thing.

| equipment | type | serves |
|---|---|---|
| AHU-1 | AHU | Building A |
| VAV-A1 | VAV | Room 101 |

A database adds promises that paper cannot make: the type of every column is checked, no two rows are the same thing (the **primary key**), and a link always points at something that exists (the **foreign key**). → [Day 4](day004/README.md), [Day 11](day011/README.md), [Day 12](day012/README.md)

## 2. Fault detection is four tables

| Question | Table | One row is |
|---|---|---|
| What is this point? | points | a sensor or command, its equipment, its role, its unit |
| What did it read? | samples | one reading: point, time, value |
| How is the rule set here? | settings | one saved limit |
| What did the rule say? | results | one verdict, with its hours |

A fault rule is a question over many samples at once. The rule never says `AHU-1.SAT`. It says `discharge_air_temperature`, which is the **role**. The points table translates. That is why one rule works in every building. → [Day 66](day066/README.md), [Day 68](day068/README.md)

If you know pandas, you already know the operations: pivot, shift, cumsum, groupby. → [Day 61](day061/README.md)

## 3. Unknown is not off

A blank reading is not zero, not off, and not healthy. Nobody knows. A rule that forgets this gives a dead sensor a clean report. So every result needs two numbers: how long the fault was there, and **how long you could tell**. → [Day 62](day062/README.md), [Day 63](day063/README.md)

## 4. RDF is a list of short sentences about a building

*AHU-1 is an air handler. AHU-1 has a point called AHU-1.SAT. That point is a supply air temperature sensor.*

Three words per sentence: subject, predicate, object. Tables are right for a billion readings of the same shape. Sentences are right for describing a building, because no two buildings are alike. RDF helps to find out **which point plays which role**. The readings stay in tables. → [Day 70](day070/README.md)

## 5. A SHACL shape says what a table must contain

Sentences let you say anything, and forget anything. A rule needs exactly its inputs. A **SHACL shape** is the list of what must be there. Read it as a table definition:

| In the shape | In a table |
|---|---|
| `sh:targetClass brick:AHU` | one row per air handler |
| `sh:name "discharge_air_temperature"` | the column name |
| `sh:qualifiedMinCount 1` | `NOT NULL`: must be there |
| `sh:qualifiedMinCount 0` | the cell may be empty |
| `sh:qualifiedMaxCount 1` | one value per cell |

Put together, this is how a fault travels from the drawing to the report:

```text
 the building model (RDF)      AHU-1 has point AHU-1.SAT, a supply air temperature sensor
          |
          |  the SHACL shape    this rule needs exactly one of those
          v
 the binding tables            role discharge_air_temperature = AHU-1.SAT
          |
          |  the readings       from the historian, converted to SI units
          v
 the rule's input table        one row per time, one column per role
          |
          |  the rule           one SELECT
          v
 the result table              AHU-1, supply air off setpoint, 16.0 hours
```

→ [Day 71](day071/README.md) to [Day 74](day074/README.md) walk through it with real files, Open-FDD's own tables, and a real rule.

RDF is optional in Open-FDD. If your platform already knows its points, from Haystack tags for example, that knowledge can fill the same tables. The rules see only tables, so the answer is the same.

## Which way now?

* **You know HVAC and pandas, and you have to run a fault detection database:** take the [fast track](README.md#fast-track-for-hvac-people-who-know-pandas).
* **You live in Excel and are new to code:** begin with [Day 1](day001/README.md) and take one lesson a day.
* **Something is broken right now:** open the [runbook](runbook/README.md).
