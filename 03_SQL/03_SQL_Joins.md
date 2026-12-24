# SQL JOINs

## Introduction

A **JOIN** combines rows from two tables using a condition, usually on a related column. Here `customer.customer_id` matches `orders.customer_id`.

## Practice Setup

```sql
create database joins;
use joins;

create table customer(
    customer_id int primary key auto_increment,
    name varchar(30),
    city varchar(50)
);

insert into customer (name, city)
values ("Max", "Florida"), ("Julia", "California"), ("Baner", "Texas"), ("Anna", "NY");

create table orders(
    order_id int primary key auto_increment,
    customer_id int,
    amount int
);

insert into orders (customer_id, amount)
values (1, 500), (1, 900), (2, 300), (5, 700);
```

**customer**

| customer_id | name | city |
|---|---|---|
| 1 | Max | Florida |
| 2 | Julia | California |
| 3 | Baner | Texas |
| 4 | Anna | NY |

**orders**

| order_id | customer_id | amount |
|---|---|---|
| 1 | 1 | 500 |
| 2 | 1 | 900 |
| 3 | 2 | 300 |
| 4 | 5 | 700 |

Baner and Anna have no orders. Order 4 belongs to customer `5`, who is not in `customer`. There is no foreign key, so MySQL allowed this row.

> The outputs below assume a fresh setup. Row order is not guaranteed without `ORDER BY`.

## INNER JOIN

Returns only the rows that match in both tables.

```sql
select *
from customer c
inner join orders o
on c.customer_id = o.customer_id;
```

| customer_id | name | city | order_id | customer_id | amount |
|---|---|---|---|---|---|
| 1 | Max | Florida | 1 | 1 | 500 |
| 1 | Max | Florida | 2 | 1 | 900 |
| 2 | Julia | California | 3 | 2 | 300 |

Max appears twice because he has two orders.

## LEFT JOIN

Returns **all customers** and their matching orders. Missing order values become `NULL`.

```sql
select *
from customer c
left join orders o
on c.customer_id = o.customer_id;
```

**Result (5 rows):** the 3 matched rows, plus Baner and Anna with `NULL` order columns.

## RIGHT JOIN

Returns **all orders** and their matching customers.

```sql
select *
from customer c
right join orders o
on c.customer_id = o.customer_id;
```

**Result (4 rows):** the 3 matched rows, plus order 4 with `NULL` customer columns.

## FULL OUTER JOIN

A FULL OUTER JOIN keeps matched rows **and** unmatched rows from both tables. MySQL has no `FULL OUTER JOIN` syntax, so combine a LEFT JOIN and a RIGHT JOIN with `UNION`.

```sql
select *
from customer c
left join orders o
on c.customer_id = o.customer_id
union
select *
from customer c
right join orders o
on c.customer_id = o.customer_id;
```

**Result (6 rows):** 3 matched rows, Baner, Anna, and order 4.

### UNION vs UNION ALL

| Operator | Duplicate rows | Rows for the two queries above |
|---|---|---|
| `UNION` | Removed | 6 |
| `UNION ALL` | Kept | 9 (matched rows appear twice) |

Both need the same number of columns in each `SELECT`.

> **Additional theory (not practised):** `UNION` also removes rows that are genuinely identical within one side. To avoid that, use the LEFT JOIN, then `UNION ALL`, then only the right-exclusive rows (`where c.customer_id is null`).

## CROSS JOIN

Pairs every row of one table with every row of the other. It needs no `ON` condition.

```sql
select *
from orders
cross join customer;
```

**Result:** 4 orders × 4 customers = **16 rows**.

## SELF JOIN

A table is joined with itself, using two different aliases.

```sql
select *
from customer as A
join customer as B
on A.customer_id = B.customer_id;
```

**What it actually returns:** `customer_id` is unique, so each customer matches only themselves. The result is **4 rows**, with each customer's details shown twice side by side. It is valid SQL, but it does not reveal any relationship between different customers.

> **Additional example (not practised):** this lists every pair of different customers once (6 rows).
>
> ```sql
> select A.name, B.name
> from customer as A
> join customer as B
> on A.customer_id < B.customer_id;
> ```

## LEFT EXCLUSIVE JOIN

Returns customers who have **no orders**.

```sql
select *
from customer A
left join orders B
on A.customer_id = B.customer_id
where B.customer_id is null;
```

| customer_id | name | city | order_id | customer_id | amount |
|---|---|---|---|---|---|
| 3 | Baner | Texas | NULL | NULL | NULL |
| 4 | Anna | NY | NULL | NULL | NULL |

## RIGHT EXCLUSIVE JOIN

Returns orders that have **no matching customer**.

```sql
select *
from customer A
right join orders B
on A.customer_id = B.customer_id
where A.customer_id is null;
```

| customer_id | name | city | order_id | customer_id | amount |
|---|---|---|---|---|---|
| NULL | NULL | NULL | 4 | 5 | 700 |

"Exclusive join" is not a MySQL keyword. It is an outer join plus an `IS NULL` filter.

## Quick Comparison

| JOIN | Keeps | Rows with this data |
|---|---|---|
| INNER | Matches only | 3 |
| LEFT | All left rows | 5 |
| RIGHT | All right rows | 4 |
| FULL OUTER (via UNION) | All rows from both | 6 |
| CROSS | All combinations | 16 |
| SELF (my condition) | Each row with itself | 4 |
| LEFT EXCLUSIVE | Unmatched left rows | 2 |
| RIGHT EXCLUSIVE | Unmatched right rows | 1 |

## Practice Questions

1. What is the difference between INNER JOIN and LEFT JOIN?
2. Why does Max appear twice in the INNER JOIN result?
3. Write a query to show each customer's name with their order amounts, including customers without orders.
4. Write a query to find the total order amount for each customer.
5. Write a query to find orders whose customer does not exist.
6. Why does MySQL need a workaround for FULL OUTER JOIN?
7. How do `UNION` and `UNION ALL` differ?
8. How many rows would a CROSS JOIN return for 5 customers and 6 orders?
9. Write a SELF JOIN to find pairs of different customers from the same city.
