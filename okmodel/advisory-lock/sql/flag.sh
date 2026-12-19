#!/usr/bin/env bash
# A "locked" flag: the job sets it, does its work, and clears it. This run is killed mid-work.
set -uo pipefail
cd "$(dirname "$0")"; source ./common.sh
q setup -f setup.sql
start() { q "$1" -At -c "update job_flags set locked = true where job = 'nightly-report' and not locked returning '$1 got the flag'"; }
say "run 1 starts"
( start run1; sleep 5; q run1 -c "update job_flags set locked = false where job = 'nightly-report'" ) &
pid=$!
sleep 0.5
say "run 1 is killed mid-work (deploy, OOM)"
kill $pid; wait $pid 2>/dev/null
sleep 0.2
say "run 2 tries the next night"
out=$(start run2); echo "${out:-run2 got nothing: the flag is still set}"
q show -Atc "select 'job_flags: ' || job || ' locked=' || locked from job_flags"
