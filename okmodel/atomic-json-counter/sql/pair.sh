#!/usr/bin/env bash
# Runs two psql sessions at the same time: A now, B 0.2 s later.
# Usage: ./pair.sh label session-a.sql session-b.sql
set -u
label=$1 a=$2 b=$3
dir=$(dirname "$0")
psql "$DATABASE_URL" -XAtq -f "$dir/setup.sql" >/dev/null 2>&1
out=$(mktemp -d)
psql "$DATABASE_URL" -XAt -v ON_ERROR_STOP=1 -f "$a" >"$out/a" 2>&1 & pa=$!
sleep 0.2
start=$(date +%s.%N)
psql "$DATABASE_URL" -XAt -v ON_ERROR_STOP=1 -f "$b" >"$out/b" 2>&1; eb=$?
end=$(date +%s.%N)
wait $pa; ea=$?
echo "-- $label"
echo "session A exit $ea"; sed 's/^/  A: /' "$out/a"
echo "session B exit $eb"; sed 's/^/  B: /' "$out/b"
awk -v s="$start" -v e="$end" 'BEGIN { printf "session B wall seconds: %.2f\n", e - s }'
psql "$DATABASE_URL" -X -c "select credits, prefs, tags from accounts where id = 1"
rm -rf "$out"
