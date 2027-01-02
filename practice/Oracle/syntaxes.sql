--select
select product_name,
       list_price
  from products;

--select
select *
  from products;

--select
select product_name,
       list_price,
       ( list_price - ( list_price * 0.1 ) ) as discounted_price
  from products;

  --order by 
select product_name,
       list_price
  from products
 order by list_price desc,
          product_name asc;

--distinct
select distinct status
  from orders
 order by status;

--where
select order_id,
       customer_id,
       order_date
  from orders
 where status = 'Shipped';

 --where filter and
select order_id,
       customer_id,
       order_date
  from orders
 where status = 'Shipped'
   and order_id > 50;

-- or with and
select order_id,
       customer_id,
       status
  from orders
 where ( status = 'Shipped'
    or status = 'Pending' )
   and order_id > 50;


--IN
select order_id,
       customer_id,
       status
  from orders
 where status in ( 'Shipped',
                   'Pending' )
   and order_id > 50;

 -- Between
select product_name,
       list_price
  from products
 where list_price between 100 and 200
 order by list_price;

 --Like
select product_name,
       list_price
  from products
 where product_name like 'Kingston%';

 --IS NULL
select employee_id,
       first_name,
       last_name
  from employees
 where manager_id is null;

 --Inner join
select o.order_id,
       c.name as customer_name,
       o.status
  from orders o
 inner join customers c
on o.customer_id = c.customer_id;

--LEFT Join
select c.customer_id as customer_id,
       name as customer_name,
       order_id
  from customers c
  left join orders o
on o.customer_id = c.customer_id;

--Right join 
select c.customer_id as customer_id,
       name as customer_name,
       order_id
  from orders o
 right join customers c
on o.customer_id = c.customer_id;

--Full outer join 
select a.product_id,
       a.quantity,
       b.product_id,
       b.quantity
  from (
   select *
     from inventories
    where warehouse_id = 2
) a
  full outer join (
   select *
     from inventories
    where warehouse_id = 8
) b
on a.product_id = b.product_id;

--cross join 
select warehouse_name,
       category_name
  from warehouses
 cross join product_categories;

 --self join
select concat(
   e.first_name,
   ' ',
   e.last_name
) emp_name,
       concat(
          m.first_name,
          ' ',
          m.last_name
       ) manager_name
  from employees e
 inner join employees m
on e.manager_id = m.employee_id;

--group by
select status,
       count(order_id) as order_count
  from orders
 group by status
 order by order_count desc;

--having
select status,
       count(order_id) as order_count
  from orders
 group by status
having order_count > 17
 order by order_count desc;

--grouping sets
select status,
       count(order_id) as order_count
  from orders
 group by grouping sets ( ( status ),( ) );

--CUBE (GROUPING)
select status,
       salesman_id,
       count(*) as order_count
  from orders
 group by cube(status,
               salesman_id)
 order by status,
          salesman_id;

--ROLLUP (GROUPING)
select status,
       salesman_id,
       count(*) as order_count
  from orders
 group by rollup(status,
                 salesman_id)
 order by status,
          salesman_id;

--union 
select product_id
  from inventories
 where warehouse_id = 2
union
select product_id
  from inventories
 where warehouse_id = 8
 order by product_id;

-- intersect
select product_id
  from inventories
 where warehouse_id = 2
intersect
select product_id
  from inventories
 where warehouse_id = 8
 order by product_id;

 -- minus

select product_id
  from inventories
 where warehouse_id = 2
minus
select product_id
  from inventories
 where warehouse_id = 8
 order by product_id;


 --scalar subquery

select product_name,
       list_price
  from products
 where list_price > (
   select avg(list_price)
     from products
);