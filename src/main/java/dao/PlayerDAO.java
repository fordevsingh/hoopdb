package dao;

import model.Player;
import util.DBConnection;

import java.sql.*;
import java.util.*;

public class PlayerDAO {

    public List<Player> getAllPlayers() throws SQLException {
        List<Player> list = new ArrayList<>();
        String sql = """
                SELECT p.player_id, p.player_name, p.position, p.height, p.weight,
                       t.team_name
                FROM PLAYER p
                LEFT JOIN BELONGS_TO b ON b.player_id = p.player_id
                LEFT JOIN TEAM t ON t.team_id = b.team_id
                ORDER BY p.player_name
                """;
        try (Statement st = DBConnection.getConnection().createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                Player pl = new Player(
                        rs.getInt("player_id"),
                        rs.getString("player_name"),
                        rs.getString("position"),
                        rs.getDouble("height"),
                        rs.getDouble("weight"));
                pl.setTeamName(rs.getString("team_name"));
                list.add(pl);
            }
        }
        return list;
    }

    /** Uses proc_add_player — returns auto-generated ID from sequence */
    public int addPlayer(Player p) throws SQLException {
        String sql = "BEGIN proc_add_player(?,?,?,?,?); END;";
        try (CallableStatement cs = DBConnection.getConnection().prepareCall(sql)) {
            cs.setString(1, p.getPlayerName());
            cs.setString(2, p.getPosition());
            cs.setDouble(3, p.getHeight());
            cs.setDouble(4, p.getWeight());
            cs.registerOutParameter(5, Types.NUMERIC);
            cs.execute();
            return cs.getInt(5);
        }
    }

    /** Uses proc_delete_player (cascades PERFORMANCE + BELONGS_TO) */
    public void deletePlayer(int playerId) throws SQLException {
        String sql = "BEGIN proc_delete_player(?); END;";
        try (CallableStatement cs = DBConnection.getConnection().prepareCall(sql)) {
            cs.setInt(1, playerId);
            cs.execute();
        }
    }

    /** Uses proc_search_player (partial name, case-insensitive) */
    public List<Player> search(String name) throws SQLException {
        List<Player> list = new ArrayList<>();
        String sql = "BEGIN proc_search_player(?,?); END;";
        try (CallableStatement cs = DBConnection.getConnection().prepareCall(sql)) {
            cs.setString(1, name);
            cs.registerOutParameter(2, oracle.jdbc.OracleTypes.CURSOR);
            cs.execute();
            try (ResultSet rs = (ResultSet) cs.getObject(2)) {
                while (rs.next()) {
                    Player pl = new Player(
                            rs.getInt("player_id"),
                            rs.getString("player_name"),
                            rs.getString("position"),
                            rs.getDouble("height"),
                            rs.getDouble("weight"));
                    pl.setTeamName(rs.getString("team_name"));
                    list.add(pl);
                }
            }
        }
        return list;
    }
}
