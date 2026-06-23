<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.student.model.User" %>
<%@ page import="com.student.util.DBConnection" %>
<%@ page import="java.sql.*" %>
<%
    // 1. Verify user session validity
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || !"STUDENT".equals(currentUser.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }

    // 2. Map dynamic login profile roll number 
    String studentRoll = currentUser.getRollNumber(); 
    if (studentRoll == null) {
        studentRoll = "S101"; // Fallback safety configuration
    }
    
    // Live metric global counters
    int totalClasses = 0;
    int classesAttended = 0;
    int overallPercentage = 0;

    // 3. Process Live Cumulative Attendance Figures
    try (Connection conn = DBConnection.getConnection()) {
        if (conn != null) {
            String summaryQuery = "SELECT COUNT(*) as total, SUM(CASE WHEN status = 'PRESENT' THEN 1 ELSE 0 END) as attended FROM attendance WHERE roll_number = ?";
            try (PreparedStatement ps = conn.prepareStatement(summaryQuery)) {
                ps.setString(1, studentRoll);
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next() && rs.getInt("total") > 0) {
                        totalClasses = rs.getInt("total");
                        classesAttended = rs.getInt("attended");
                        overallPercentage = (classesAttended * 100) / totalClasses;
                    }
                }
            }
        }
    } catch (Exception e) { 
        e.printStackTrace(); 
    }
%>
<html>
<head>
    <title>Smart Student System - Dashboard</title>
</head>
<body style="font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #f8f9fa; margin: 0; padding: 0;">

    <div style="background-color: #0056b3; color: white; padding: 15px 30px; display: flex; justify-content: space-between; align-items: center;">
        <h2 style="margin: 0;">Smart Student System</h2>
        <div style="display: flex; align-items: center; gap: 20px;">
            <button onclick="window.print()" style="background-color: #ffc107; color: #333; border: none; padding: 8px 16px; font-weight: bold; border-radius: 4px; cursor: pointer; transition: 0.2s;">
                🖨️ Download Report
            </button>
            <span style="font-weight: bold;">Welcome, <%= currentUser.getUsername() %> (Student)</span>
            <a href="login.jsp" style="color: white; text-decoration: none; font-weight: bold; border-left: 1px solid rgba(255,255,255,0.3); padding-left: 15px;">Logout</a>
        </div>
    </div>

    <div style="max-width: 1000px; margin: 40px auto; padding: 20px;">
        
        <h3 style="color: #333; border-bottom: 2px solid #0056b3; padding-bottom: 10px; margin-top: 0;">Your Live Attendance Summary</h3>
        <div style="display: flex; gap: 20px; margin-bottom: 35px; margin-top: 20px;">
            <div style="flex: 1; background: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.08); border-left: 5px solid #28a745; text-align: center;">
                <h4 style="margin: 0; color: #666; font-size: 14px; text-transform: uppercase;">Overall Attendance</h4>
                <p style="font-size: 32px; font-weight: bold; margin: 10px 0 0 0; color: #28a745;"><%= totalClasses > 0 ? overallPercentage + "%" : "N/A" %></p>
            </div>
            <div style="flex: 1; background: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.08); border-left: 5px solid #0056b3; text-align: center;">
                <h4 style="margin: 0; color: #666; font-size: 14px; text-transform: uppercase;">Total Classes</h4>
                <p style="font-size: 32px; font-weight: bold; margin: 10px 0 0 0; color: #0056b3;"><%= totalClasses %></p>
            </div>
            <div style="flex: 1; background: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.08); border-left: 5px solid #dc3545; text-align: center;">
                <h4 style="margin: 0; color: #666; font-size: 14px; text-transform: uppercase;">Classes Attended</h4>
                <p style="font-size: 32px; font-weight: bold; margin: 10px 0 0 0; color: #dc3545;"><%= classesAttended %></p>
            </div>
        </div>

        <div style="background: white; padding: 22px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.08); margin-bottom: 40px;">
            <h4 style="margin-top: 0; color: #333; font-size: 16px; border-bottom: 1px solid #eee; padding-bottom: 10px;">Live Subject Breakdown</h4>
            <table style="width: 100%; border-collapse: collapse; text-align: left; margin-top: 10px;">
                <thead>
                    <tr style="background-color: #f8f9fa; border-bottom: 2px solid #dee2e6;">
                        <th style="padding: 12px; color: #555;">Subject Code</th>
                        <th style="padding: 12px; color: #555;">Attended / Total Classes</th>
                        <th style="padding: 12px; color: #555;">Computed Percentage</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    try (Connection conn = DBConnection.getConnection()) {
                        if (conn != null) {
                            String subjectQuery = "SELECT subject_code, COUNT(*) as subTotal, " +
                                                  "SUM(CASE WHEN status = 'PRESENT' THEN 1 ELSE 0 END) as subAttended " +
                                                  "FROM attendance WHERE roll_number = ? GROUP BY subject_code";
                            try (PreparedStatement ps = conn.prepareStatement(subjectQuery)) {
                                ps.setString(1, studentRoll);
                                try (ResultSet rs = ps.executeQuery()) {
                                    while (rs.next()) {
                                        String subCode = rs.getString("subject_code");
                                        int subTotal = rs.getInt("subTotal");
                                        int subAttended = rs.getInt("subAttended");
                                        int subPct = (subAttended * 100) / subTotal;
                %>
                    <tr style="border-bottom: 1px solid #f1f1f1;">
                        <td style="padding: 14px; font-weight: bold; color: #2c3e50;"><%= subCode %></td>
                        <td style="padding: 14px; color: #555;"><%= subAttended %> / <%= subTotal %></td>
                        <td style="padding: 14px; font-weight: bold; color: #0056b3;"><%= subPct %>%</td>
                    </tr>
                <%
                                    }
                                }
                            }
                        }
                    } catch (Exception e) { e.printStackTrace(); }
                %>
                </tbody>
            </table>
        </div>

        <h3 style="color: #333; border-bottom: 2px solid #0056b3; padding-bottom: 10px;">Academic Performance Analysis</h3>
        <div style="background: white; padding: 22px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.08); margin-top: 20px;">
            <table style="width: 100%; border-collapse: collapse; text-align: left;">
                <thead>
                    <tr style="background-color: #f8f9fa; border-bottom: 2px solid #dee2e6;">
                        <th style="padding: 12px; color: #555;">Subject Code</th>
                        <th style="padding: 12px; color: #555;">Assignment Score (30)</th>
                        <th style="padding: 12px; color: #555;">Term Exam Score (70)</th>
                        <th style="padding: 12px; color: #555;">Aggregated Marks (100)</th>
                        <th style="padding: 12px; color: #555;">Letter Grade</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    try (Connection conn = DBConnection.getConnection()) {
                        if (conn != null) {
                            String perfQuery = "SELECT * FROM academic_performance WHERE roll_number = ?";
                            try (PreparedStatement ps = conn.prepareStatement(perfQuery)) {
                                ps.setString(1, studentRoll);
                                try (ResultSet rs = ps.executeQuery()) {
                                    boolean hasPerformanceData = false;
                                    while (rs.next()) {
                                        hasPerformanceData = true;
                %>
                    <tr style="border-bottom: 1px solid #f1f1f1;">
                        <td style="padding: 14px; font-weight: bold; color: #2c3e50;"><%= rs.getString("subject_code") %></td>
                        <td style="padding: 14px; color: #555;"><%= rs.getInt("assignment_marks") %></td>
                        <td style="padding: 14px; color: #555;"><%= rs.getInt("exam_marks") %></td>
                        <td style="padding: 14px; font-weight: bold; color: #333;"><%= rs.getInt("total_marks") %></td>
                        <td style="padding: 14px;">
                            <span style="background-color: #e2f0fe; color: #0056b3; padding: 5px 12px; border-radius: 4px; font-weight: bold; font-size: 13px;">
                                <%= rs.getString("grade") %>
                            </span>
                        </td>
                    </tr>
                <%
                                    }
                                    if (!hasPerformanceData) {
                %>
                    <tr>
                        <td colspan="5" style="padding: 20px; text-align: center; color: #888; font-style: italic;">No performance marks records compiled yet for this user.</td>
                    </tr>
                <%
                                    }
                                }
                            }
                        }
                    } catch (Exception e) { e.printStackTrace(); }
                %>
                </tbody>
            </table>
        </div>

    </div>
</body>
</html>