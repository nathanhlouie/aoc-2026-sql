# Advent of Code 2026 with PostgreSQL

I recently stumbled upon [`mitchellh/advent-2021-sql`](https://github.com/mitchellh/advent-2021-sql) and thought it would be a good idea for me to both practice my SQL and do some manual thinking again. 

```sh
# Enter dev shell
direnv allow

# Postgres daemon
pg-start
pg-status
pg-stop
pg-reset

# Run solutions
psql -f day00/answer.sql

# Format / lint
sqlfluff lint day00/answer.sql
sqlfluff format day00/answer.sql
```
