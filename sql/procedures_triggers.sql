


CREATE SEQUENCE seq_coach_id  START WITH 100  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_team_id   START WITH 100  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_player_id START WITH 1000 INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_season_id START WITH 100  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_venue_id  START WITH 100  INCREMENT BY 1 NOCACHE NOCYCLE;
CREATE SEQUENCE seq_match_id  START WITH 1000 INCREMENT BY 1 NOCACHE NOCYCLE;
/



CREATE OR REPLACE TRIGGER trg_validate_performance
BEFORE INSERT OR UPDATE ON PERFORMANCE
FOR EACH ROW
BEGIN
    IF :NEW.points < 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Points cannot be negative.');
    END IF;
    IF :NEW.assists < 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Assists cannot be negative.');
    END IF;
    IF :NEW.rebounds < 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Rebounds cannot be negative.');
    END IF;
    IF :NEW.minutes < 0 OR :NEW.minutes > 60 THEN
        RAISE_APPLICATION_ERROR(-20004, 'Minutes must be between 0 and 60.');
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_match_update_standings
AFTER INSERT OR UPDATE OF winner ON MATCH
FOR EACH ROW
DECLARE
    v_season_id  SEASON.season_id%TYPE;
    v_win_team   TEAM.team_id%TYPE;
    v_old_team   TEAM.team_id%TYPE;
BEGIN
    
    BEGIN
        SELECT season_id INTO v_season_id
        FROM   SEASON
        WHERE  :NEW.match_date BETWEEN start_date AND end_date
        AND    ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN RETURN;
    END;

    
    BEGIN
        SELECT team_id INTO v_win_team
        FROM   TEAM WHERE team_name = :NEW.winner AND ROWNUM = 1;

        UPDATE PART_OF
        SET    wins = wins + 1
        WHERE  team_id = v_win_team AND season_id = v_season_id;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN NULL;
    END;

    
    IF UPDATING AND :OLD.winner != :NEW.winner THEN
        BEGIN
            SELECT team_id INTO v_old_team
            FROM   TEAM WHERE team_name = :OLD.winner AND ROWNUM = 1;

            UPDATE PART_OF
            SET    wins = GREATEST(wins - 1, 0)
            WHERE  team_id = v_old_team AND season_id = v_season_id;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN NULL;
        END;
    END IF;
END;
/


CREATE OR REPLACE TRIGGER trg_protect_coach_delete
BEFORE DELETE ON COACH
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count
    FROM   TEAM WHERE coach_id = :OLD.coach_id;

    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20005,
            'Cannot delete coach "' || :OLD.coach_name ||
            '" — still managing ' || v_count || ' team(s). Reassign first.');
    END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_validate_belongs_to
BEFORE INSERT ON BELONGS_TO
FOR EACH ROW
DECLARE
    v_count  NUMBER;
    v_sid    SEASON.season_id%TYPE;
BEGIN
    
    BEGIN
        SELECT season_id INTO v_sid
        FROM   SEASON WHERE year = :NEW.season AND ROWNUM = 1;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20006,
                'Season year ' || :NEW.season || ' not found in SEASON table.');
    END;

    SELECT COUNT(*) INTO v_count
    FROM   PART_OF
    WHERE  team_id = :NEW.team_id AND season_id = v_sid;

    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20007,
            'Team ' || :NEW.team_id ||
            ' has no PART_OF record for season year ' || :NEW.season || '.');
    END IF;
END;
/


CREATE OR REPLACE PROCEDURE proc_add_coach (
    p_name       IN  COACH.coach_name%TYPE,
    p_experience IN  COACH.experience%TYPE,
    p_coach_id   OUT COACH.coach_id%TYPE
) AS
BEGIN
    p_coach_id := seq_coach_id.NEXTVAL;
    INSERT INTO COACH (coach_id, coach_name, experience)
    VALUES (p_coach_id, p_name, p_experience);
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20010, 'proc_add_coach: ' || SQLERRM);
END;
/


CREATE OR REPLACE PROCEDURE proc_add_team (
    p_name      IN  TEAM.team_name%TYPE,
    p_city      IN  TEAM.city%TYPE,
    p_coach_id  IN  TEAM.coach_id%TYPE,
    p_team_id   OUT TEAM.team_id%TYPE
) AS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM COACH WHERE coach_id = p_coach_id;
    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20011, 'Coach ID ' || p_coach_id || ' not found.');
    END IF;

    p_team_id := seq_team_id.NEXTVAL;
    INSERT INTO TEAM (team_id, team_name, city, coach_id, start_date)
    VALUES (p_team_id, p_name, p_city, p_coach_id, SYSDATE);
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20012, 'proc_add_team: ' || SQLERRM);
END;
/


CREATE OR REPLACE PROCEDURE proc_add_player (
    p_name      IN  PLAYER.player_name%TYPE,
    p_position  IN  PLAYER.position%TYPE,
    p_height    IN  PLAYER.height%TYPE,
    p_weight    IN  PLAYER.weight%TYPE,
    p_player_id OUT PLAYER.player_id%TYPE
) AS
BEGIN
    p_player_id := seq_player_id.NEXTVAL;
    INSERT INTO PLAYER (player_id, player_name, position, height, weight)
    VALUES (p_player_id, p_name, p_position, p_height, p_weight);
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20013, 'proc_add_player: ' || SQLERRM);
END;
/

CREATE OR REPLACE PROCEDURE proc_assign_player (
    p_player_id IN BELONGS_TO.player_id%TYPE,
    p_team_id   IN BELONGS_TO.team_id%TYPE,
    p_contract  IN BELONGS_TO.contract%TYPE,
    p_season    IN BELONGS_TO.season%TYPE
) AS
    v_p NUMBER;
    v_t NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_p FROM PLAYER WHERE player_id = p_player_id;
    SELECT COUNT(*) INTO v_t FROM TEAM   WHERE team_id   = p_team_id;

    IF v_p = 0 THEN
        RAISE_APPLICATION_ERROR(-20014, 'Player ID ' || p_player_id || ' not found.');
    END IF;
    IF v_t = 0 THEN
        RAISE_APPLICATION_ERROR(-20015, 'Team ID ' || p_team_id || ' not found.');
    END IF;

    INSERT INTO BELONGS_TO (player_id, team_id, join_date, contract, season)
    VALUES (p_player_id, p_team_id, SYSDATE, p_contract, p_season);
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        RAISE_APPLICATION_ERROR(-20016,
            'Player ' || p_player_id ||
            ' is already assigned to team ' || p_team_id || '.');
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20017, 'proc_assign_player: ' || SQLERRM);
END;
/


CREATE OR REPLACE PROCEDURE proc_add_match (
    p_venue_id IN  MATCH.venue_id%TYPE,
    p_date     IN  MATCH.match_date%TYPE,
    p_winner   IN  MATCH.winner%TYPE,
    p_match_id OUT MATCH.match_id%TYPE
) AS
    v_venue NUMBER;
    v_team  NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_venue FROM VENUE WHERE venue_id  = p_venue_id;
    SELECT COUNT(*) INTO v_team  FROM TEAM  WHERE team_name = p_winner;

    IF v_venue = 0 THEN
        RAISE_APPLICATION_ERROR(-20018, 'Venue ID ' || p_venue_id || ' not found.');
    END IF;
    IF v_team = 0 THEN
        RAISE_APPLICATION_ERROR(-20019,
            'Winning team "' || p_winner || '" not found in TEAM table.');
    END IF;

    p_match_id := seq_match_id.NEXTVAL;
    INSERT INTO MATCH (match_id, venue_id, match_date, winner)
    VALUES (p_match_id, p_venue_id, p_date, p_winner);
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20020, 'proc_add_match: ' || SQLERRM);
END;
/


CREATE OR REPLACE PROCEDURE proc_add_performance (
    p_player_id IN PERFORMANCE.player_id%TYPE,
    p_match_id  IN PERFORMANCE.match_id%TYPE,
    p_points    IN PERFORMANCE.points%TYPE,
    p_assists   IN PERFORMANCE.assists%TYPE,
    p_rebounds  IN PERFORMANCE.rebounds%TYPE,
    p_minutes   IN PERFORMANCE.minutes%TYPE
) AS
    v_p NUMBER;
    v_m NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_p FROM PLAYER WHERE player_id = p_player_id;
    SELECT COUNT(*) INTO v_m FROM MATCH  WHERE match_id  = p_match_id;

    IF v_p = 0 THEN
        RAISE_APPLICATION_ERROR(-20021, 'Player ID ' || p_player_id || ' not found.');
    END IF;
    IF v_m = 0 THEN
        RAISE_APPLICATION_ERROR(-20022, 'Match ID ' || p_match_id || ' not found.');
    END IF;

    INSERT INTO PERFORMANCE (player_id, match_id, points, assists, rebounds, minutes)
    VALUES (p_player_id, p_match_id, p_points, p_assists, p_rebounds, p_minutes);
    COMMIT;
EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        UPDATE PERFORMANCE
        SET    points   = p_points,
               assists  = p_assists,
               rebounds = p_rebounds,
               minutes  = p_minutes
        WHERE  player_id = p_player_id
        AND    match_id  = p_match_id;
        COMMIT;
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20023, 'proc_add_performance: ' || SQLERRM);
END;
/


CREATE OR REPLACE PROCEDURE proc_update_match_winner (
    p_match_id IN MATCH.match_id%TYPE,
    p_winner   IN MATCH.winner%TYPE
) AS
    v_match NUMBER;
    v_team  NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_match FROM MATCH WHERE match_id  = p_match_id;
    SELECT COUNT(*) INTO v_team  FROM TEAM  WHERE team_name = p_winner;

    IF v_match = 0 THEN
        RAISE_APPLICATION_ERROR(-20024, 'Match ID ' || p_match_id || ' not found.');
    END IF;
    IF v_team = 0 THEN
        RAISE_APPLICATION_ERROR(-20025, 'Team "' || p_winner || '" not found.');
    END IF;

    UPDATE MATCH SET winner = p_winner WHERE match_id = p_match_id;
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20026, 'proc_update_match_winner: ' || SQLERRM);
END;
/

CREATE OR REPLACE PROCEDURE proc_delete_player (
    p_player_id IN PLAYER.player_id%TYPE
) AS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM PLAYER WHERE player_id = p_player_id;
    IF v_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20027, 'Player ID ' || p_player_id || ' not found.');
    END IF;

    DELETE FROM PERFORMANCE WHERE player_id = p_player_id;
    DELETE FROM BELONGS_TO  WHERE player_id = p_player_id;
    DELETE FROM PLAYER      WHERE player_id = p_player_id;
    COMMIT;
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE_APPLICATION_ERROR(-20028, 'proc_delete_player: ' || SQLERRM);
END;
/


CREATE OR REPLACE PROCEDURE proc_get_roster (
    p_team_id IN  TEAM.team_id%TYPE,
    p_cursor  OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_cursor FOR
        SELECT p.player_id,
               p.player_name,
               p.position,
               p.height,
               p.weight,
               b.contract,
               b.season
        FROM   PLAYER     p
        JOIN   BELONGS_TO b ON b.player_id = p.player_id
        WHERE  b.team_id = p_team_id
        ORDER  BY p.player_name;
END;
/



CREATE OR REPLACE PROCEDURE proc_season_standings (
    p_season_id IN  SEASON.season_id%TYPE,
    p_cursor    OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_cursor FOR
        SELECT t.team_name,
               t.city,
               po.wins,
               po.losses,
               po.wins + po.losses AS games_played,
               CASE
                   WHEN po.wins + po.losses = 0 THEN 0
                   ELSE ROUND(po.wins / (po.wins + po.losses) * 100, 1)
               END                 AS win_pct,
               c.coach_name
        FROM   PART_OF po
        JOIN   TEAM    t  ON t.team_id   = po.team_id
        JOIN   SEASON  s  ON s.season_id = po.season_id
        LEFT   JOIN COACH c ON c.coach_id = t.coach_id
        WHERE  po.season_id = p_season_id
        ORDER  BY po.wins DESC;
END;
/

CREATE OR REPLACE PROCEDURE proc_player_stats (
    p_player_id IN  PERFORMANCE.player_id%TYPE,
    p_season_id IN  SEASON.season_id%TYPE,
    p_cursor    OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_cursor FOR
        SELECT pl.player_name,
               s.year                     AS season_year,
               COUNT(pf.match_id)         AS games_played,
               SUM(pf.points)             AS total_points,
               ROUND(AVG(pf.points),  1)  AS avg_points,
               SUM(pf.assists)            AS total_assists,
               ROUND(AVG(pf.assists), 1)  AS avg_assists,
               SUM(pf.rebounds)           AS total_rebounds,
               ROUND(AVG(pf.rebounds),1)  AS avg_rebounds,
               ROUND(AVG(pf.minutes), 1)  AS avg_minutes
        FROM   PERFORMANCE pf
        JOIN   PLAYER      pl ON pl.player_id = pf.player_id
        JOIN   MATCH        m ON m.match_id   = pf.match_id
        JOIN   SEASON       s ON m.match_date BETWEEN s.start_date AND s.end_date
        WHERE  pf.player_id = p_player_id
          AND  s.season_id  = p_season_id
        GROUP  BY pl.player_name, s.year;
END;
/


CREATE OR REPLACE PROCEDURE proc_top_scorers (
    p_top_n  IN  NUMBER DEFAULT 10,
    p_cursor OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_cursor FOR
        SELECT ranked.*
        FROM (
            SELECT p.player_name,
                   t.team_name,
                   COUNT(pf.match_id)          AS games_played,
                   SUM(pf.points)              AS total_points,
                   ROUND(AVG(pf.points),  1)   AS avg_points,
                   ROUND(AVG(pf.assists), 1)   AS avg_assists,
                   ROUND(AVG(pf.rebounds), 1)  AS avg_rebounds
            FROM   PERFORMANCE pf
            JOIN   PLAYER      p  ON p.player_id  = pf.player_id
            LEFT   JOIN BELONGS_TO b ON b.player_id = pf.player_id
            LEFT   JOIN TEAM       t ON t.team_id   = b.team_id
            GROUP  BY p.player_name, t.team_name
            ORDER  BY avg_points DESC
        ) ranked
        WHERE ROWNUM <= p_top_n;
END;
/

CREATE OR REPLACE PROCEDURE proc_match_boxscore (
    p_match_id IN  MATCH.match_id%TYPE,
    p_cursor   OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_cursor FOR
        SELECT pl.player_name,
               pl.position,
               t.team_name,
               pf.points,
               pf.assists,
               pf.rebounds,
               pf.minutes,
               m.match_date,
               m.winner,
               v.venue_name,
               v.city
        FROM   PERFORMANCE pf
        JOIN   PLAYER      pl ON pl.player_id = pf.player_id
        JOIN   MATCH        m ON m.match_id   = pf.match_id
        JOIN   VENUE        v ON v.venue_id   = m.venue_id
        LEFT   JOIN BELONGS_TO b ON b.player_id = pf.player_id
        LEFT   JOIN TEAM       t ON t.team_id   = b.team_id
        WHERE  pf.match_id = p_match_id
        ORDER  BY pf.points DESC;
END;
/


CREATE OR REPLACE PROCEDURE proc_search_player (
    p_name   IN  VARCHAR2,
    p_cursor OUT SYS_REFCURSOR
) AS
BEGIN
    OPEN p_cursor FOR
        SELECT p.player_id,
               p.player_name,
               p.position,
               p.height,
               p.weight,
               t.team_name
        FROM   PLAYER p
        LEFT   JOIN BELONGS_TO b ON b.player_id = p.player_id
        LEFT   JOIN TEAM       t ON t.team_id   = b.team_id
        WHERE  UPPER(p.player_name) LIKE '%' || UPPER(p_name) || '%'
        ORDER  BY p.player_name;
END;
/

