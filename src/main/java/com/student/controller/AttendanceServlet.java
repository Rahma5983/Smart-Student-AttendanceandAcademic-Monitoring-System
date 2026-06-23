package com.student.controller;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import com.student.util.DBConnection;

@WebServlet("/AttendanceServlet")
public class AttendanceServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String subjectCode = request.getParameter("subjectCode");
        
        // 1. Get the list of roll numbers that were checked (Present) from the UI
        String[] presentArray = request.getParameterValues("attendanceStatus");
        List<String> presentStudents = presentArray != null ? Arrays.asList(presentArray) : Arrays.asList();

        String insertQuery = "INSERT INTO attendance (roll_number, subject_code, status, date) VALUES (?, ?, ?, CURDATE())";
        String fetchRosterQuery = "SELECT roll_number FROM students";

        try (Connection conn = DBConnection.getConnection()) {
            if (conn != null) {
                // 2. Fetch all active roll numbers dynamically from the database
                List<String> fullRoster = new ArrayList<>();
                try (PreparedStatement psRoster = conn.prepareStatement(fetchRosterQuery);
                     ResultSet rs = psRoster.executeQuery()) {
                    while (rs.next()) {
                        fullRoster.add(rs.getString("roll_number"));
                    }
                }

                // 3. Loop through the live database roster and mark records
                try (PreparedStatement psInsert = conn.prepareStatement(insertQuery)) {
                    for (String roll : fullRoster) {
                        psInsert.setString(1, roll);
                        psInsert.setString(2, subjectCode);
                        
                        // Check if the student's roll number was in the checkbox array
                        if (presentStudents.contains(roll)) {
                            psInsert.setString(3, "PRESENT");
                        } else {
                            psInsert.setString(3, "ABSENT");
                        }
                        psInsert.addBatch();
                    }
                    psInsert.executeBatch(); // Saves everything to MySQL seamlessly
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // Redirect back with the success flag banner parameter
        response.sendRedirect("facultyDashboard.jsp?status=success");
    }
}