-- UT5 · Test table for indexes and EXPLAIN (MySQL 8.0)
-- Run with the marathon database selected: USE marathon;
-- Generates 200,000 rows with a recursive query.

DROP TABLE IF EXISTS viewing;
CREATE TABLE viewing (
    id          INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    id_profile   INT UNSIGNED NOT NULL,
    id_episode INT UNSIGNED NOT NULL,
    watched_on    DATE         NOT NULL,
    minutes     TINYINT UNSIGNED NOT NULL,
    FOREIGN KEY (id_profile)   REFERENCES profile(id),
    FOREIGN KEY (id_episode) REFERENCES episode(id)
);
SET SESSION cte_max_recursion_depth = 200000;
INSERT INTO viewing (id_profile, id_episode, watched_on, minutes)
WITH RECURSIVE n AS (
    SELECT 1 AS i
    UNION ALL
    SELECT i + 1 FROM n WHERE i < 200000
)
SELECT 1 + MOD(i * 7, 13),
       1 + MOD(i * 11, 16),
       DATE_ADD('2026-01-01', INTERVAL MOD(i, 300) DAY),
       5 + MOD(i * 13, 60)
FROM n;
ANALYZE TABLE viewing;
