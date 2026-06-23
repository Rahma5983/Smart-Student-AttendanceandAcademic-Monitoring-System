<%@ page import="java.sql.*" %>
<%@ page import="com.student.util.DBConnection" %>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.student.model.User" %>
<%
    // Ensure the user is actually logged in and is a Faculty member
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || !"FACULTY".equals(currentUser.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<html>
<head>
    <title>Faculty Dashboard - Smart Student System</title>
</head>
<body style="font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #f8f9fa; margin: 0; padding: 0;">

    <div style="background-color: #2c3e50; color: white; padding: 15px 30px; display: flex; justify-content: space-between; align-items: center;">
        <h2 style="margin: 0;">Smart Student System</h2>
        <div>
            <span style="margin-right: 20px; font-weight: bold;">Welcome, <%= currentUser.getUsername() %> (Faculty)</span>
            <a href="login.jsp" style="color: #ffc107; text-decoration: none; font-weight: bold;">Logout</a>
        </div>
    </div>

    <div style="max-width: 900px; margin: 40px auto; padding: 20px;">
        
        <div style="background: white; padding: 30px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1);">
            <h3 style="color: #2c3e50; margin-top: 0; border-bottom: 2px solid #2c3e50; padding-bottom: 10px;">Mark Daily Attendance</h3>
            <% if ("success".equals(request.getParameter("status"))) { %>
    <div style="background-color: #d4edda; color: #155724; padding: 12px; border-radius: 4px; margin-bottom: 20px; font-weight: bold; border-left: 5px solid #28a745;">
        ✓ Attendance roster recorded and saved successfully in database!
    </div>
<% } %>
            
            <form action="AttendanceServlet" method="POST" style="margin-top: 20px;">
                
                <div style="margin-bottom: 25px;">
                    <label style="font-weight: bold; color: #333; display: block; margin-bottom: 8px;">Select Subject & Class:</label>
                    <select name="subjectCode" style="width: 100%; max-width: 400px; padding: 10px; border: 1px solid #ccc; border-radius: 4px; font-size: 16px;">
                        <option value="CS102">CS102 - Java Programming (Section A)</option>
                        <option value="CS104">CS104 - Database Management Systems (Section B)</option>
                    </select>
                </div>

                <h4 style="color: #555; margin-bottom: 10px;">Student Roster</h4>
                <table style="width: 100%; border-collapse: collapse; text-align: left; margin-bottom: 25px;">
    <thead>
        <tr style="background-color: #ecf0f1; border-bottom: 2px solid #bdc3c7;">
            <th style="padding: 12px;">Roll Number</th>
            <th style="padding: 12px;">Student Name</th>
            <th style="padding: 12px; text-align: center;">Status (Present / Absent)</th>
        </tr>
    </thead>
    <tbody>
    <%
        // Dynamic fetch of the student roster straight from the MySQL table
        try (Connection conn = DBConnection.getConnection()) {
            if (conn != null) {
                String studentQuery = "SELECT * FROM students ORDER BY roll_number ASC";
                try (PreparedStatement ps = conn.prepareStatement(studentQuery);
                     ResultSet rs = ps.executeQuery()) {
                     
                    while (rs.next()) {
                        String roll = rs.getString("roll_number");
                        String name = rs.getString("name");
    %>
        <tr style="border-bottom: 1px solid #dee2e6;">
            <td style="padding: 12px; font-weight: bold;"><%= roll %></td>
            <td style="padding: 12px;"><%= name %></td>
            <td style="padding: 12px; text-align: center;">
                <input type="checkbox" name="attendanceStatus" value="<%= roll %>" checked style="width: 20px; height: 20px; cursor: pointer;">
            </td>
        </tr>
    <%
                    }
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
    %>
    </tbody>
</table>
                <button type="submit" style="background-color: #2c3e50; color: white; padding: 12px 30px; border: none; border-radius: 4px; font-size: 16px; font-weight: bold; cursor: pointer; transition: background 0.2s;">
                    Submit Attendance Sheet
                </button>
            </form>
        </div>

    </div>

</body>
</html>