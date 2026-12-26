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
