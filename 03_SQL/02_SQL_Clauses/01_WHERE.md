# WHERE Clause and Operators (MySQL)

> Personal learning notes from my MySQL practice session.
> Database used: `instagram` | Table used: `user`
> Repository path: `ai-ml-learning/03_SQL/02_SQL_Clauses/`

**Related files**

- Setup: [Fundamentals](../01_SQL_Fundamentals/01_SQL_Fundamentals.md) | Seed script: [`seed_instagram.sql`](../01_SQL_Fundamentals/seed_instagram.sql)
- Clause notes: **WHERE** | [ORDER BY](./02_ORDER_BY.md) | [GROUP BY](./03_GROUP_BY.md) | [HAVING](./04_HAVING.md)

---

## WHERE Clause and Operators

`WHERE` filters **individual rows** before any grouping happens.

**Syntax**

```sql
SELECT columns
FROM table_name
WHERE condition;
```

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

### Comparison operators

| Operator | Meaning |
|----------|---------|
| `=` | Equal to |
| `!=` or `<>` | Not equal to |
| `>` | Greater than |
| `<` | Less than |
| `>=` | Greater than or equal to |
| `<=` | Less than or equal to |

```sql
SELECT name, age
FROM user
WHERE age < 23;
```

**Expected output (sample dataset):** no row has age below 23, so the result is an **empty set**.

### BETWEEN

Checks a range. **Both ends are included.**

```sql
SELECT name, followers
FROM user
WHERE followers BETWEEN 500 AND 3000;
```

| name | followers |
|------|-----------|
| Hannah | 3000 |

- Kathrina (450) is below the range. Regina (14000) is above it.
- Hannah's 3000 is included because the end value counts.
- `BETWEEN 500 AND 3000` is the same as `followers >= 500 AND followers <= 3000`.

### IN

Checks whether a value matches any value in a list. It is a shorter form of many `OR` conditions.

```sql
SELECT name, city
FROM user
WHERE city IN ('New York', 'Miami');
```

| name | city |
|------|------|
| Kathrina | Miami |

```sql
SELECT name, city
FROM user
WHERE city IN ('Miami', 'WDC');
```

| name | city |
|------|------|
| Kathrina | Miami |
| Hannah | WDC |
| Regina | WDC |

### AND and OR

| Operator | Result is true when |
|----------|---------------------|
| `AND` | **Both** conditions are true |
| `OR` | **At least one** condition is true |

```sql
SELECT name, age, followers
FROM user
WHERE age BETWEEN 20 AND 22 OR followers > 200;
```

- `age BETWEEN 20 AND 22` matches no one in the sample dataset.
- `followers > 200` matches all three rows (450, 3000, 14000).
- Because of `OR`, a row only needs one condition to qualify.

**Important points**

- `AND` is evaluated before `OR`. Use brackets when mixing them, for example `WHERE (a OR b) AND c`.
- `WHERE` cannot use aggregate functions like `SUM()` or `COUNT()`. That is what `HAVING` is for.

---

## WHERE vs HAVING: Quick Reference

| Point | WHERE | HAVING |
|-------|-------|--------|
| Filters | Individual **rows** | **Groups** |
| Runs | **Before** `GROUP BY` | **After** `GROUP BY` |
| Aggregate functions allowed | No | Yes |
| Can be used without `GROUP BY` | Yes | Usually used with `GROUP BY` |
| Reduces | Rows going into the groups | Groups going into the result |

**Rule of thumb:** use `WHERE` for conditions on normal columns, and `HAVING` for conditions on aggregate results.

Full explanation and combined examples: [HAVING](./04_HAVING.md).

---

## Error and Lesson: Gap in the City Update Ranges

**Identified by code inspection.**

```sql
UPDATE user SET city = 'New York' WHERE age BETWEEN 19 AND 22;
UPDATE user SET city = 'WDC'      WHERE age BETWEEN 24 AND 25;
```

- Users aged **23** are in neither range, so they keep the default `'Miami'`.
- If that is not the intention, add a condition for age 23 or widen a range.

---

## Concepts to Remember

- `BETWEEN` includes both end values.
- `AND` runs before `OR`. Use brackets.
- `WHERE` filters rows before grouping. It cannot use aggregate functions.
- Always use `WHERE` with `UPDATE` and `DELETE`.

---

## Practice Questions

Based on the `instagram` database. Questions only, no solutions.

1. Write a query to display the `name` and `email` of all users who are older than 21.
2. Write a query to show all users whose `followers` are between 1000 and 5000.
3. Write a query to display the `name` and `city` of users who live in either `'WDC'` or `'New York'`.