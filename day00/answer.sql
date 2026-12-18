-- Template solution (AoC 2021 Day 1 example: count measurement increases).
-- Run from psql:  \i day00/answer.sql
-- Or via CLI:     psql -f day00/answer.sql
WITH raw_lines AS (
    SELECT
        t.ordinality AS line_no,
        t.line::INTEGER AS measurement
    FROM
        regexp_split_to_table(
            rtrim(
                pg_read_file(current_setting('aoc.root') || '/day00/example.txt'),
                E'\n'
            ),
            E'\n'
        ) WITH ORDINALITY AS t (line, ordinality)
),

diffs AS (
    SELECT
        measurement,
        lag(measurement) OVER (ORDER BY line_no) AS prev_measurement
    FROM raw_lines
)

SELECT count(*) FILTER (WHERE measurement > prev_measurement) AS part1
FROM diffs;
