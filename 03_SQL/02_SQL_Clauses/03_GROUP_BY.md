# Aggregate Functions and GROUP BY (MySQL)

> Personal learning notes from my MySQL practice session.
> Database used: `instagram` | Table used: `user`
> Repository path: `ai-ml-learning/03_SQL/02_SQL_Clauses/`

**Related files**

- Setup: [Fundamentals](../01_SQL_Fundamentals/01_SQL_Fundamentals.md) | Seed script: [`seed_instagram.sql`](../01_SQL_Fundamentals/seed_instagram.sql)
- Clause notes: [WHERE](./01_WHERE.md) | [ORDER BY](./02_ORDER_BY.md) | **GROUP BY** | [HAVING](./04_HAVING.md)

---

## Sample dataset used for expected outputs

My original practice script contains `DROP TABLE` and `TRUNCATE TABLE` in the middle, and later queries still use the `user` table. Run top to bottom, they fail with **Error 1146 (table doesn't exist)**. So the exact output depends on how the table was re-created.

For that reason I calculate expected outputs on the rows the script inserts after the drop. This assumes the `user` table was re-created with the same structure and contains **only these three rows**, after the `city` updates:

| user_id | name | age | followers | following | city |
|---------|------|-----|-----------|-----------|------|
| 6 | Kathrina | 23 | 450 | 582 | Miami |
| 7 | Hannah | 24 | 3000 | 20 | WDC |
| 8 | Regina | 25 | 14000 | 2500 | WDC |

How the `city` values are formed (this is how the script's logic works on these rows):

- The column `city` is added with default `'Miami'`, so all existing rows start as Miami.
- `age BETWEEN 19 AND 22` sets `'New York'`. No row in this dataset matches.
- `age BETWEEN 24 AND 25` sets `'WDC'`. Hannah (24) and Regina (25) match.
- Kathrina is 23, which falls in neither range, so she keeps `'Miami'`.

If the real table also held other rows, results would differ.

**Using the seed script:** [`seed_instagram.sql`](../01_SQL_Fundamentals/seed_instagram.sql) creates all 8 users (1-8), not only these three. Query results on the full seed would therefore differ from the outputs below, and they are not calculated in these notes. To get exactly this dataset, run the optional commented section 6 of the seed script (it deletes posts first, then users 1-5).

---

## Aggregate Functions

Aggregate functions take **many rows** and return **one value**.

| Function | Returns |
|----------|---------|
| `COUNT()` | Number of rows |
| `SUM()` | Total of values |
| `AVG()` | Average of values |
| `MAX()` | Largest value |
| `MIN()` | Smallest value |

**Important points**

- `COUNT(*)` counts all rows. `COUNT(column)` counts only rows where that column is **not NULL**.
- `SUM`, `AVG`, `MAX` and `MIN` ignore NULL values.
- `AVG()` on an `INT` column returns a decimal such as `23.0000` in MySQL.
- `MIN()` was **not used** in my script. It works like `MAX()` but returns the smallest value.

### SUM() and AVG()

From my code:

```sql
SELECT SUM(followers), AVG(following)
FROM user
WHERE age > 22;
```

**Expected output (sample dataset):** all three rows have age above 22.

- `SUM(followers)` = 450 + 3000 + 14000 = 17450
- `AVG(following)` = (582 + 20 + 2500) / 3 = 1034

| SUM(followers) | AVG(following) |
|----------------|----------------|
| 17450 | 1034.0000 |

### MAX()

From my code (used with `GROUP BY` in the next section):

```sql
SELECT city, MAX(followers)
FROM user
WHERE age > 22
GROUP BY city;
```

### COUNT()

From my code (used with `GROUP BY` and `HAVING`, see [HAVING](./04_HAVING.md)):

```sql
SELECT city, COUNT(*) AS total_users
FROM user
GROUP BY city
HAVING COUNT(*) > 1;
```

---

## GROUP BY Clause

### What GROUP BY does

`GROUP BY` collects rows that have the **same value** in a column into one group. Aggregate functions then work on **each group separately**.

### Why grouping is required

An aggregate function without `GROUP BY` gives one result for the whole table. To get one result **per city**, **per user** and so on, the rows must be grouped.

**Syntax**

```sql
SELECT column, AGGREGATE_FUNCTION(column)
FROM table_name
GROUP BY column;
```

### Example from my code

```sql
SELECT city, MAX(followers)
FROM user
WHERE age > 22
GROUP BY city;
```

**Expected output (sample dataset):**

| city | MAX(followers) |
|------|----------------|
| Miami | 450 |
| WDC | 14000 |

**Step by step**

1. `WHERE age > 22` keeps all three rows.
2. `GROUP BY city` makes two groups: Miami (Kathrina) and WDC (Hannah, Regina).
3. `MAX(followers)` finds the largest value in each group: 450 and 14000.

### ONLY_FULL_GROUP_BY notes

- Every column in `SELECT` must be either in `GROUP BY` or inside an aggregate function. This is required by MySQL's default `ONLY_FULL_GROUP_BY` mode.
- In `SELECT city, MAX(followers) ... GROUP BY city`, `city` is in `GROUP BY` and `followers` is inside `MAX()`, so the query is valid.
- The order of groups in the output is **not guaranteed** unless `ORDER BY` is used.

---

## Concepts to Remember

- Aggregate functions turn many rows into one value.
- Every non-aggregated column in `SELECT` must appear in `GROUP BY`.
- `COUNT(*)` counts rows. `COUNT(column)` skips NULLs.
- `GROUP BY` output order is not guaranteed without `ORDER BY`.
- `WHERE` runs before grouping. To filter groups, use [HAVING](./04_HAVING.md).

---

## Practice Questions

Based on the `instagram` database. Questions only, no solutions.

1. Write a query to find the total number of users in the `user` table.
2. Write a query to find the highest and lowest `age` among all users.
3. Write a query to find the average number of `followers` for each `city`.
4. Write a query to find the cities that have more than 2 users aged above 20, showing the city and the user count.