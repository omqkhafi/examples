#!/usr/bin/env bash
# The same situation, with lock_timeout = '1s' on the migration session.
set -uo pipefail
cd "$(dirname "$0")"; source ./common.sh
setup
say "report: begin; select count(*) from orders; then idle in transaction for 4 s"
holder 4
sleep 0.5
say "migration: set lock_timeout = '1s'; alter table orders add column note text"
timed "migration" migration "set lock_timeout = '1s'; alter table orders add column note text" &
sleep 0.5
say "api: a read while the migration is still waiting"
timed "api read 1" api "select count(*) from orders" &
sleep 1.2
say "api: a read after the migration gave up"
timed "api read 2" api "select count(*) from orders" &
wait
