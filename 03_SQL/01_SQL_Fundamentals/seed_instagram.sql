-- =============================================================================
-- File    : ai-ml-learning/03_SQL/01_SQL_Fundamentals/seed_instagram.sql
-- Purpose : Clean, runnable seed for the `instagram` practice database.
--           Creates database, `user` and `post` tables, constraints and sample rows.
-- Requires: MySQL 8.0.16+ (CHECK constraints are enforced from this version).
-- Run     : mysql -u <your_user> -p < seed_instagram.sql   (or run in Workbench)
--
-- Layout  : 1 Schema | 2 User rows | 3 Post rows | 4 Practice updates | 5 Verify
--           6 OPTIONAL (commented) reproduce the notes' sample dataset
--           7 TEARDOWN (commented) all DROP / TRUNCATE commands live here
--
-- Safe order: parent table (`user`) is created and filled BEFORE child table (`post`).
--             Deletes go child first, then parent. Nothing destructive runs by default.
--
-- Re-running: CREATE uses IF NOT EXISTS, but the INSERTs would fail with
--             Error 1062 (Duplicate entry) if the rows exist already.
--             To start over, run section 7 (teardown) first.
--
-- Note    : The ALTER TABLE practice from the notes (CHANGE / MODIFY / RENAME)
--           is not repeated here. This script builds the FINAL table structure
--           directly (column `followers` kept, column `city` included).
-- =============================================================================


-- -----------------------------------------------------------------------------
-- 1. SCHEMA
-- -----------------------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS instagram;
USE instagram;

CREATE TABLE IF NOT EXISTS user (
    user_id   INT PRIMARY KEY,
    name      VARCHAR(30) NOT NULL,
    email     VARCHAR(50) UNIQUE,
    age       INT,
    followers INT DEFAULT 0,
    following INT DEFAULT 0,
    city      VARCHAR(50) DEFAULT 'Miami',
    CONSTRAINT CHECK (age >= 18)
);

CREATE TABLE IF NOT EXISTS post (
    id      INT PRIMARY KEY,
    content VARCHAR(50) UNIQUE,
    user_id INT,
    FOREIGN KEY (user_id) REFERENCES user(user_id)
);


-- -----------------------------------------------------------------------------
-- 2. USER ROWS (parent table first)
-- -----------------------------------------------------------------------------
INSERT INTO user (user_id, name, email, age, followers, following)
VALUES
(1, 'Mikkle', 'mikkle@gmail.com', 19, 200, 350),
(2, 'Ulrich', 'ulrich@yahoo.in',  20, 300, 1000),
(3, 'Martha', 'martha@email.com', 21, 2000, 400),
(4, 'Noah',   'noah@gmail.com',   22, 743, 790);

-- followers and following are left out on purpose: DEFAULT 0 is used
INSERT INTO user (user_id, name, email, age)
VALUES (5, 'jonas', 'jonas@gmail.com', 23);

-- Rows used for the notes' expected outputs (city is set in section 4)
INSERT INTO user (user_id, name, email, age, followers, following)
VALUES
(6, 'Kathrina', 'kath@yahoo.in',    23, 450, 582),
(7, 'Hannah',   'hannah@gmail.com', 24, 3000, 20),
(8, 'Regina',   'regina@gmail.com', 25, 14000, 2500);


-- -----------------------------------------------------------------------------
-- 3. POST ROWS (child table, every user_id exists in `user`)
-- -----------------------------------------------------------------------------
INSERT INTO post (id, content, user_id)
VALUES
(101, 'AI/ML Roadmap', 2),
(102, 'Doomsday',      1),
(103, 'SQL_learning',  4);


-- -----------------------------------------------------------------------------
-- 4. PRACTICE UPDATES (same UPDATE statements as in the notes)
-- sql_safe_updates is turned off because the WHERE uses `age`, a non-key column.
-- The setting is session-only; it is switched back on at the end of this section.
-- -----------------------------------------------------------------------------
SET sql_safe_updates = 0;

UPDATE user
SET followers = 0, following = 0
WHERE age < 21;

-- city starts as 'Miami' (column default). Age 23 matches neither range below,
-- so users aged 23 (jonas, Kathrina) keep 'Miami'.
UPDATE user
SET city = 'New York'
WHERE age BETWEEN 19 AND 22;

UPDATE user
SET city = 'WDC'
WHERE age BETWEEN 24 AND 25;

SET sql_safe_updates = 1;


-- -----------------------------------------------------------------------------
-- 5. VERIFY
-- -----------------------------------------------------------------------------
SELECT * FROM user;
SELECT * FROM post;


-- =============================================================================
-- 6. OPTIONAL (commented): reproduce the notes' "sample dataset"
-- The notes calculate expected outputs on users 6-8 ONLY (Kathrina, Hannah, Regina).
-- This seed holds users 1-8, so query results on the full seed differ from the notes.
-- To match the notes, uncomment and run the two statements below.
-- Order is child first (post), then parent (user), to avoid Error 1451.
-- Destructive: restore by running section 7 (teardown) and then this script again.
-- =============================================================================
-- DELETE FROM post WHERE id IN (101, 102, 103);
-- DELETE FROM user WHERE user_id BETWEEN 1 AND 5;


-- =============================================================================
-- 6b. OPTIONAL (commented): FK-safe delete of Noah (corrected version of notes 7.1)
-- A direct "DELETE FROM user WHERE user_id = 4;" fails with Error 1451 because
-- post 103 refers to Noah. Delete the child row first.
-- Do not combine with the optional block above (it already removes user 4).
-- =============================================================================
-- DELETE FROM post WHERE id = 103;
-- DELETE FROM user WHERE user_id = 4;


-- =============================================================================
-- 7. TEARDOWN (commented): ALL destructive commands live here
-- Uncomment only what you need. Order matters: drop the child before the parent.
-- TRUNCATE on `user` fails (Error 1701) while `post` still exists, even if empty.
-- =============================================================================
-- DROP TABLE post;
-- TRUNCATE TABLE user;   -- optional, DROP below already removes everything
-- DROP TABLE user;
-- DROP DATABASE instagram;