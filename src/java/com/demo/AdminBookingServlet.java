package com.demo;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/AdminBookingServlet")
public class AdminBookingServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String bookingId = request.getParameter("bookingId");
        String action = request.getParameter("action"); // accept or reject

        String newStatus = "pending";
        if ("accept".equalsIgnoreCase(action)) {
            newStatus = "accepted";
        } else if ("reject".equalsIgnoreCase(action)) {
            newStatus = "rejected";
        }

        try (Connection conn = DBCon.getConnection()) {
            String sql = "UPDATE table_bookings SET status = ? WHERE id = ?";
            try (PreparedStatement stmt = conn.prepareStatement(sql)) {
                stmt.setString(1, newStatus);
                stmt.setInt(2, Integer.parseInt(bookingId));
                stmt.executeUpdate();
            }
            response.sendRedirect("adminBookingStatus.jsp?msg=Booking+updated+successfully");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("adminBookingStatus.jsp?msg=Error+updating+booking");
        }
    }

   // redirect to bookings page on GET
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Redirect GET requests to the admin bookings page instead of sending 405
        response.sendRedirect("adminBookingStatus.jsp");
    }
}

