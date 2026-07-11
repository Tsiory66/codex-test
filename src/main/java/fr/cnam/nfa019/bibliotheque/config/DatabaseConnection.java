package fr.cnam.nfa019.bibliotheque.config;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

public final class DatabaseConnection {
    private static DatabaseConnection instance;
    private final String url;
    private final String user;
    private final String password;

    private DatabaseConnection() {
        Properties properties = new Properties();
        try (InputStream input = getClass().getClassLoader().getResourceAsStream("database.properties")) {
            if (input != null) {
                properties.load(input);
            }
        } catch (IOException e) {
            throw new IllegalStateException("Impossible de lire database.properties", e);
        }
        this.url = System.getProperty("db.url", properties.getProperty("db.url", "jdbc:mysql://localhost:3306/bibliotheque_db"));
        this.user = System.getProperty("db.user", properties.getProperty("db.user", "root"));
        this.password = System.getProperty("db.password", properties.getProperty("db.password", ""));
    }

    public static synchronized DatabaseConnection getInstance() {
        if (instance == null) {
            instance = new DatabaseConnection();
        }
        return instance;
    }

    public Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, user, password);
    }
}
