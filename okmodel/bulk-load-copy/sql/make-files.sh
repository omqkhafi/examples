#!/usr/bin/env bash
# Writes the CSV files the SQL scripts load: 1,000,000 good rows, and a 5-row file with two bad lines.
set -euo pipefail
mkdir -p data
psql "$DATABASE_URL" -Xq -c "\copy (select 'user' || g || '@example.com', case when g % 10 = 0 then 'refund' else 'purchase' end, (g * 37) % 50000 from generate_series(1, 1000000) g) to 'data/events-1m.csv' with (format csv)"
cat > data/events-bad.csv <<'CSV'
ali@example.com,purchase,1999
sara@example.com,purchase,12.50
omar@example.com,purchase,500
noura@example.com,chargeback,700
fahad@example.com,refund,250
CSV
wc -l data/events-1m.csv data/events-bad.csv
