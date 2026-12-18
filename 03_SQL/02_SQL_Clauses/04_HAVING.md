# HAVING Clause and WHERE vs HAVING (MySQL)

> Personal learning notes from my MySQL practice session.
> Database used: `instagram` | Table used: `user`
> Repository path: `ai-ml-learning/03_SQL/02_SQL_Clauses/`

**Related files**

- Setup: [Fundamentals](../01_SQL_Fundamentals/01_SQL_Fundamentals.md) | Seed script: [`seed_instagram.sql`](../01_SQL_Fundamentals/seed_instagram.sql)
- Clause notes: [WHERE](./01_WHERE.md) | [ORDER BY](./02_ORDER_BY.md) | [GROUP BY](./03_GROUP_BY.md) | **HAVING**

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

## HAVING Clause

### Purpose

`HAVING` filters **groups** after `GROUP BY` has created them. It is used when the condition contains an **aggregate function**. For grouping basics, see [GROUP BY](./03_GROUP_BY.md).

### How it works with GROUP BY

```sql
SELECT column, AGGREGATE_FUNCTION(column)
FROM table_name
GROUP BY column
HAVING AGGREGATE_CONDITION;
```

### Examples from my code

**Cities with more than one user**

```sql
SELECT city, COUNT(*)
FROM user
GROUP BY city
HAVING COUNT(*) > 1;
```

| city | COUNT(*) |
|------|----------|
| WDC | 2 |

**Cities where average followers are above 1000**

```sql
SELECT city, AVG(followers)
FROM user
GROUP BY city
HAVING AVG(followers) > 1000;
```

| city | AVG(followers) |
|------|----------------|
| WDC | 8500.0000 |

- Miami's average is 450, so it is removed. WDC's average is (3000 + 14000) / 2 = 8500.

**Cities where the oldest user is above 23**

```sql
SELECT city, MAX(age)
FROM user
GROUP BY city
HAVING MAX(age) > 23;
```

| city | MAX(age) |
|------|----------|
| WDC | 25 |

**Maximum followers above 1000, with average age**

```sql
SELECT city, AVG(age) AS average_age,
       MAX(followers) AS max_followers
FROM user
GROUP BY city
HAVING MAX(followers) > 1000;
```

| city | average_age | max_followers |
|------|-------------|---------------|
| WDC | 24.5000 | 14000 |

**Important points**

- `HAVING` runs **after** `GROUP BY`, so it can use aggregates.
- A column alias (like `total_users`) can be used in `HAVING` in MySQL, but repeating the aggregate expression is the clearer and more portable habit.

---

## WHERE vs HAVING

| Point | WHERE | HAVING |
|-------|-------|--------|
| Filters | Individual **rows** | **Groups** |
| Runs | **Before** `GROUP BY` | **After** `GROUP BY` |
| Aggregate functions allowed | No | Yes |
| Can be used without `GROUP BY` | Yes | Usually used with `GROUP BY` |
| Reduces | Rows going into the groups | Groups going into the result |

### Using both together

From my code:

```sql
SELECT city, SUM(followers)
FROM user
WHERE age > 21
GROUP BY city
HAVING SUM(followers) > 1000;
```

| city | SUM(followers) |
|------|----------------|
| WDC | 17000 |

**How it runs**

1. `WHERE age > 21` removes rows with age 21 or less (none in the sample dataset).
2. `GROUP BY city` makes the groups.
3. `SUM(followers)` is calculated for each group: Miami = 450, WDC = 17000.
4. `HAVING SUM(followers) > 1000` keeps only WDC.

Another example from my code:

```sql
SELECT city, COUNT(*)
FROM user
WHERE age > 20
GROUP BY city
HAVING COUNT(*) > 1;
```

| city | COUNT(*) |
|------|----------|
| WDC | 2 |

**Rule of thumb:** use `WHERE` for conditions on normal columns, and `HAVING` for conditions on aggregate results.

---

## Error and Lesson: Redundant Filtering

**Identified by code inspection.**

```sql
SELECT city, AVG(age), MAX(followers), MAX(following)
FROM user
WHERE followers > 200
GROUP BY city
HAVING MAX(followers) > 200;
```

- `WHERE followers > 200` already removes every row with 200 followers or fewer.
- So the remaining rows always have `MAX(followers) > 200`, and the `HAVING` condition can never remove a group.
- **Corrected idea:** use a `HAVING` threshold that actually filters, such as `HAVING MAX(followers) > 1000`, or drop the `HAVING` if it is not needed.

---

## Concepts to Remember

- `WHERE` filters rows before grouping. `HAVING` filters groups after grouping.
- `HAVING` can use aggregate functions. `WHERE` cannot.
- Use `WHERE` and `HAVING` together: `WHERE` narrows rows first, `HAVING` then filters the groups.
- A `HAVING` condition that `WHERE` already guarantees is redundant.

---

## Practice Questions

Based on the `instagram` database. Questions only, no solutions.

1. Write a query to list the cities that have an average `age` greater than 22.