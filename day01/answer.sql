DROP SCHEMA IF EXISTS day01 CASCADE;
CREATE SCHEMA day01;

CREATE TABLE day01.inputs (
    id SERIAL,
    value INTEGER NOT NULL,

    CHECK (value > 0)
);

\COPY day01.inputs (value) FROM 'day01/input.txt' WITH (FORMAT 'text');


-- Part One -- 
WITH r AS (
    SELECT t.value
    FROM day01.inputs AS t
    GROUP BY t.value
    ORDER BY count(*) DESC
    LIMIT 3
)

SELECT a.value * b.value * c.value AS result
FROM r AS a, r AS b, r AS c
WHERE a.value <> b.value AND b.value <> c.value AND a.value <> c.value
ORDER BY a.value
LIMIT 1;


-- Part Two --
WITH r AS (
    SELECT t.value
    FROM day01.inputs AS t
    GROUP BY t.value
    ORDER BY count(*) ASC
    LIMIT 3
)

SELECT a.value * b.value * c.value AS result
FROM r AS a, r AS b, r AS c
WHERE a.value <> b.value AND b.value <> c.value AND a.value <> c.value
ORDER BY a.value
LIMIT 1;
