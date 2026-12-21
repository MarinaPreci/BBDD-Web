-- ============================================================
-- UT4 · Physical design · LAB: building the Marathon database
-- Reference script (teacher's solution) — MySQL 8.0
-- Seven tables, created in four rounds: parents first, children after.
-- ============================================================

-- STEP 1 · The database
DROP DATABASE IF EXISTS marathon;       -- clean start (no undo!)
CREATE DATABASE marathon;
USE marathon;

-- STEP 2/3 · ROUND 1 · tables without foreign keys
CREATE TABLE plan (
    id            TINYINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(20)   NOT NULL UNIQUE,
    monthly_price DECIMAL(5,2)  NOT NULL,
    yearly_price  DECIMAL(6,2),                            -- NULL = no yearly option
    CHECK (yearly_price < monthly_price * 12)
);

CREATE TABLE studio (
    id      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name    VARCHAR(60) NOT NULL UNIQUE,
    country CHAR(2)     NOT NULL
);

-- STEP 4 · ROUND 2 · tables that point to round 1
CREATE TABLE member (
    id       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email    VARCHAR(100) NOT NULL UNIQUE,
    age      TINYINT UNSIGNED CHECK (age >= 14),
    language CHAR(2)      NOT NULL DEFAULT 'en',
    id_plan  TINYINT UNSIGNED NOT NULL,
    FOREIGN KEY (id_plan) REFERENCES plan(id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE series (
    id           INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    title        VARCHAR(100) NOT NULL,
    release_year SMALLINT UNSIGNED,
    genre        ENUM('drama','comedy','horror') NOT NULL,
    id_studio    INT UNSIGNED,                              -- nullable: SET NULL needs it
    FOREIGN KEY (id_studio) REFERENCES studio(id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- STEP 5 · ROUND 3 · tables that point to member or series
CREATE TABLE profile (
    id        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_member INT UNSIGNED NOT NULL,
    name      VARCHAR(30)  NOT NULL,
    kids      BOOL         NOT NULL DEFAULT FALSE,
    CONSTRAINT uq_member_name UNIQUE (id_member, name),
    FOREIGN KEY (id_member) REFERENCES member(id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE episode (                                      -- weak entity: composite PK
    id_series      INT UNSIGNED,
    season         TINYINT UNSIGNED,
    episode_number TINYINT UNSIGNED,
    title          VARCHAR(100) NOT NULL,
    duration_min   SMALLINT UNSIGNED NOT NULL CHECK (duration_min > 0),
    PRIMARY KEY (id_series, season, episode_number),
    FOREIGN KEY (id_series) REFERENCES series(id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

-- STEP 6 · ROUND 4 · junction table (N:M profile - series)
CREATE TABLE rating (
    id_profile INT UNSIGNED,
    id_series  INT UNSIGNED,
    score      TINYINT UNSIGNED NOT NULL CHECK (score BETWEEN 1 AND 10),
    rated_on   DATE NOT NULL,
    PRIMARY KEY (id_profile, id_series),                    -- one rating per profile and series
    FOREIGN KEY (id_profile) REFERENCES profile(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (id_series) REFERENCES series(id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

SHOW TABLES;
