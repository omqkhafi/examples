-- Same rows as setup.sql, in the table okm migrate apply created.
insert into events_log ("createdAt", "deviceId", reading)
select timestamptz '2026-01-01 00:00+00' + g * interval '15 seconds', g % 500, (g % 1000) / 10.0
from generate_series(1, 2000000) g;
vacuum analyze events_log;
