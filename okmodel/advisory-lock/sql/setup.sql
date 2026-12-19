set client_min_messages = warning;
drop table if exists job_flags;
create table job_flags (job text primary key, locked boolean not null default false);
insert into job_flags values ('nightly-report', false);
