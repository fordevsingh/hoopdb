-- ================================================================
--  fix_database.sql
--  Run this ONCE after setup_large.sql to fix all issues:
--
--  Fix 1: Rename GAME -> MATCH (table was created as GAME but
--          CLI/procedures reference MATCH)
--  Fix 2: Rebuild PERFORMANCE FK to point to MATCH
--  Fix 3: Drop trg_validate_belongs_to (it requires PART_OF rows
--          to exist before any player can be assigned — blocks
--          the existing BELONGS_TO data)
--  Fix 4: Populate PART_OF (was completely empty in setup_large.sql)
--          Win counts derived from GAME table. Covers seasons 1-4
--          (years 2022-2025) + season 6 (year 2026, current season).
--
--  Run order:  @setup_large.sql   then   @fix_database.sql
-- ================================================================


-- ----------------------------------------------------------------
--  FIX 1 & 2 — Rename GAME to MATCH, rebuild FK on PERFORMANCE
-- ----------------------------------------------------------------

-- Drop the FK that references GAME before renaming
ALTER TABLE PERFORMANCE DROP CONSTRAINT fk_pf_match;

-- Rename the table
RENAME GAME TO MATCH;

-- Restore the FK now pointing at MATCH
ALTER TABLE PERFORMANCE
    ADD CONSTRAINT fk_pf_match
    FOREIGN KEY (match_id) REFERENCES MATCH(match_id);

-- Verify
SELECT 'MATCH table row count: ' || COUNT(*) AS info FROM MATCH;


-- ----------------------------------------------------------------
--  FIX 3 — Drop trg_validate_belongs_to
--  This trigger blocks BELONGS_TO inserts when PART_OF is empty.
--  We populate PART_OF in Fix 4 below, but the trigger is still
--  overly strict for a CLI app where players can be signed before
--  the season record is created. Remove it; the FK on PART_OF
--  already enforces referential integrity.
-- ----------------------------------------------------------------

DROP TRIGGER trg_validate_belongs_to;


-- ----------------------------------------------------------------
--  FIX 4 — Populate PART_OF
--  150 rows: 30 teams x 5 seasons (1,2,3,4,6)
--  Wins counted from GAME table. Losses left as 0 — GAME only
--  stores the winner so losses cannot be derived without knowing
--  both teams per game. The trg_match_update_standings trigger
--  will maintain wins going forward for new games.
-- ----------------------------------------------------------------

-- Season legend:
--   season_id 1 = year 2021 (Apr/May 2022 games)
--   season_id 2 = year 2022 (Apr/May 2023 games)
--   season_id 3 = year 2023 (Apr/May 2024 games)
--   season_id 4 = year 2024 (Apr/May 2025 games)
--   season_id 6 = year 2026 (current, no games yet)

-- Atlanta Hawks (team_id=1)
INSERT INTO PART_OF VALUES (1, 1, 1, 0);
INSERT INTO PART_OF VALUES (1, 2, 2, 0);
INSERT INTO PART_OF VALUES (1, 3, 0, 0);
INSERT INTO PART_OF VALUES (1, 4, 0, 0);
INSERT INTO PART_OF VALUES (1, 6, 0, 0);
-- Boston Celtics (team_id=2)
INSERT INTO PART_OF VALUES (2, 1, 14, 0);
INSERT INTO PART_OF VALUES (2, 2, 11, 0);
INSERT INTO PART_OF VALUES (2, 3, 16, 0);
INSERT INTO PART_OF VALUES (2, 4, 6, 0);
INSERT INTO PART_OF VALUES (2, 6, 0, 0);
-- Cleveland Cavaliers (team_id=3)
INSERT INTO PART_OF VALUES (3, 1, 0, 0);
INSERT INTO PART_OF VALUES (3, 2, 1, 0);
INSERT INTO PART_OF VALUES (3, 3, 5, 0);
INSERT INTO PART_OF VALUES (3, 4, 5, 0);
INSERT INTO PART_OF VALUES (3, 6, 0, 0);
-- New Orleans Pelicans (team_id=4)
INSERT INTO PART_OF VALUES (4, 1, 2, 0);
INSERT INTO PART_OF VALUES (4, 2, 0, 0);
INSERT INTO PART_OF VALUES (4, 3, 0, 0);
INSERT INTO PART_OF VALUES (4, 4, 0, 0);
INSERT INTO PART_OF VALUES (4, 6, 0, 0);
-- Chicago Bulls (team_id=5)
INSERT INTO PART_OF VALUES (5, 1, 1, 0);
INSERT INTO PART_OF VALUES (5, 2, 0, 0);
INSERT INTO PART_OF VALUES (5, 3, 0, 0);
INSERT INTO PART_OF VALUES (5, 4, 0, 0);
INSERT INTO PART_OF VALUES (5, 6, 0, 0);
-- Dallas Mavericks (team_id=6)
INSERT INTO PART_OF VALUES (6, 1, 9, 0);
INSERT INTO PART_OF VALUES (6, 2, 0, 0);
INSERT INTO PART_OF VALUES (6, 3, 13, 0);
INSERT INTO PART_OF VALUES (6, 4, 0, 0);
INSERT INTO PART_OF VALUES (6, 6, 0, 0);
-- Denver Nuggets (team_id=7)
INSERT INTO PART_OF VALUES (7, 1, 1, 0);
INSERT INTO PART_OF VALUES (7, 2, 16, 0);
INSERT INTO PART_OF VALUES (7, 3, 7, 0);
INSERT INTO PART_OF VALUES (7, 4, 7, 0);
INSERT INTO PART_OF VALUES (7, 6, 0, 0);
-- Golden State Warriors (team_id=8)
INSERT INTO PART_OF VALUES (8, 1, 16, 0);
INSERT INTO PART_OF VALUES (8, 2, 6, 0);
INSERT INTO PART_OF VALUES (8, 3, 0, 0);
INSERT INTO PART_OF VALUES (8, 4, 5, 0);
INSERT INTO PART_OF VALUES (8, 6, 0, 0);
-- Houston Rockets (team_id=9)
INSERT INTO PART_OF VALUES (9, 1, 0, 0);
INSERT INTO PART_OF VALUES (9, 2, 0, 0);
INSERT INTO PART_OF VALUES (9, 3, 0, 0);
INSERT INTO PART_OF VALUES (9, 4, 3, 0);
INSERT INTO PART_OF VALUES (9, 6, 0, 0);
-- Los Angeles Clippers (team_id=10)
INSERT INTO PART_OF VALUES (10, 1, 0, 0);
INSERT INTO PART_OF VALUES (10, 2, 1, 0);
INSERT INTO PART_OF VALUES (10, 3, 2, 0);
INSERT INTO PART_OF VALUES (10, 4, 3, 0);
INSERT INTO PART_OF VALUES (10, 6, 0, 0);
-- Los Angeles Lakers (team_id=11)
INSERT INTO PART_OF VALUES (11, 1, 0, 0);
INSERT INTO PART_OF VALUES (11, 2, 8, 0);
INSERT INTO PART_OF VALUES (11, 3, 1, 0);
INSERT INTO PART_OF VALUES (11, 4, 1, 0);
INSERT INTO PART_OF VALUES (11, 6, 0, 0);
-- Miami Heat (team_id=12)
INSERT INTO PART_OF VALUES (12, 1, 11, 0);
INSERT INTO PART_OF VALUES (12, 2, 13, 0);
INSERT INTO PART_OF VALUES (12, 3, 1, 0);
INSERT INTO PART_OF VALUES (12, 4, 0, 0);
INSERT INTO PART_OF VALUES (12, 6, 0, 0);
-- Milwaukee Bucks (team_id=13)
INSERT INTO PART_OF VALUES (13, 1, 7, 0);
INSERT INTO PART_OF VALUES (13, 2, 1, 0);
INSERT INTO PART_OF VALUES (13, 3, 2, 0);
INSERT INTO PART_OF VALUES (13, 4, 1, 0);
INSERT INTO PART_OF VALUES (13, 6, 0, 0);
-- Minnesota Timberwolves (team_id=14)
INSERT INTO PART_OF VALUES (14, 1, 2, 0);
INSERT INTO PART_OF VALUES (14, 2, 1, 0);
INSERT INTO PART_OF VALUES (14, 3, 9, 0);
INSERT INTO PART_OF VALUES (14, 4, 9, 0);
INSERT INTO PART_OF VALUES (14, 6, 0, 0);
-- Brooklyn Nets (team_id=15)
INSERT INTO PART_OF VALUES (15, 1, 0, 0);
INSERT INTO PART_OF VALUES (15, 2, 0, 0);
INSERT INTO PART_OF VALUES (15, 3, 0, 0);
INSERT INTO PART_OF VALUES (15, 4, 0, 0);
INSERT INTO PART_OF VALUES (15, 6, 0, 0);
-- New York Knicks (team_id=16)
INSERT INTO PART_OF VALUES (16, 1, 0, 0);
INSERT INTO PART_OF VALUES (16, 2, 6, 0);
INSERT INTO PART_OF VALUES (16, 3, 7, 0);
INSERT INTO PART_OF VALUES (16, 4, 10, 0);
INSERT INTO PART_OF VALUES (16, 6, 0, 0);
-- Orlando Magic (team_id=17)
INSERT INTO PART_OF VALUES (17, 1, 0, 0);
INSERT INTO PART_OF VALUES (17, 2, 0, 0);
INSERT INTO PART_OF VALUES (17, 3, 3, 0);
INSERT INTO PART_OF VALUES (17, 4, 1, 0);
INSERT INTO PART_OF VALUES (17, 6, 0, 0);
-- Indiana Pacers (team_id=18)
INSERT INTO PART_OF VALUES (18, 1, 0, 0);
INSERT INTO PART_OF VALUES (18, 2, 0, 0);
INSERT INTO PART_OF VALUES (18, 3, 8, 0);
INSERT INTO PART_OF VALUES (18, 4, 15, 0);
INSERT INTO PART_OF VALUES (18, 6, 0, 0);
-- Philadelphia 76ers (team_id=19)
INSERT INTO PART_OF VALUES (19, 1, 6, 0);
INSERT INTO PART_OF VALUES (19, 2, 7, 0);
INSERT INTO PART_OF VALUES (19, 3, 2, 0);
INSERT INTO PART_OF VALUES (19, 4, 0, 0);
INSERT INTO PART_OF VALUES (19, 6, 0, 0);
-- Phoenix Suns (team_id=20)
INSERT INTO PART_OF VALUES (20, 1, 7, 0);
INSERT INTO PART_OF VALUES (20, 2, 6, 0);
INSERT INTO PART_OF VALUES (20, 3, 0, 0);
INSERT INTO PART_OF VALUES (20, 4, 0, 0);
INSERT INTO PART_OF VALUES (20, 6, 0, 0);
-- Portland Trail Blazers (team_id=21)
INSERT INTO PART_OF VALUES (21, 1, 0, 0);
INSERT INTO PART_OF VALUES (21, 2, 0, 0);
INSERT INTO PART_OF VALUES (21, 3, 0, 0);
INSERT INTO PART_OF VALUES (21, 4, 0, 0);
INSERT INTO PART_OF VALUES (21, 6, 0, 0);
-- Sacramento Kings (team_id=22)
INSERT INTO PART_OF VALUES (22, 1, 0, 0);
INSERT INTO PART_OF VALUES (22, 2, 3, 0);
INSERT INTO PART_OF VALUES (22, 3, 0, 0);
INSERT INTO PART_OF VALUES (22, 4, 0, 0);
INSERT INTO PART_OF VALUES (22, 6, 0, 0);
-- San Antonio Spurs (team_id=23)
INSERT INTO PART_OF VALUES (23, 1, 0, 0);
INSERT INTO PART_OF VALUES (23, 2, 0, 0);
INSERT INTO PART_OF VALUES (23, 3, 0, 0);
INSERT INTO PART_OF VALUES (23, 4, 0, 0);
INSERT INTO PART_OF VALUES (23, 6, 0, 0);
-- Oklahoma City Thunder (team_id=24)
INSERT INTO PART_OF VALUES (24, 1, 0, 0);
INSERT INTO PART_OF VALUES (24, 2, 0, 0);
INSERT INTO PART_OF VALUES (24, 3, 6, 0);
INSERT INTO PART_OF VALUES (24, 4, 16, 0);
INSERT INTO PART_OF VALUES (24, 6, 0, 0);
-- Toronto Raptors (team_id=25)
INSERT INTO PART_OF VALUES (25, 1, 2, 0);
INSERT INTO PART_OF VALUES (25, 2, 0, 0);
INSERT INTO PART_OF VALUES (25, 3, 0, 0);
INSERT INTO PART_OF VALUES (25, 4, 0, 0);
INSERT INTO PART_OF VALUES (25, 6, 0, 0);
-- Utah Jazz (team_id=26)
INSERT INTO PART_OF VALUES (26, 1, 2, 0);
INSERT INTO PART_OF VALUES (26, 2, 0, 0);
INSERT INTO PART_OF VALUES (26, 3, 0, 0);
INSERT INTO PART_OF VALUES (26, 4, 0, 0);
INSERT INTO PART_OF VALUES (26, 6, 0, 0);
-- Memphis Grizzlies (team_id=27)
INSERT INTO PART_OF VALUES (27, 1, 6, 0);
INSERT INTO PART_OF VALUES (27, 2, 2, 0);
INSERT INTO PART_OF VALUES (27, 3, 0, 0);
INSERT INTO PART_OF VALUES (27, 4, 0, 0);
INSERT INTO PART_OF VALUES (27, 6, 0, 0);
-- Washington Wizards (team_id=28)
INSERT INTO PART_OF VALUES (28, 1, 0, 0);
INSERT INTO PART_OF VALUES (28, 2, 0, 0);
INSERT INTO PART_OF VALUES (28, 3, 0, 0);
INSERT INTO PART_OF VALUES (28, 4, 0, 0);
INSERT INTO PART_OF VALUES (28, 6, 0, 0);
-- Detroit Pistons (team_id=29)
INSERT INTO PART_OF VALUES (29, 1, 0, 0);
INSERT INTO PART_OF VALUES (29, 2, 0, 0);
INSERT INTO PART_OF VALUES (29, 3, 0, 0);
INSERT INTO PART_OF VALUES (29, 4, 2, 0);
INSERT INTO PART_OF VALUES (29, 6, 0, 0);
-- Charlotte Hornets (team_id=30)
INSERT INTO PART_OF VALUES (30, 1, 0, 0);
INSERT INTO PART_OF VALUES (30, 2, 0, 0);
INSERT INTO PART_OF VALUES (30, 3, 0, 0);
INSERT INTO PART_OF VALUES (30, 4, 0, 0);
INSERT INTO PART_OF VALUES (30, 6, 0, 0);

COMMIT;


-- ----------------------------------------------------------------
--  VERIFY — quick sanity check queries
-- ----------------------------------------------------------------

SELECT 'MATCH rows'       AS tbl, COUNT(*) AS cnt FROM MATCH       UNION ALL
SELECT 'PERFORMANCE rows' AS tbl, COUNT(*) AS cnt FROM PERFORMANCE  UNION ALL
SELECT 'PART_OF rows'     AS tbl, COUNT(*) AS cnt FROM PART_OF      UNION ALL
SELECT 'BELONGS_TO rows'  AS tbl, COUNT(*) AS cnt FROM BELONGS_TO;

-- Top 5 teams by playoff wins (all seasons)
SELECT t.team_name,
       SUM(po.wins) AS total_wins
FROM   PART_OF po
JOIN   TEAM    t ON t.team_id = po.team_id
GROUP  BY t.team_name
ORDER  BY total_wins DESC
FETCH  FIRST 5 ROWS ONLY;

SELECT 'fix_database.sql complete.' AS status FROM DUAL;
