package dao;

import model.Coach;
import util.DBConnection;

import java.sql.*;
import java.util.*;

public class CoachDAO {

    public List<Coach> getAllCoaches() throws SQLException {
        List<Coach> list = new ArrayList<>();
        String sql = "SELECT coach_id, coach_name, experience FROM COACH ORDER BY coach_name";
        try (Statement st = DBConnection.getConnection().createStatement();
                ResultSet rs = st.executeQuery(sql)) {
            while (rs.next())
                list.add(new Coach(rs.getInt("coach_id"), rs.getString("coach_name"), rs.getInt("experience")));
        }
        return list;
    }

    public int addCoach(Coach c) throws SQLException {
        String sql = "BEGIN proc_add_coach(?,?,?); END;";
        try (CallableStatement cs = DBConnection.getConnection().prepareCall(sql)) {
            cs.setString(1, c.getCoachName());
            cs.setInt(2, c.getExperience());
            cs.registerOutParameter(3, Types.NUMERIC);
            cs.execute();
            return cs.getInt(3);
        }
    }

    public boolean updateCoach(Coach c) throws SQLException {
        String sql = "UPDATE COACH SET coach_name=?, experience=? WHERE coach_id=?";
        try (PreparedStatement ps = DBConnection.getConnection().prepareStatement(sql)) {
            ps.setString(1, c.getCoachName());
            ps.setInt(2, c.getExperience());
            ps.setInt(3, c.getCoachId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean deleteCoach(int id) throws SQLException {
        String sql = "DELETE FROM COACH WHERE coach_id=?";
        try (PreparedStatement ps = DBConnection.getConnection().prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }
}
