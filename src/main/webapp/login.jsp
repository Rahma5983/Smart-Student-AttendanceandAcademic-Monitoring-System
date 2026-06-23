<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>Login - Smart Student System</title>
</head>
<body style="font-family: Arial, sans-serif; background-color: #f4f4f4; text-align: center; margin-top: 100px;">

    <div style="width: 350px; margin: 0 auto; background: white; padding: 30px; border-radius: 8px; box-shadow: 0px 0px 10px #ccc;">
        <h2>System Login</h2>
        
        <% if (request.getAttribute("errorMessage") != null) { %>
            <p style="color: red; font-weight: bold;"><%= request.getAttribute("errorMessage") %></p>
        <% } %>

        <form action="LoginServlet" method="POST" autocomplete="off">
            <input type="text" name="fakeuser" style="display:none">
            <input type="password" name="fakepass" style="display:none">

            <div style="margin-bottom: 15px; text-align: left;">
                <label>Username:</label>
                <input type="text" name="systemAdminUser" required style="width: 100%; padding: 8px; margin-top: 5px;" autocomplete="new-password">
            </div>
            
            <div style="margin-bottom: 15px; text-align: left;">
                <label>Password:</label>
                <input type="password" name="systemAdminPass" required style="width: 100%; padding: 8px; margin-top: 5px;" autocomplete="new-password">
            </div>
            
            <div style="margin-bottom: 20px; text-align: left;">
                <label>Role:</label>
                <select name="role" style="width: 100%; padding: 8px; margin-top: 5px;">
                    <option value="STUDENT">Student</option>
                    <option value="FACULTY">Faculty / Teacher</option>
                </select>
            </div>
            
            <button type="submit" style="width: 100%; padding: 10px; background-color: #28a745; color: white; border: none; border-radius: 4px; cursor: pointer; font-weight: bold;">
                Login
            </button>
        </form>
    </div>

</body>
</html>