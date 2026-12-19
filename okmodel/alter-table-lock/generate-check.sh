#!/usr/bin/env bash
# Regenerates each release's newest migration in a temp copy and diffs it with the committed file.
# Shows what okm generate prints without the --ack acknowledgement, then with it. Reads $DATABASE_URL only for row estimates.
set -uo pipefail
cd "$(dirname "$0")"
root=$(pwd)
declare -A names=([1]=init [2]=add_note [3]=qty_bigint)
declare -A allows=([3]='OKM1524=planned 30 s maintenance window')
for r in 1 2 3; do
  tmp=$(mktemp -d)
  cp -r "release-$r" "$tmp/r"
  ln -s "$root/node_modules" "$tmp/node_modules"
  newest=$(ls "$tmp/r/migrations" | grep '\.sql$' | sort | tail -1)
  rm "$tmp/r/migrations/${newest%.sql}".*
  echo "## release $r: okm generate ${names[$r]}"
  (cd "$tmp/r" && bunx okm generate "${names[$r]}" 2>&1 | grep -v '^config: ' | sed "s|$tmp/r/||")
  if [ -n "${allows[$r]:-}" ]; then
    echo "## release $r: okm generate ${names[$r]} --ack ${allows[$r]%%=*}=\"…\""
    (cd "$tmp/r" && bunx okm generate "${names[$r]}" --ack "${allows[$r]}" 2>&1 | grep -v '^config: ' | sed "s|$tmp/r/||")
  fi
  if diff -q "$tmp/r/migrations/$newest" "release-$r/migrations/$newest" >/dev/null; then
    echo "same as release-$r/migrations/$newest"
  else
    echo "DIFFERS from release-$r/migrations/$newest"; diff "$tmp/r/migrations/$newest" "release-$r/migrations/$newest"
  fi
  rm -rf "$tmp"
done
