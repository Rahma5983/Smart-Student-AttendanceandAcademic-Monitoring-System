package com.student.controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.student.dao.UserDAO;
import com.student.model.User;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private UserDAO userDAO = new UserDAO();

    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // Fetch values matching the updated JSP field names
        String username = request.getParameter("systemAdminUser");
        String password = request.getParameter("systemAdminPass");
        String role = request.getParameter("role");

        // Secure trim to clear out any accidental white spaces
        if(username != null) username = username.trim();
        if(password != null) password = password.trim();

        User loggedInUser = userDAO.validateUser(username, password, role);

        if (loggedInUser != null) {
            HttpSession session = request.getSession();
            session.setAttribute("currentUser", loggedInUser);

            if ("FACULTY".equals(loggedInUser.getRole())) {
                response.sendRedirect("facultyDashboard.jsp");
            } else if ("STUDENT".equals(loggedInUser.getRole())) {
                response.sendRedirect("studentDashboard.jsp");
            }
        } else {
            request.setAttribute("errorMessage", "Invalid Username, Password, or Role!");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }
}