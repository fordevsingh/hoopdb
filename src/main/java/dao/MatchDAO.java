package dao;

import model.Match;
import model.Venue;
import util.DBConnection;

import java.sql.*;
import java.util.*;

public class MatchDAO {

    public List<Match> getAllMatches() throws SQLException {
        List<Match> list = new ArrayList<>();
        String sql = """
                SELECT m.match_id, m.venue_id, v.venue_name,
                       TO_CHAR(m.match_date,'YYYY-MM-DD') AS match_date, m.winner
                FROM MATCH m
                JOIN VENUE v ON v.venue_id = m.venue_id
                ORDER BY m.match_date DESC
                """;
        try (Statement st = DBConnection.getConnection().createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                list.add(new Match(
                        rs.getInt("match_id"),
                        rs.getInt("venue_id"),
                        rs.getString("venue_name"),
                        rs.getString("match_date"),
                        rs.getString("winner")));
            }
        }
        return list;
    }

    /** Uses proc_add_match — validates venue + winner team, fires trg_match_update_standings */
    public int addMatch(Match m) throws SQLException {
        String sql = "BEGIN proc_add_match(?,TO_DATE(?,'YYYY-MM-DD'),?,?); END;";
        try (CallableStatement cs = DBConnection.getConnection().prepareCall(sql)) {
            cs.setInt(1, m.getVenueId());
            cs.setString(2, m.getMatchDate());
            cs.setString(3, m.getWinner());
            cs.registerOutParameter(4, Types.NUMERIC);
            cs.execute();
            return cs.getInt(4);
        }
    }

    /** Uses proc_update_match_winner — trg_match_update_standings fires to re-sync PART_OF */
    public void updateWinner(int matchId, String winner) throws SQLException {
        String sql = "BEGIN proc_update_match_winner(?,?); END;";
        try (CallableStatement cs = DBConnection.getConnection().prepareCall(sql)) {
            cs.setInt(1, matchId);
            cs.setString(2, winner);
            cs.execute();
        }
    }

    public List<Venue> getAllVenues() throws SQLException {
        List<Venue> list = new ArrayList<>();
        String sql = "SELECT venue_id, venue_name, city FROM VENUE ORDER BY venue_name";
        try (Statement st = DBConnection.getConnection().createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next())
                list.add(new Venue(rs.getInt("venue_id"), rs.getString("venue_name"), rs.getString("city")));
        }
        return list;
    }

    /** Uses proc_match_boxscore REF CURSOR */
    public List<Map<String, Object>> getBoxScore(int matchId) throws SQLException {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "BEGIN proc_match_boxscore(?,?); END;";
        try (CallableStatement cs = DBConnection.getConnection().prepareCall(sql)) {
            cs.setInt(1, matchId);
            cs.registerOutParameter(2, oracle.jdbc.OracleTypes.CURSOR);
            cs.execute();
            try (ResultSet rs = (ResultSet) cs.getObject(2)) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("player", rs.getString("player_name"));
                    row.put("position", rs.getString("position"));
                    row.put("team", rs.getString("team_name"));
                    row.put("pts", rs.getInt("points"));
                    row.put("ast", rs.getInt("assists"));
                    row.put("reb", rs.getInt("rebounds"));
                    row.put("min", rs.getInt("minutes"));
                    row.put("venue", rs.getString("venue_name"));
                    row.put("winner", rs.getString("winner"));
                    list.add(row);
                }
            }
        }
        return list;
    }
}
