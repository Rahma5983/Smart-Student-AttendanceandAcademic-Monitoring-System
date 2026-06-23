package com.student.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class DBConnection {
    // URL pointing to our database created in MySQL Workbench
    private static final String URL = "jdbc:mysql://localhost:3306/student_monitoring_db";
    private static final String USER = "root";       // <-- Change if your username is different
    private static final String PASSWORD = "rahmakhangoenka@555"; // <-- CHANGE THIS TO YOUR MYSQL PASSWORD

    public static Connection getConnection() {
        Connection conn = null;
        try {
            // This loads the MySQL driver JAR file we attached earlier
            Class.forName("com.mysql.cj.jdbc.Driver");
            conn = DriverManager.getConnection(URL, USER, PASSWORD);
            System.out.println("DATABASE CONNECTION SUCCESSFUL!");
        } catch (ClassNotFoundException e) {
            System.out.println("MySQL Driver not found! Did you add the JAR file?");
            e.printStackTrace();
        } catch (SQLException e) {
            System.out.println("Connection failed! Check your password or database name.");
            e.printStackTrace();
        }
        return conn;
    }
}