# ORDER BY and LIMIT (MySQL)

> Personal learning notes from my MySQL practice session.
> Database used: `instagram` | Table used: `user`
> Repository path: `ai-ml-learning/03_SQL/02_SQL_Clauses/`

**Related files**

- Setup: [Fundamentals](../01_SQL_Fundamentals/01_SQL_Fundamentals.md) | Seed script: [`seed_instagram.sql`](../01_SQL_Fundamentals/seed_instagram.sql)
- Clause notes: [WHERE](./01_WHERE.md) | **ORDER BY** | [GROUP BY](./03_GROUP_BY.md) | [HAVING](./04_HAVING.md)

---

## ORDER BY and LIMIT

### Sample dataset used for expected outputs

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

### ORDER BY

Sorts the result.

| Keyword | Meaning |
|---------|---------|
| `ASC` | Smallest to largest (**default**) |
| `DESC` | Largest to smallest |

```sql
SELECT column FROM table_name
ORDER BY column ASC|DESC;
```

### LIMIT

Restricts how many rows are returned.

```sql
SELECT column FROM table_name
LIMIT n;
```

### Example from my code

```sql
SELECT name, age, followers
FROM user
WHERE age BETWEEN 20 AND 22 OR followers > 200
ORDER BY followers
LIMIT 2;
```

**Expected output (sample dataset):** all three rows pass `followers > 200`. Sorted by followers ascending: Kathrina 450, Hannah 3000, Regina 14000. `LIMIT 2` keeps the first two.

| name | age | followers |
|------|-----|-----------|
| Kathrina | 23 | 450 |
| Hannah | 24 | 3000 |

To get the **top** users instead, use `ORDER BY followers DESC`.

### Correct SQL clause order

Write clauses in this order:

```sql
SELECT   columns
FROM     table_name
WHERE    row_condition
GROUP BY column
HAVING   group_condition
ORDER BY column
LIMIT    n;
```

**Order MySQL actually processes them in:**

`FROM` > `WHERE` > `GROUP BY` > `HAVING` > `SELECT` > `ORDER BY` > `LIMIT`

This explains why `WHERE` cannot use aggregates (groups do not exist yet) and why `HAVING` can.

---

## Concepts to Remember

- `ORDER BY` defaults to `ASC`.
- `LIMIT n` keeps only the first `n` rows of the (sorted) result.
- Clause order: `SELECT, FROM, WHERE, GROUP BY, HAVING, ORDER BY, LIMIT`.
- Execution order: `FROM, WHERE, GROUP BY, HAVING, SELECT, ORDER BY, LIMIT`.

---

## Practice Questions

Based on the `instagram` database. Questions only, no solutions.

1. Write a query to display the top 3 users with the most `followers`.