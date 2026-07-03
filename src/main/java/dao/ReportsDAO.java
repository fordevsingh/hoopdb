package dao;

import util.DBConnection;

import java.sql.*;
import java.util.*;

public class ReportsDAO {

    public List<Map<String, Object>> getAllTimeTeamWins() throws SQLException {
        String sql = """
                SELECT t.team_name, t.city,
                       SUM(po.wins) AS total_wins,
                       SUM(po.losses) AS total_losses
                FROM PART_OF po
                JOIN TEAM t ON t.team_id = po.team_id
                GROUP BY t.team_name, t.city
                ORDER BY total_wins DESC
                """;
        List<Map<String, Object>> list = new ArrayList<>();
        try (Statement st = DBConnection.getConnection().createStatement();
                ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                Map<String, Object> map = new LinkedHashMap<>();
                map.put("team", rs.getString("team_name"));
                map.put("city", rs.getString("city"));
                map.put("totalWins", rs.getInt("total_wins"));
                map.put("totalLosses", rs.getInt("total_losses"));
                list.add(map);
            }
        }
        return list;
    }

    public List<Map<String, Object>> getCareerAverages() throws SQLException {
        String sql = """
                SELECT p.player_name,
                       COUNT(perf.match_id)           AS games,
                       ROUND(AVG(perf.points),  1)    AS avg_pts,
                       ROUND(AVG(perf.assists), 1)    AS avg_ast,
                       ROUND(AVG(perf.rebounds),1)    AS avg_reb,
                       ROUND(AVG(perf.minutes), 1)    AS avg_min
                FROM PERFORMANCE perf
                JOIN PLAYER p ON p.player_id = perf.player_id
                GROUP BY p.player_name
                ORDER BY avg_pts DESC
                """;
        List<Map<String, Object>> list = new ArrayList<>();
        try (Statement st = DBConnection.getConnection().createStatement();
                ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                Map<String, Object> map = new LinkedHashMap<>();
                map.put("player", rs.getString("player_name"));
                map.put("games", rs.getInt("games"));
                map.put("avgPts", rs.getDouble("avg_pts"));
                map.put("avgAst", rs.getDouble("avg_ast"));
                map.put("avgReb", rs.getDouble("avg_reb"));
                map.put("avgMin", rs.getDouble("avg_min"));
                list.add(map);
            }
        }
        return list;
    }

    public List<Map<String, Object>> getSeasonStandings(int seasonId) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "BEGIN proc_season_standings(?,?); END;";
        try (CallableStatement cs = DBConnection.getConnection().prepareCall(sql)) {
            cs.setInt(1, seasonId);
            cs.registerOutParameter(2, oracle.jdbc.OracleTypes.CURSOR);
            cs.execute();
            try (ResultSet rs = (ResultSet) cs.getObject(2)) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("team", rs.getString("team_name"));
                    row.put("city", rs.getString("city"));
                    row.put("wins", rs.getInt("wins"));
                    row.put("losses", rs.getInt("losses"));
                    row.put("gamesPlayed", rs.getInt("games_played"));
                    row.put("winPct", rs.getDouble("win_pct"));
                    row.put("coach", rs.getString("coach_name"));
                    list.add(row);
                }
            }
        }
        return list;
    }

    public List<Map<String, Object>> getSeasons() throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT season_id, year, TO_CHAR(start_date,'YYYY-MM-DD') AS start_date, TO_CHAR(end_date,'YYYY-MM-DD') AS end_date, winner FROM SEASON ORDER BY year DESC";
        try (Statement st = DBConnection.getConnection().createStatement();
                ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                Map<String, Object> map = new LinkedHashMap<>();
                map.put("seasonId", rs.getInt("season_id"));
                map.put("year", rs.getInt("year"));
                map.put("startDate", rs.getString("start_date"));
                map.put("endDate", rs.getString("end_date"));
                map.put("winner", rs.getString("winner"));
                list.add(map);
            }
        }
        return list;
    }

    public Map<String, Object> getDashboardStats() throws SQLException {
        Map<String, Object> stats = new LinkedHashMap<>();
        try (Statement st = DBConnection.getConnection().createStatement()) {
            try (ResultSet rs = st.executeQuery("SELECT COUNT(*) AS cnt FROM PLAYER")) {
                if (rs.next())
                    stats.put("totalPlayers", rs.getInt("cnt"));
            }
            try (ResultSet rs = st.executeQuery("SELECT COUNT(*) AS cnt FROM TEAM")) {
                if (rs.next())
                    stats.put("totalTeams", rs.getInt("cnt"));
            }
            try (ResultSet rs = st.executeQuery("SELECT COUNT(*) AS cnt FROM MATCH")) {
                if (rs.next())
                    stats.put("totalMatches", rs.getInt("cnt"));
            }
            try (ResultSet rs = st.executeQuery("SELECT COUNT(*) AS cnt FROM VENUE")) {
                if (rs.next())
                    stats.put("totalVenues", rs.getInt("cnt"));
            }
            try (ResultSet rs = st.executeQuery("SELECT COUNT(*) AS cnt FROM COACH")) {
                if (rs.next())
                    stats.put("totalCoaches", rs.getInt("cnt"));
            }
            // Current season champion
            try (ResultSet rs = st.executeQuery(
                    "SELECT winner FROM SEASON WHERE end_date = (SELECT MAX(end_date) FROM SEASON WHERE end_date < SYSDATE)")) {
                stats.put("lastChampion", rs.next() ? rs.getString("winner") : "TBD");
            }
        }
        return stats;
    }
}
