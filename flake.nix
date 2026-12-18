{
  description = "Advent of Code 2026 solutions in PostgreSQL";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "aarch64-darwin"
        "x86_64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      devShells = forAllSystems (
        pkgs:
        let
          pgStart = pkgs.writeShellScriptBin "pg-start" ''
            set -euo pipefail

            mkdir -p "$PGHOST"
            chmod 700 "$PGHOST"

            if [ ! -d "$PGDATA" ]; then
              echo "Initializing PostgreSQL data directory at $PGDATA..."
              initdb --no-locale --encoding=UTF8 --auth=trust -D "$PGDATA" >/dev/null
              echo "include_if_exists = 'aoc.conf'" >> "$PGDATA/postgresql.conf"
            fi

            cat > "$PGDATA/aoc.conf" <<EOF
            listen_addresses = '''
            unix_socket_directories = '$PGHOST'
            aoc.root = '$AOC_ROOT'
            EOF

            if pg_ctl -D "$PGDATA" status >/dev/null 2>&1; then
              echo "PostgreSQL is already running (db: $PGDATABASE)"
              exit 0
            fi

            pg_ctl -D "$PGDATA" -l "$AOC_ROOT/.pg/postgres.log" -w start >/dev/null

            if ! psql -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname = '$PGDATABASE'" | grep -q 1; then
              createdb "$PGDATABASE"
            fi

            echo "PostgreSQL started (db: $PGDATABASE, socket: $PGHOST)"
          '';

          pgStop = pkgs.writeShellScriptBin "pg-stop" ''
            set -euo pipefail

            if [ -d "$PGDATA" ] && pg_ctl -D "$PGDATA" status >/dev/null 2>&1; then
              pg_ctl -D "$PGDATA" -m fast -w stop >/dev/null
              echo "PostgreSQL stopped."
            else
              echo "PostgreSQL is not running."
            fi
          '';

          pgStatus = pkgs.writeShellScriptBin "pg-status" ''
            set -euo pipefail

            if [ ! -d "$PGDATA" ]; then
              echo "PostgreSQL is not initialized yet. Run 'pg-start'."
              exit 1
            fi

            pg_ctl -D "$PGDATA" status
          '';

          pgReset = pkgs.writeShellScriptBin "pg-reset" ''
            set -euo pipefail

            pg-stop
            rm -rf "$AOC_ROOT/.pg"
            pg-start
          '';
        in
        {
          default = pkgs.mkShell {
            packages = [
              pkgs.postgresql
              pkgs.sqlfluff
              pgStart
              pgStop
              pgStatus
              pgReset
            ];

            shellHook = ''
              export AOC_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
              export PGDATA="$AOC_ROOT/.pg/data"
              export PGHOST="$AOC_ROOT/.pg/run"
              export PGDATABASE="aoc"
            '';
          };
        }
      );
    };
}
