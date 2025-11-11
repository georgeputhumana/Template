package com.demo;
import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String role = request.getParameter("role");

        HttpSession session = request.getSession();

        try (Connection con = DBCon.getConnection()) {

            String sql = "SELECT * FROM users WHERE email = ? AND password = ? AND role = ?";
            try (PreparedStatement ps = con.prepareStatement(sql)) {
                ps.setString(1, email);
                ps.setString(2, password);  // Use hashed password in production!
                ps.setString(3, role);

                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        // Valid login
                        session.setAttribute("email", email);
                        session.setAttribute("role", role);
                        session.setAttribute("name", rs.getString("name"));

                        if ("admin".equals(role)) {
                            response.sendRedirect("Ahomepage.jsp");
                        } else {
                            response.sendRedirect("customer-home.jsp");
                        }
                        return;
                    }
                }
            }

            // If here, login failed
            response.sendRedirect("index.html?error=invalid");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("index.html?error=exception");
        }
    }
}
