# Day 70 — What is a table, and what is RDF?

**Module 15 of 16 · From RDF and SHACL to tables**  
**Time:** about 45 minutes

[Course home](../README.md) · [← Day 69](../day069/README.md) · [Day 71 →](../day071/README.md)

## Plain English

Start from zero. Both words sound harder than they are.

**A table is a list where every row has the same shape.** The columns are the questions, and each row answers all of them for one thing. An equipment schedule on a drawing is a table: tag, type, serves. A database adds three promises that paper cannot make. The type of each column is checked. The primary key is unique. A foreign key points at something that exists.

**Fault detection needs tables** because a rule is a question about many readings at once: "for every air handler, how many hours was supply air away from setpoint?" The database can answer that quickly only if all supply air readings sit in the same column, in the same unit, with the same time format.

**RDF is a list of short sentences.** Each has three parts: subject, predicate, object. *AHU-1 — is a — air handler.* *AHU-1 — has point — AHU-1.SAT.* A sentence is called a triple.

So what is the difference? A table decides the questions first. RDF lets you say anything about anything, and add a new kind of sentence tomorrow without changing a table. That is right for describing buildings, because no two are alike. It is wrong for a billion readings, because you would write the word "supply air temperature" a billion times.

| | A table | RDF |
|---|---|---|
| Good at | many rows of the same shape | few facts of many shapes |
| In a building | the readings and the results | what is connected to what, what a point means |
| A missing fact | an empty cell: you see it | no sentence at all: you do not see it |

The last line is why Days 71 to 74 exist.

The script shows that they are two views of the same facts. It stores triples in a table with three columns, and then pivots them into a table you would have drawn yourself.

## SQL

The script is [`lesson.sql`](lesson.sql). Open it in pgAdmin's Query Tool on `hvac_learning`, or run `psql -d hvac_learning -f lesson.sql`.

```sql
SET client_min_messages TO WARNING;

DROP TABLE IF EXISTS lab.triple;
CREATE TABLE lab.triple (
    subject   text NOT NULL,
    predicate text NOT NULL,
    object    text NOT NULL,
    PRIMARY KEY (subject, predicate, object)
);

INSERT INTO lab.triple VALUES
    ('AHU-1', 'is a', 'AHU'),       ('AHU-1', 'has point', 'AHU-1.SAT'),  ('AHU-1', 'has point', 'AHU-1.SATSP'),
    ('AHU-2', 'is a', 'AHU'),       ('AHU-2', 'has point', 'AHU-2.SAT'),
    ('AHU-1.SAT', 'is a', 'supply air temperature sensor'),
    ('AHU-2.SAT', 'is a', 'supply air temperature sensor'),
    ('AHU-1.SATSP', 'is a', 'supply air temperature setpoint'),
    ('AHU-1', 'serves', 'Building A');

SELECT '1. Sentences about two air handlers' AS section;

SELECT subject, predicate, object
FROM lab.triple
WHERE subject LIKE 'AHU-_'
ORDER BY subject, predicate, object;

SELECT '2. The same facts as a table: one row per air handler' AS section;

SELECT unit.subject AS equipment,
       max(link.object) FILTER (WHERE kind.object = 'supply air temperature sensor') AS supply_sensor,
       max(link.object) FILTER (WHERE kind.object = 'supply air temperature setpoint') AS supply_setpoint
FROM lab.triple AS unit
LEFT JOIN lab.triple AS link ON link.subject = unit.subject AND link.predicate = 'has point'
LEFT JOIN lab.triple AS kind ON kind.subject = link.object AND kind.predicate = 'is a'
WHERE unit.predicate = 'is a' AND unit.object = 'AHU'
GROUP BY unit.subject
ORDER BY unit.subject;
```

## Expected results

From `lesson.sql`:

```text
section               
-------------------------------------
 1. Sentences about two air handlers
(1 row)

 subject | predicate |   object    
---------+-----------+-------------
 AHU-1   | has point | AHU-1.SAT
 AHU-1   | has point | AHU-1.SATSP
 AHU-1   | is a      | AHU
 AHU-1   | serves    | Building A
 AHU-2   | has point | AHU-2.SAT
 AHU-2   | is a      | AHU
(6 rows)

                        section                        
-------------------------------------------------------
 2. The same facts as a table: one row per air handler
(1 row)

 equipment | supply_sensor | supply_setpoint 
-----------+---------------+-----------------
 AHU-1     | AHU-1.SAT     | AHU-1.SATSP
 AHU-2     | AHU-2.SAT     | 
(2 rows)
```

## In Open-FDD

Open-FDD keeps readings and results in tables, always. RDF is an option for the part in between: which point plays which role. A site whose platform already knows that, from Haystack tags for example, does not need RDF at all. The rules cannot tell the difference, because they only see tables.

## Exercise

AHU-2 has no setpoint. In the sentences, nothing tells you. Find it with a query on `lab.triple`: list the air handlers that have no point of kind `supply air temperature setpoint`. Run the lesson first. Return `equipment`.

## Answer key

<details>
<summary>Answer key</summary>

`NOT EXISTS` is the question "which sentence is not there?" In a table you would have seen the empty cell.

```sql
SET client_min_messages TO WARNING;

SELECT unit.subject AS equipment
FROM lab.triple AS unit
WHERE unit.predicate = 'is a' AND unit.object = 'AHU'
  AND NOT EXISTS (
      SELECT 1
      FROM lab.triple AS link
      JOIN lab.triple AS kind ON kind.subject = link.object
      WHERE link.subject = unit.subject
        AND link.predicate = 'has point'
        AND kind.predicate = 'is a'
        AND kind.object = 'supply air temperature setpoint'
  );
```

```text
equipment 
-----------
 AHU-2
(1 row)
```

</details>

[Course home](../README.md) · [← Day 69](../day069/README.md) · [Day 71 →](../day071/README.md)
