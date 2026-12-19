create table events (
  id bigint generated always as identity primary key,
  email text not null,
  kind text not null check (kind in ('purchase', 'refund')),
  amount_cents integer not null,
  created_at timestamptz not null default now()
);
create index events_email_idx on events (email);
