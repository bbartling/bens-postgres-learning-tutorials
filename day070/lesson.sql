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
