-- Decide what an orphan means for you. Here: keep the orders under a placeholder customer.
insert into customers (id, name) values (0, 'Deleted customer');
update orders o set customer_id = 0
 where not exists (select 1 from customers c where c.id = o.customer_id);
