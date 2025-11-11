package com.demo;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/BookTableServlet")
public class BookTableServlet extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String date = request.getParameter("booking_date");
        String time = request.getParameter("booking_time");
        int guests = Integer.parseInt(request.getParameter("guests"));
        String message = request.getParameter("message");

        Connection conn = null;
        PreparedStatement stmt = null;
        ResultSet rs = null;

        try {
            conn = DBCon.getConnection();
            String sql = "INSERT INTO table_bookings (name, email, phone, booking_date, booking_time, guests, message, status) "
                       + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
            stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
            stmt.setString(1, name);
            stmt.setString(2, email);
            stmt.setString(3, phone);
            stmt.setDate(4, java.sql.Date.valueOf(date));
            stmt.setTime(5, java.sql.Time.valueOf(time + ":00"));
            stmt.setInt(6, guests);
            stmt.setString(7, message);
            stmt.setString(8, "pending");

            stmt.executeUpdate();

            rs = stmt.getGeneratedKeys();
            int bookingId = 0;
            if (rs.next()) {
                bookingId = rs.getInt(1);
            }

            response.sendRedirect("booking-success.jsp?bookingId=" + bookingId);

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("booking-error.jsp");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ex) {}
            try { if (stmt != null) stmt.close(); } catch (Exception ex) {}
            try { if (conn != null) conn.close(); } catch (Exception ex) {}
        }
    }
}
