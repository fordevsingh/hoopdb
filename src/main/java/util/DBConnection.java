package util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {

    // ── Change these three values to match your Oracle setup ──────────────
    private static final String URL = "jdbc:oracle:thin:@//localhost:1521/orclpdb1";
    private static final String USERNAME = "system";
    private static final String PASSWORD = "mypassword1";
    // ──────────────────────────────────────────────────────────────────────

    private static Connection conn = null;

    public static Connection getConnection() throws SQLException {
        if (conn == null || conn.isClosed()) {
            try {
                Class.forName("oracle.jdbc.driver.OracleDriver");
                conn = DriverManager.getConnection(URL, USERNAME, PASSWORD);
                System.out.println("✅  Connected to Oracle Database.");
            } catch (ClassNotFoundException e) {
                throw new SQLException(
                        "Oracle JDBC Driver not found. Make sure ojdbc8.jar is on classpath.\n" + e.getMessage());
            }
        }
        return conn;
    }

    public static void closeConnection() {
        try {
            if (conn != null && !conn.isClosed()) {
                conn.close();
                System.out.println("🔌  Database connection closed.");
            }
        } catch (SQLException e) {
            System.err.println("Error closing connection: " + e.getMessage());
        }
    }
}
