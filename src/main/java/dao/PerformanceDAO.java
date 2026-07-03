package dao;

import model.Performance;
import util.DBConnection;

import java.sql.*;
import java.util.*;

public class PerformanceDAO {

    /** Uses proc_add_performance (upserts via DUP_VAL_ON_INDEX, trg_validate_performance fires) */
    public void addOrUpdate(Performance p) throws SQLException {
        String sql = "BEGIN proc_add_performance(?,?,?,?,?,?); END;";
        try (CallableStatement cs = DBConnection.getConnection().prepareCall(sql)) {
            cs.setInt(1, p.getPlayerId());
            cs.setInt(2, p.getMatchId());
            cs.setInt(3, p.getPoints());
            cs.setInt(4, p.getAssists());
            cs.setInt(5, p.getRebounds());
            cs.setInt(6, p.getMinutes());
            cs.execute();
        }
    }

    /** Uses proc_top_scorers REF CURSOR */
    public List<Map<String, Object>> getTopScorers(int topN) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "BEGIN proc_top_scorers(?,?); END;";
        try (CallableStatement cs = DBConnection.getConnection().prepareCall(sql)) {
            cs.setInt(1, topN);
            cs.registerOutParameter(2, oracle.jdbc.OracleTypes.CURSOR);
            cs.execute();
            try (ResultSet rs = (ResultSet) cs.getObject(2)) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("player",      rs.getString("player_name"));
                    row.put("team",        rs.getString("team_name"));
                    row.put("gamesPlayed", rs.getInt("games_played"));
                    row.put("totalPts",    rs.getInt("total_points"));
                    row.put("avgPts",      rs.getDouble("avg_points"));
                    row.put("avgAst",      rs.getDouble("avg_assists"));
                    row.put("avgReb",      rs.getDouble("avg_rebounds"));
                    list.add(row);
                }
            }
        }
        return list;
    }

    /** Uses proc_player_stats REF CURSOR */
    public List<Map<String, Object>> getPlayerSeasonStats(int playerId, int seasonId) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "BEGIN proc_player_stats(?,?,?); END;";
        try (CallableStatement cs = DBConnection.getConnection().prepareCall(sql)) {
            cs.setInt(1, playerId);
            cs.setInt(2, seasonId);
            cs.registerOutParameter(3, oracle.jdbc.OracleTypes.CURSOR);
            cs.execute();
            try (ResultSet rs = (ResultSet) cs.getObject(3)) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("player",       rs.getString("player_name"));
                    row.put("seasonYear",   rs.getInt("season_year"));
                    row.put("gamesPlayed",  rs.getInt("games_played"));
                    row.put("totalPts",     rs.getInt("total_points"));
                    row.put("avgPts",       rs.getDouble("avg_points"));
                    row.put("totalAst",     rs.getInt("total_assists"));
                    row.put("avgAst",       rs.getDouble("avg_assists"));
                    row.put("totalReb",     rs.getInt("total_rebounds"));
                    row.put("avgReb",       rs.getDouble("avg_rebounds"));
                    row.put("avgMin",       rs.getDouble("avg_minutes"));
                    list.add(row);
                }
            }
        }
        return list;
    }
}
