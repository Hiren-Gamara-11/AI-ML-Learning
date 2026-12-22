# Advanced SQL Concepts

These examples use the `customer` and `orders` tables in my `joins` database (see [SQL JOINs](../04_SQL_Joins/01_SQL_Joins.md)).

## Subqueries

A **subquery** (inner or nested query) is a query written inside another SQL statement.

### Subquery with WHERE

```sql
select * from orders
where amount > (
    select avg(amount)
    from orders
);
```

The average amount is 600, so this returns:

| order_id | customer_id | amount |
|---|---|---|
| 2 | 1 | 900 |
| 4 | 5 | 700 |

### Subquery with SELECT (Correlated)

```sql
select name, (
    select count(*)
    from orders o
    where customer_id = c.customer_id
) as order_count
from customer c;
```

| name | order_count |
|---|---|
| Max | 2 |
| Julia | 1 |
| Baner | 0 |
| Anna | 0 |

This is a **correlated subquery**: it refers to `c.customer_id` from the outer query, so logically it is evaluated for each customer.

### Grouping Before Using FROM

```sql
select customer_id, avg(amount) as avg_spend
from orders
group by customer_id;
```

| customer_id | avg_spend |
|---|---|
| 1 | 700.0000 |
| 2 | 300.0000 |
| 5 | 700.0000 |

### Subquery with FROM (Derived Table)

```sql
select summary.customer_id, summary.avg_spend
from (
    select customer_id, avg(amount) as avg_spend
    from orders
    group by customer_id
) as summary;
```

The result matches the table above. A subquery in `FROM` acts as a temporary, named result called a **derived table**. MySQL requires an alias for it (`summary`).

| Term | Meaning |
|---|---|
| Subquery | Any query nested inside another statement |
| Derived table | A subquery used specifically in `FROM` |

### Filtering a Derived Table

```sql
select summary.customer_id, summary.avg_spend
from (
    select customer_id, avg(amount) as avg_spend
    from orders
    group by customer_id
) as summary
where summary.avg_spend > (
    select avg(amount)
    from orders
);
```

This keeps customer IDs whose average is above the overall order average (600): IDs **1** and **5**, both with `700.0000`.

## SQL Views

A **view** is a virtual table defined by a saved `SELECT` query. A normal MySQL view stores the query, not a copy of the data, so it reflects the current data in its base tables.

Views are useful because they:

- Let you reuse a long query by a short name.
- Can expose only selected columns (users need permission on the view, not the base table).
- Can be queried with `WHERE` and `JOIN`, much like a table.

### CREATE, SELECT and DROP VIEW

```sql
create view view1 as
select name, customer_id from customer;

select * from view1
where name = "Max";     -- returns: Max, 1

select * from view1;    -- returns all 4 customers

drop view view1;        -- removes the view, not the table data
```

### View Using a JOIN

```sql
create view view2 as
select c.customer_id, name, o.order_id from customer c
inner join orders o
on c.customer_id = o.customer_id;

select * from view2;
```

| customer_id | name | order_id |
|---|---|---|
| 1 | Max | 1 |
| 1 | Max | 2 |
| 2 | Julia | 3 |

## SQL Indexes

An **index** is a sorted lookup structure, like the index of a book. It can help MySQL find rows without scanning the whole table. On very small tables, MySQL may choose not to use it.

The trade-off: indexes use storage, and `INSERT`, `DELETE` and updates to indexed columns must also maintain them. An index can still help `UPDATE` or `DELETE` find the rows to change.

### Single-column and Composite Index

```sql
create index idx1 on customer(city);                 -- single column
create index idx2 on customer(name, customer_id);    -- composite
```

A **composite index** covers more than one column. Column order matters: `idx2` can help searches on `name`, or on `name` and `customer_id` together.

> **Additional note:** in InnoDB, secondary indexes already include the primary key, so adding `customer_id` to `idx2` is mainly useful here for learning.

### SHOW INDEX and DROP INDEX

```sql
show index from customer;       -- lists PRIMARY, idx1 and idx2
drop index idx2 on customer;    -- idx1 remains
```

`SHOW INDEX` shows one row per indexed column, so `idx2` appears twice.

## Stored Procedures

A **stored procedure** is a named set of SQL statements saved in the database and run with `CALL`.

| Concept | Purpose |
|---|---|
| `IN` | Passes a value into the procedure |
| `OUT` | Sends a value back to the caller |
| `SELECT ... INTO` | Stores a query result in a variable or parameter |
| `@balance` | User-defined session variable, available in the current connection |
| `DELIMITER` | Changes the statement ending in the client, so `;` inside the body does not end `CREATE PROCEDURE` early |

### My `check_balance` Procedure

```sql
delimiter $$

create procedure check_balance (in acc_id int, out bal decimal(10, 2))
begin
    select amount into bal
    from orders
    where order_id = acc_id;
end $$

delimiter ;

call check_balance(2, @balance);
select @balance;    -- 900.00

drop procedure if exists check_balance;
```

`IF EXISTS` avoids an error if the procedure is not there.

**Important:** despite its name, this procedure returns the **amount of an order**, not a bank balance. `acc_id` is compared with `orders.order_id`.

If no row matches, `bal` stays `NULL` and MySQL reports a "no data" warning. `SELECT ... INTO` raises an error if more than one row is returned.

## Corrections and Clarifications

| My note or code | Correction |
|---|---|
| Composite index: "combination should be unique" | Not required. `CREATE INDEX` allows duplicates; only `CREATE UNIQUE INDEX` enforces uniqueness. |
| A subquery "involves 2 select statements" | A common form, but there can be more, and subqueries also work inside `UPDATE` or `DELETE`. |
| `check_balance` reads `orders.amount` | For a real bank balance, read `Bank.accounts.Balance` (see below). |
| `"Max"` in double quotes | Works by default, but single quotes are the standard for strings. |

### Suggested Balance Version (not part of my practice)

```sql
use Bank;

delimiter $$

create procedure check_balance (in acc_id int, out bal decimal(10, 2))
begin
    select Balance into bal
    from accounts
    where id = acc_id;
end $$

delimiter ;
```

## Practice Questions

1. What is the difference between a subquery and a derived table?
2. What makes a subquery correlated?
3. Write a query to find orders with an amount below the average.
4. Write a query using a derived table to show each customer's total spending.
5. Create a view that shows only customer names and cities.
6. Why is a view useful for security?
7. How does a composite index differ from a unique index?
8. How can indexes affect `INSERT`, `UPDATE` and `DELETE`?
9. What is the difference between `IN` and `OUT` parameters?
10. Write a procedure that accepts a `customer_id` and returns that customer's order count.
