package com.demo;
import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String phone = request.getParameter("phone");
        String role = "customer";  // default role on registration

        try (Connection con = DBCon.getConnection()) {

            // Check if email already exists
            String checkSql = "SELECT id FROM users WHERE email = ?";
            try (PreparedStatement checkStmt = con.prepareStatement(checkSql)) {
                checkStmt.setString(1, email);
                ResultSet rs = checkStmt.executeQuery();
                if (rs.next()) {
                    // Email already registered
                    response.sendRedirect("register.jsp?error=exists");
                    return;
                }
            }

            // Insert new user
            String insertSql = "INSERT INTO users (email, password, name, phone, role) VALUES (?, ?, ?, ?, ?)";
            try (PreparedStatement insertStmt = con.prepareStatement(insertSql)) {
                insertStmt.setString(1, email);
                insertStmt.setString(2, password); // In production, hash passwords!
                insertStmt.setString(3, name);
                insertStmt.setString(4, phone);
                insertStmt.setString(5, role);

                int rowCount = insertStmt.executeUpdate();
                if (rowCount > 0) {
                    // Registration successful — redirect to login page
                    response.sendRedirect("loginPage.jsp");
                } else {
                    // Registration failed
                    response.sendRedirect("register.jsp?error=exception");
                }
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("register.jsp?error=exception");
        }
    }
}
