#!/usr/bin/env bash
# Not part of run.sh: viewing needs a superuser to SET ROLE.
# A session owned by the app role ($DATABASE_URL) is viewed by a role that is not a member of it, then by the app role.
# usage: DATABASE_URL=... ./visibility.sh <db> <app role> <other role>
set -uo pipefail
PGAPPNAME=peek-holder psql "$DATABASE_URL" -X -q -c "begin" -c "select pg_sleep(2)" > /dev/null 2>&1 &
sleep 0.5
for role in "$3" "$2"; do
  sudo -n -u postgres psql -d "$1" -X -c "set role $role" \
    -c "select current_user as viewer, application_name as app, usename, state, left(query, 30) as query from pg_stat_activity where application_name = 'peek-holder'"
done
wait
