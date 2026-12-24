# SQL Transactions

## Introduction

A **transaction** is a group of SQL operations treated as one unit of work. In a bank transfer, money must be added to one account **and** removed from another. Saving only one of these would make the data wrong.

Transactions need a transactional storage engine such as **InnoDB** (the MySQL default).

## ACID Properties

| Property | Meaning | Bank example |
|---|---|---|
| Atomicity | All changes are kept, or all are undone | Both sides of a transfer happen, or neither |
| Consistency | Data moves from one valid state to another | A transfer does not create or lose money |
| Isolation | Concurrent transactions are controlled so they do not improperly affect each other | Others do not see your uncommitted transfer under MySQL's default level |
| Durability | Committed changes survive a crash | A confirmed transfer remains after a restart |

Consistency also depends on correct constraints and application logic.

## Autocommit

With autocommit enabled (the default), each statement is committed as soon as it succeeds.

```sql
select @@autocommit;    -- 1 means enabled, 0 means disabled

set autocommit = 0;     -- disable: changes need COMMIT
set autocommit = 1;     -- enable
```

`@@autocommit` shows the setting for the current session. Changing it from `0` to `1` commits any open transaction. `START TRANSACTION` suspends autocommit until `COMMIT` or `ROLLBACK`.

## Practice Setup

```sql
create database Bank;
use Bank;

create table accounts(
    id int primary key auto_increment,
    name varchar(30),
    Balance decimal(10,2)
);

insert into accounts (name, Balance)
values ("Max", 500000.00), ("Julia", 12000000.00), ("Baner", 3000000.35);

select * from accounts;
```

| id | name | Balance |
|---|---|---|
| 1 | Max | 500000.00 |
| 2 | Julia | 12000000.00 |
| 3 | Baner | 3000000.35 |

## START TRANSACTION and COMMIT: Money Transfer

`COMMIT` permanently saves the transaction's changes. This transfers **67 from Julia (id 2) to Max (id 1)**.

```sql
start transaction;

update accounts set balance = balance + 67 where id = 1;
update accounts set balance = balance - 67 where id = 2;

commit;
```

| name | Before | After |
|---|---|---|
| Max | 500000.00 | 500067.00 |
| Julia | 12000000.00 | 11999933.00 |

> **Real applications:** check that both accounts exist and the sender has enough money. A transaction does not check this by itself. If any step fails, the application should run `ROLLBACK`.

## ROLLBACK

> **From the reference PDF, not practised in my code.**

`ROLLBACK` cancels all uncommitted changes and ends the transaction.

```sql
start transaction;

update accounts set balance = balance - 100 where id = 1;
update accounts set balance = balance + 100 where id = 3;

rollback;    -- both updates are undone
```

It cannot undo changes that are already committed.

## SAVEPOINT and ROLLBACK TO SAVEPOINT

A **savepoint** is a marker inside a transaction. Rolling back to it undoes only the changes made after it.

```sql
start transaction;

update accounts set balance = balance + 999 where id = 1;
savepoint after_wallet_topup;

update accounts set balance = balance + 20 where id = 1;
rollback to after_wallet_topup;    -- same as ROLLBACK TO SAVEPOINT

commit;
```

| Step | Max's balance |
|---|---|
| Start (after the transfer) | 500067.00 |
| Add 999 | 501066.00 |
| Add 20 | 501086.00 |
| Roll back to savepoint | 501066.00 |
| `COMMIT` | **501066.00 saved** |

- `ROLLBACK TO` does **not** end the transaction.
- Changes made before the savepoint are still pending, not yet committed.
- `COMMIT` saves all remaining changes.

| Command | Effect | Transaction ends? |
|---|---|---|
| `COMMIT` | Saves remaining changes | Yes |
| `ROLLBACK` | Undoes all uncommitted changes | Yes |
| `ROLLBACK TO SAVEPOINT name` | Undoes changes after the savepoint | No |

> **Additional note:** some statements, such as `CREATE TABLE` or `DROP TABLE`, cause an automatic commit in MySQL.

## Practice Questions

1. What is a transaction, and why does a bank transfer need one?
2. Explain each ACID property using the `accounts` table.
3. What does `@@autocommit` show?
4. Write a transaction that transfers 500 from Julia to Baner.
5. What is the difference between `ROLLBACK` and `ROLLBACK TO SAVEPOINT`?
6. Write a transaction with two updates and undo only the second one.
7. Can `ROLLBACK` undo committed changes? Explain.
8. What should an application do if the second update of a transfer fails?
