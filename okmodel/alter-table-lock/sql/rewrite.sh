#!/usr/bin/env bash
# Which ALTER TABLE forms only change the catalog, and which rewrite the table.
# A rewrite gives the table a new relfilenode.
set -uo pipefail
cd "$(dirname "$0")"; source ./common.sh
setup
run monitor <<'SQL'
\set QUIET on
create temp table seen (step text, filenode oid);
insert into seen select 'start', pg_relation_filenode('orders');
alter table orders add column note text;
insert into seen select 'add column note text', pg_relation_filenode('orders');
alter table orders add column status text not null default 'new';
insert into seen select 'add column … default ''new''', pg_relation_filenode('orders');
alter table orders add column token uuid default gen_random_uuid();
insert into seen select 'add column … default gen_random_uuid()', pg_relation_filenode('orders');
alter table orders alter column total type numeric(12, 2);
insert into seen select 'total numeric(10,2) -> numeric(12,2)', pg_relation_filenode('orders');
alter table orders add column qty integer not null default 1;
insert into seen select 'add column qty integer … default 1', pg_relation_filenode('orders');
alter table orders alter column qty type bigint;
insert into seen select 'qty integer -> bigint', pg_relation_filenode('orders');
\set QUIET off
select step, filenode, filenode <> lag(filenode) over (order by ctid) as rewrote from seen order by ctid;
SQL
