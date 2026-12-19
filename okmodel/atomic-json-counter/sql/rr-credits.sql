begin isolation level repeatable read;
select credits as c from accounts where id = 1 \gset
select pg_sleep(0.5) \g /dev/null
update accounts set credits = :c + 1 where id = 1;
commit;
