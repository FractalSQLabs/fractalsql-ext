#!/usr/bin/env bash
# DuckDB 1.5 and later print a "running through Rosetta" warning on stdout for every connection, which mixes into
# the output the test suite reads. Real Intel Macs never print it. Renames the sysctl that the x86_64 CLI asks for,
# so that its check answers "not translated", then re-signs the binary. For the CI test copy only.
#   bash scripts/ci/quiet_rosetta_cli.sh <duckdb CLI>
set -euo pipefail
cli="$1"

LC_ALL=C perl -pi -e 's/sysctl\.proc_translated/sysctl.proc_translatex/g' "$cli"
codesign --force --sign - "$cli"

out="$("$cli" -noheader -list -c 'SELECT 1')"
if [ "$out" != "1" ]; then
  echo "unexpected output from $cli: $out" >&2
  exit 1
fi
