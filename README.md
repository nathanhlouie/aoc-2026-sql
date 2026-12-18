# Advent of Code 2026 — PostgreSQL

Manual Advent of Code solutions written in PostgreSQL, inspired by
[`mitchellh/advent-2021-sql`](https://github.com/mitchellh/advent-2021-sql).

## Setup

This repo uses a Nix flake and `direnv` to provide PostgreSQL, `sqlfluff`, and a
project-local Postgres daemon (no Docker required, Unix socket only so it will
never collide with port `5432`).

```sh
# 1. Load the Nix devShell (or run `nix develop` if not using direnv)
direnv allow

# 2. Start the local PostgreSQL instance
pg-start
```

## Running Solutions

Because `PGHOST`, `PGDATA`, and `PGDATABASE` (`aoc`) are exported automatically,
`psql` connects directly with no flags:

```sh
# Run a solution directly
psql -f day00/answer.sql

# Or drop into the interactive psql console
psql
# aoc=# \i day00/answer.sql
```

## Repo Layout

```text
day01/
  example.txt   # Sample input from the puzzle description (tracked in git)
  input.txt     # Personal puzzle input (gitignored per AoC guidelines)
  answer.sql    # Your SQL solution
```

See `day00/` for a working template.

### Reading `.txt` Input in SQL

`pg-start` sets a PostgreSQL parameter `aoc.root` to the repository root, so you
can read any `.txt` file inside a single pure SQL query (which also plays nicely
with `sqlfluff`):

```sql
WITH raw_lines AS (
    SELECT
        t.ordinality AS line_no,
        t.line
    FROM
        regexp_split_to_table(
            rtrim(
                pg_read_file(current_setting('aoc.root') || '/day01/input.txt'),
                E'\n'
            ),
            E'\n'
        ) WITH ORDINALITY AS t (line, ordinality)
)
SELECT * FROM raw_lines;
```

You can also use `CREATE TEMP TABLE` + `\copy` if you prefer loading into a
table first (note that `psql` backslash commands like `\copy` are skipped by
SQL-only formatters).

## Formatting & Linting

```sh
sqlfluff lint day00/answer.sql
sqlfluff format day00/answer.sql
```

## Postgres Commands

| Command | Description |
| :--- | :--- |
| `pg-start` | Initialize (first run) and start the local PostgreSQL daemon |
| `pg-stop` | Stop the local PostgreSQL daemon |
| `pg-status` | Check if PostgreSQL is running |
| `pg-reset` | Wipe `.pg/` and initialize a fresh `aoc` database |
