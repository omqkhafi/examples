#!/usr/bin/env bash
# One idle-in-transaction reader, one ALTER TABLE with no lock_timeout, then ordinary reads.
set -uo pipefail
cd "$(dirname "$0")"; source ./common.sh
setup
say "report: begin; select count(*) from orders; then idle in transaction for 5 s"
holder 5
sleep 0.5
say "migration: alter table orders add column note text   (no lock_timeout)"
timed "migration" migration "alter table orders add column note text" &
sleep 0.5
say "api: three reads of orders start"
for i in 1 2 3; do timed "api read $i" api "select count(*) from orders" & sleep 0.2; done
sleep 0.5
say "snapshot"
snapshot
wait
