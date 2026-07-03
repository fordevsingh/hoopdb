package dao;

import model.Team;
import util.DBConnection;

import java.sql.*;
import java.util.*;

public class TeamDAO {

    public List<Team> getAllTeams() throws SQLException {
        List<Team> list = new ArrayList<>();
        String sql = "SELECT team_id, team_name, city, coach_id, TO_CHAR(start_date,'YYYY-MM-DD') AS start_date FROM TEAM ORDER BY team_name";
        try (Statement st = DBConnection.getConnection().createStatement();
             ResultSet rs = st.executeQuery(sql)) {
            while (rs.next()) {
                list.add(new Team(
                        rs.getInt("team_id"),
                        rs.getString("team_name"),
                        rs.getString("city"),
                        rs.getInt("coach_id"),
                        rs.getString("start_date")));
            }
        }
        return list;
    }

    /** Uses proc_add_team — validates coach exists, uses sequence for ID */
    public int addTeam(Team t) throws SQLException {
        String sql = "BEGIN proc_add_team(?,?,?,?); END;";
        try (CallableStatement cs = DBConnection.getConnection().prepareCall(sql)) {
            cs.setString(1, t.getTeamName());
            cs.setString(2, t.getCity());
            cs.setInt(3, t.getCoachId());
            cs.registerOutParameter(4, Types.NUMERIC);
            cs.execute();
            return cs.getInt(4);
        }
    }
}
