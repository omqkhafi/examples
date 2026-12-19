# Shared helpers: a clock that starts when the script starts, and psql with an application_name.
T0=$(date +%s.%N)
say() { awk -v t0="$T0" -v now="$(date +%s.%N)" -v msg="$*" 'BEGIN { printf "[%5.2fs] %s\n", now - t0, msg }'; }
# q <application_name> [psql args...]
q() { local app="$1"; shift; PGAPPNAME="$app" psql "$DATABASE_URL" -X -q "$@"; }
