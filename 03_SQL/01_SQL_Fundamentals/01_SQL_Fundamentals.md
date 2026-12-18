# SQL Fundamentals (MySQL)

> Personal learning notes from my MySQL practice session.
> Database used: `instagram` | Tables used: `user`, `post`
> Repository path: `ai-ml-learning/03_SQL/01_SQL_Fundamentals/`

**Related files**

- Seed script: [`seed_instagram.sql`](./seed_instagram.sql)
- Next: [WHERE](../02_SQL_Clauses/01_WHERE.md) | [ORDER BY](../02_SQL_Clauses/02_ORDER_BY.md) | [GROUP BY](../02_SQL_Clauses/03_GROUP_BY.md) | [HAVING](../02_SQL_Clauses/04_HAVING.md)

---

## Table of Contents

1. [Introduction](#1-introduction)
2. [Database and Table Creation](#2-database-and-table-creation)
3. [SQL Constraints](#3-sql-constraints)
4. [Data Manipulation](#4-data-manipulation)
5. [ALTER TABLE](#5-alter-table)
6. [DELETE vs TRUNCATE vs DROP](#6-delete-vs-truncate-vs-drop)
7. [Errors and Lessons Learned](#7-errors-and-lessons-learned)
8. [Practice Questions](#8-practice-questions)
9. [Learning Summary](#9-learning-summary)

---

## 1. Introduction

### What I learned today

I practised the basics of MySQL by building a small Instagram-style database. I created tables, added rules (constraints), changed data and table structure, and then wrote queries to filter, group and summarise data. This file covers the fundamentals: tables, constraints, data changes and table changes.

### Learning objectives

- Create a database and tables with proper constraints.
- Insert, update and delete data safely.
- Change a table's structure using `ALTER TABLE`.
- Understand the difference between `DELETE`, `TRUNCATE` and `DROP`.
- Understand the errors that can happen and why.

### Database and tables used

| Item | Name | Purpose |
|------|------|---------|
| Database | `instagram` | Holds all practice tables |
| Table 1 | `user` | Stores user profile data (parent table) |
| Table 2 | `post` | Stores posts written by users (child table) |

**Relationship:** one user can have many posts. `post.user_id` points to `user.user_id`.

### Important note about my script

My original practice script contains `DROP TABLE` and `TRUNCATE TABLE` in the middle, and later queries still use the `user` table. If that file is run top to bottom in one go, every query after `DROP TABLE user` fails with **Error 1146 (table doesn't exist)**.

So the exact output of the later queries depends on how and when the table was re-created. For that reason:

- Outputs for the early steps (insert, update, delete) are traced from the script's actual order.
- Outputs for the later queries (in the clause files linked above) are calculated on a **stated sample dataset**: users 6-8 only (Kathrina, Hannah, Regina). They are expected results for that dataset, not a record of what my screen showed.

### Reproducing the database cleanly

[`seed_instagram.sql`](./seed_instagram.sql) fixes the ordering problem. It:

- creates the `instagram` database, `user` and `post` tables and all constraints,
- inserts `Mikkle`, `Ulrich`, `Martha`, `Noah`, `jonas`, `Kathrina`, `Hannah`, `Regina` and the three `post` rows,
- keeps parent-before-child insert order,
- keeps every `DROP` and `TRUNCATE` in a commented teardown section at the bottom.

Note: the seed holds **all 8 users**, while the expected outputs in the clause files use users 6-8 only. The seed has an optional commented section to reproduce that exact dataset.

---

## 2. Database and Table Creation

### CREATE DATABASE

Creates a new database (a container for tables).

```sql
CREATE DATABASE IF NOT EXISTS instagram;
```

- `IF NOT EXISTS` avoids an error if the database already exists.

### USE

Selects the database that following commands will work on.

```sql
USE instagram;
```

- Without `USE`, every table name must be written as `database.table` (for example `instagram.user`).

### CREATE TABLE

Creates a table with columns, data types and constraints.

**Syntax**

```sql
CREATE TABLE table_name (
    column1 datatype constraint,
    column2 datatype constraint,
    ...
);
```

**From my code: `user` table**

```sql
CREATE TABLE user (
    user_id   INT PRIMARY KEY,
    name      VARCHAR(30) NOT NULL,
    email     VARCHAR(50) UNIQUE,
    age       INT,
    followers INT DEFAULT 0,
    following INT DEFAULT 0,
    CONSTRAINT CHECK (age >= 18)
);
```

**From my code: `post` table**

```sql
CREATE TABLE post (
    id      INT PRIMARY KEY,
    content VARCHAR(50) UNIQUE,
    user_id INT,
    FOREIGN KEY (user_id) REFERENCES user(user_id)
);
```

**Create the parent table first.** `post` refers to `user`, so `user` must exist before `post` is created.

---

## 3. SQL Constraints

Constraints are **rules on columns** that keep data correct and consistent.

| Constraint | Used in my code on |
|------------|--------------------|
| PRIMARY KEY | `user.user_id`, `post.id` |
| NOT NULL | `user.name` |
| UNIQUE | `user.email`, `post.content` |
| DEFAULT | `user.followers`, `user.following` |
| CHECK | `user.age` |
| FOREIGN KEY | `post.user_id` |

### 3.1 PRIMARY KEY

**Definition:** A column (or set of columns) that uniquely identifies each row.

**Why used:** So every row can be found and referred to without confusion.

**Syntax**

```sql
column_name datatype PRIMARY KEY
```

**Example from my code**

```sql
user_id INT PRIMARY KEY
```

**Important points**

- Values must be **unique** and **cannot be NULL**.
- A table can have only **one** primary key.
- It is the usual target of a foreign key.

### 3.2 NOT NULL

**Definition:** The column must always have a value.

**Why used:** For data that is compulsory, like a user's name.

**Syntax**

```sql
column_name datatype NOT NULL
```

**Example from my code**

```sql
name VARCHAR(30) NOT NULL
```

**Important points**

- Inserting a row without `name` (and no default) is rejected.
- `NULL` means "unknown or missing". It is not the same as `0` or an empty string.

### 3.3 UNIQUE

**Definition:** No two rows can have the same value in this column.

**Why used:** To stop duplicates, like two accounts with the same email.

**Syntax**

```sql
column_name datatype UNIQUE
```

**Example from my code**

```sql
email VARCHAR(50) UNIQUE
```

```sql
-- post.content is also unique, so two posts cannot have the same text
content VARCHAR(50) UNIQUE
```

**Important points**

- A table can have **many** UNIQUE columns (but only one primary key).
- In MySQL, a UNIQUE column **can store multiple NULL values**, because NULLs are not considered equal to each other.
- Inserting a duplicate gives **Error 1062 (Duplicate entry)**.

### 3.4 DEFAULT

**Definition:** A value that is used automatically when no value is given.

**Why used:** To avoid NULLs and save typing for common values.

**Syntax**

```sql
column_name datatype DEFAULT value
```

**Example from my code**

```sql
followers INT DEFAULT 0,
following INT DEFAULT 0
```

When I inserted `jonas` without `followers` and `following`, both columns received `0`.

```sql
INSERT INTO user (user_id, name, email, age)
VALUES (5, 'jonas', 'jonas@gmail.com', 23);
```

**Important points**

- `DEFAULT` only works when the column is **left out** of the `INSERT` (or `DEFAULT` is written explicitly).
- If I insert `NULL` explicitly, the default is **not** used.

### 3.5 CHECK

**Definition:** A condition that every row must satisfy.

**Why used:** To block invalid data, like users below 18 years.

**Syntax**

```sql
CONSTRAINT [name] CHECK (condition)
```

**Example from my code**

```sql
CONSTRAINT CHECK (age >= 18)
```

**Important points**

- Rows that break the condition are rejected with **Error 3819 (Check constraint is violated)**.
- MySQL **enforces** CHECK only from **version 8.0.16**. In older versions it is accepted but silently ignored.
- Because I did not give a name, MySQL generates one automatically (like `user_chk_1`).
- A named version is easier to manage later:

```sql
CONSTRAINT chk_user_age CHECK (age >= 18)
```

### 3.6 FOREIGN KEY

**Definition:** A column in the child table that refers to the primary key of the parent table.

**Why used:** To keep tables linked and avoid "orphan" rows (a post whose user does not exist).

**Syntax**

```sql
FOREIGN KEY (child_column) REFERENCES parent_table(parent_column)
```

**Example from my code**

```sql
FOREIGN KEY (user_id) REFERENCES user(user_id)
```

Here `post` is the **child** and `user` is the **parent**.

| Post `id` | `content` | `user_id` | Belongs to |
|-----------|-----------|-----------|------------|
| 101 | AI/ML Roadmap | 2 | Ulrich |
| 102 | Doomsday | 1 | Mikkle |
| 103 | SQL_learning | 4 | Noah |

**Important points**

- A post can only be inserted if its `user_id` exists in `user`.
- A parent row **cannot be deleted** while child rows refer to it (default behaviour is `RESTRICT`).
- The foreign key column itself may hold `NULL`, unless it is marked `NOT NULL`.
- The parent column should be a primary key or unique key.

---

## 4. Data Manipulation

### 4.1 INSERT INTO

Adds new rows to a table.

**Syntax**

```sql
INSERT INTO table_name (col1, col2, ...)
VALUES (v1, v2, ...),
       (v1, v2, ...);
```

**Example from my code**

```sql
INSERT INTO user (user_id, name, email, age, followers, following)
VALUES
(1, 'Mikkle', 'mikkle@gmail.com', 19, 200, 350),
(2, 'Ulrich',  'ulrich@yahoo.in',  20, 300, 1000),
(3, 'Martha',  'martha@email.com', 21, 2000, 400),
(4, 'Noah',    'noah@gmail.com',   22, 743, 790);
```

**Table after insert**

| user_id | name | email | age | followers | following |
|---------|------|-------|-----|-----------|-----------|
| 1 | Mikkle | mikkle@gmail.com | 19 | 200 | 350 |
| 2 | Ulrich | ulrich@yahoo.in | 20 | 300 | 1000 |
| 3 | Martha | martha@email.com | 21 | 2000 | 400 |
| 4 | Noah | noah@gmail.com | 22 | 743 | 790 |

**Important points**

- Multiple rows can be inserted in one statement.
- Insert into the **parent table first**, then the child table (`user` before `post`).
- Text values should use **single quotes** (`'text'`). MySQL also accepts double quotes by default (I used them in my script), but single quotes are the standard and always work.

### 4.2 UPDATE

Changes existing rows.

**Syntax**

```sql
UPDATE table_name
SET col1 = value1, col2 = value2
WHERE condition;
```

**Example from my code**

```sql
UPDATE user
SET followers = 0, following = 0
WHERE age < 21;
```

**Expected behaviour:** rows where `age < 21` are Mikkle (19) and Ulrich (20). Their `followers` and `following` become `0`.

| user_id | name | age | followers | following |
|---------|------|-----|-----------|-----------|
| 1 | Mikkle | 19 | **0** | **0** |
| 2 | Ulrich | 20 | **0** | **0** |
| 3 | Martha | 21 | 2000 | 400 |
| 4 | Noah | 22 | 743 | 790 |

**Important points**

- **Always use WHERE.** Without it, every row is updated.
- Several columns can be changed in one `SET`.
- Update on a non-key column needs safe update mode to be off (see [Section 7.3](#73-safe-update-mode)).

### 4.3 DELETE

Removes rows from a table.

**Syntax**

```sql
DELETE FROM table_name
WHERE condition;
```

**Example from my code**

```sql
DELETE FROM instagram.user
WHERE user_id = 4;
```

**Expected behaviour (traced from my data):** this delete is **rejected**. Noah (`user_id = 4`) is referenced by post `103`, so MySQL blocks the delete with a foreign key error. The `user` table still has 4 rows.

*(This was identified by code inspection. See [Section 7.1](#71-foreign-key-violation-when-deleting-a-parent-row) for the corrected approach.)*

**Important points**

- **Always use WHERE.** Without it, all rows are deleted.
- `instagram.user` means `database.table`. It works even without `USE`.
- A parent row cannot be deleted while child rows still point to it.

---

## 5. ALTER TABLE

`ALTER TABLE` changes the **structure** of an existing table.

### 5.1 ADD COLUMN

```sql
ALTER TABLE table_name
ADD COLUMN column_name datatype [constraint];
```

```sql
ALTER TABLE user
ADD COLUMN city VARCHAR(50) DEFAULT 'Miami';
```

- Existing rows also receive the default value.
- In my first attempt I wrote `"Miaami"` (a spelling mistake in the default value). It did not cause an error, but it stored wrong data, so I dropped the column. The correct value is `'Miami'`.

### 5.2 DROP COLUMN

```sql
ALTER TABLE table_name
DROP COLUMN column_name;
```

```sql
ALTER TABLE user
DROP COLUMN city;
```

- The column **and all its data** are permanently removed.

### 5.3 CHANGE COLUMN

Renames a column **and** redefines it.

```sql
ALTER TABLE table_name
CHANGE COLUMN old_name new_name datatype [constraints];
```

```sql
ALTER TABLE user
CHANGE COLUMN followers subs BIGINT DEFAULT 10;
```

### 5.4 MODIFY COLUMN

Changes the **definition** of a column but keeps its name.

```sql
ALTER TABLE table_name
MODIFY COLUMN column_name new_datatype [constraints];
```

```sql
ALTER TABLE user
MODIFY subs INT DEFAULT 0;
```

### CHANGE vs MODIFY in MySQL

| Point | CHANGE COLUMN | MODIFY COLUMN |
|-------|---------------|---------------|
| Renames the column | Yes | No |
| Changes datatype or constraints | Yes | Yes |
| Column name written | **Twice** (old, then new) | **Once** |
| Typical use | Rename (and optionally redefine) | Only redefine |

**Important points**

- Both commands **replace the full column definition**. Anything not written again (like `NOT NULL` or `DEFAULT`) is lost. Always rewrite the full definition.
- Even to rename only, `CHANGE` needs the datatype again.
- Changing to a smaller type (for example `BIGINT` to `INT`) can fail or cut data if existing values do not fit.
- After `CHANGE COLUMN followers subs ...`, the old name `followers` no longer exists. Queries must use `subs` until it is renamed back.

In my script I renamed the column back later:

```sql
ALTER TABLE user
CHANGE COLUMN subs followers INT DEFAULT 0;
```

### 5.5 RENAME TABLE

Two ways in MySQL:

```sql
ALTER TABLE old_name RENAME TO new_name;
-- or
RENAME TABLE old_name TO new_name;
```

From my code:

```sql
ALTER TABLE user RENAME TO insta_user;
ALTER TABLE insta_user RENAME TO user;
```

- I renamed the table and then renamed it back to `user`.
- Data and constraints stay unchanged. In InnoDB, foreign keys that point to the table follow the new name.

---

## 6. DELETE vs TRUNCATE vs DROP

In my script, I ran these at the end:

```sql
DROP TABLE post;
TRUNCATE TABLE user;
DROP TABLE user;
```

| Feature | DELETE | TRUNCATE | DROP |
|---------|--------|----------|------|
| Purpose | Remove selected or all rows | Remove all rows quickly | Remove the whole table |
| Type | DML | DDL | DDL |
| `WHERE` allowed | Yes | No | No |
| Table structure stays | Yes | Yes | **No** (table is gone) |
| Data removed | Chosen rows | All rows | All rows and structure |
| Rollback inside a transaction | Yes | No (implicit commit) | No (implicit commit) |
| `AUTO_INCREMENT` counter | Not reset | Reset | Table removed |
| Speed on large tables | Slower | Faster | Fast |
| Blocked by foreign keys | Only if child rows exist | Fails if the table is **referenced** by a foreign key | Fails if referenced by another table's foreign key |

**Simple memory aid**

- `DELETE` = remove some or all rows, table stays.
- `TRUNCATE` = empty the table, structure stays.
- `DROP` = destroy the table itself.

**Order matters in my script:** `post` (child) was dropped **before** `user` (parent). That is why `TRUNCATE` and `DROP` on `user` could work. Truncating a table that is referenced by another table's foreign key gives an error in MySQL, even when the child table is empty.

**Redundant step:** `TRUNCATE TABLE user` right before `DROP TABLE user` is not needed. `DROP` already removes everything. (Identified by code inspection.)

---

## 7. Errors and Lessons Learned

**How to read this section:** I label each item either as **Identified by code inspection** (I reviewed the script and found the issue or an expected error) or as a general lesson. Items below are not claims about error messages I saw on screen.

Clause-related lessons are in their own files: the city update range gap is in [WHERE](../02_SQL_Clauses/01_WHERE.md#error-and-lesson-gap-in-the-city-update-ranges) and the redundant filtering is in [HAVING](../02_SQL_Clauses/04_HAVING.md#error-and-lesson-redundant-filtering).

### 7.1 Foreign key violation when deleting a parent row

**Identified by code inspection.**

```sql
DELETE FROM instagram.user
WHERE user_id = 4;
```

- Post `103` has `user_id = 4`, so Noah still has a post.
- MySQL rejects the delete with **Error 1451 (Cannot delete or update a parent row: a foreign key constraint fails)**.

**Corrected version:** delete the child row first, then the parent.

```sql
DELETE FROM post WHERE id = 103;
DELETE FROM user WHERE user_id = 4;
```

**Lesson:** delete child rows before parent rows. The reverse order applies to inserts: parent first, child second.

### 7.2 The opposite foreign key error: inserting a child with no parent

**General lesson (not from my code).** This would fail:

```sql
INSERT INTO post (id, content, user_id)
VALUES (104, 'Hello', 99);   -- no user with user_id = 99
```

MySQL gives **Error 1452 (Cannot add or update a child row)**.

### 7.3 Safe update mode

My script contains:

```sql
SET sql_safe_updates = 0;
```

- Safe update mode is a MySQL Workbench protection. When it is on, `UPDATE` and `DELETE` are rejected unless the `WHERE` uses a **key column** (like a primary key). The error is **Error 1175**.
- My update used `WHERE age < 21`. `age` is not a key column, so it would be blocked while safe mode is on. This line in my script is the fix for that.
- This setting applies to the current session only.

**Lesson:** turning it off removes a safety net. Turn it back on after practice:

```sql
SET sql_safe_updates = 1;
```

### 7.4 Running queries after the table was dropped

**Identified by code inspection.**

```sql
DROP TABLE user;

SELECT name, age, followers   -- fails: the table no longer exists
FROM user
...
```

- Result: **Error 1146 (Table 'instagram.user' doesn't exist)**. Later `INSERT` and `ALTER` statements on `user` fail the same way.
- **Fix:** move destructive commands (`TRUNCATE`, `DROP`) to the end of a practice file, or run `CREATE TABLE` again before using the table. This is how [`seed_instagram.sql`](./seed_instagram.sql) is built: teardown is commented out at the bottom.

### 7.5 Wrong column name after renaming

**Identified by code inspection.** After:

```sql
ALTER TABLE user
CHANGE COLUMN followers subs BIGINT DEFAULT 10;
```

the column `followers` no longer exists. A query such as `SELECT followers FROM user;` would give **Error 1054 (Unknown column 'followers')**. The name `subs` must be used until the column is renamed back.

### 7.6 Truncating a parent table

**Lesson from the order in my script.** `TRUNCATE TABLE user` works only because `post` was dropped first. Truncating a table that a foreign key refers to fails with **Error 1701**, even when the child table is empty.

### 7.7 Spelling mistake in a default value

**Identified by code inspection.** `DEFAULT "Miaami"` stored a misspelled city name. It causes no SQL error, but it would give wrong data and wrong `WHERE city = 'Miami'` results. Corrected:

```sql
ALTER TABLE user
ADD COLUMN city VARCHAR(50) DEFAULT 'Miami';
```

### 7.8 CHECK constraint violation

**General lesson (not from my code).** This would be rejected because the age is below 18:

```sql
INSERT INTO user (user_id, name, email, age)
VALUES (9, 'Test', 'test@gmail.com', 17);
```

MySQL gives **Error 3819 (Check constraint 'user_chk_1' is violated)** on MySQL 8.0.16 or later.

### 7.9 Duplicate value in a UNIQUE column

**General lesson (not from my code).** Inserting a second user with `'mikkle@gmail.com'` fails with **Error 1062 (Duplicate entry)**.

---

## 8. Practice Questions

Based on the `instagram` database (`user` and `post` tables). Questions only, no solutions.

1. Write the statement that adds a column `bio` of type `VARCHAR(100)` to the `user` table, and then the statement that changes its size to `VARCHAR(150)`.

The other practice questions are in the clause files: [WHERE](../02_SQL_Clauses/01_WHERE.md#practice-questions), [ORDER BY](../02_SQL_Clauses/02_ORDER_BY.md#practice-questions), [GROUP BY](../02_SQL_Clauses/03_GROUP_BY.md#practice-questions), [HAVING](../02_SQL_Clauses/04_HAVING.md#practice-questions).

---

## 9. Learning Summary

**Concepts covered**

- Creating a database and tables with `CREATE DATABASE`, `USE` and `CREATE TABLE`.
- Constraints: `PRIMARY KEY`, `NOT NULL`, `UNIQUE`, `DEFAULT`, `CHECK`, `FOREIGN KEY`.
- Data manipulation with `INSERT`, `UPDATE` and `DELETE`.
- Changing table structure: `ADD COLUMN`, `DROP COLUMN`, `CHANGE COLUMN`, `MODIFY COLUMN`, `RENAME`.
- The difference between `DELETE`, `TRUNCATE` and `DROP`.

**Concepts to remember**

- A **primary key** is unique and never NULL. One per table.
- **UNIQUE** blocks duplicates. A table can have many, and MySQL allows several NULLs in it.
- **DEFAULT** is used only when the column is left out of the `INSERT`.
- **CHECK** is enforced from MySQL 8.0.16.
- A **foreign key** links child to parent. Insert parent first, delete child first.
- **Always** use `WHERE` with `UPDATE` and `DELETE`.
- `CHANGE` renames and redefines. `MODIFY` only redefines. Both need the full definition.
- `DELETE` removes rows, `TRUNCATE` empties the table, `DROP` removes the table.
- Put destructive commands (`DROP`, `TRUNCATE`) at the end of a script.
- Use single quotes for text values.

**What I learned**

- Constraints protect data quality, and a foreign key controls the order in which rows can be inserted and deleted.
- Structure changes (`ALTER`) and data changes (`UPDATE`, `DELETE`) are different, and some of them cannot be undone.
- The order of statements in a script matters. Destructive commands placed in the middle can break everything after them.
- Reading a script carefully can reveal errors (foreign key violation, missing table) before they are even run.

**Next steps:** joins between `user` and `post`, and more practice with grouping and filtering.