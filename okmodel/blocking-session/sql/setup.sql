set client_min_messages = warning;
drop table if exists orders;
create table orders (id int primary key, status text not null);
insert into orders values (1, 'new'), (2, 'new'), (3, 'new');
