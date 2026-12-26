SET client_min_messages TO WARNING;

SELECT count(*) AS samples
FROM (
    VALUES
        ('AHU-1.SAT'),
        ('AHU-1.SAT'),
        ('AHU-2.SAT'),
        ('AHU-2.FAN'),
        ('VAV-A3.ZT'),
        ('SITE.OAT')
) AS payload(point_id);
