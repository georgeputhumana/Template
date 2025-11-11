package com.demo;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;

@WebServlet("/CancelBookingServlet")
public class CancelBookingServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String bookingIdStr = request.getParameter("bookingId");
        HttpSession session = request.getSession();
        String customerEmail = (String) session.getAttribute("email");

        if (bookingIdStr == null || customerEmail == null) {
            response.sendRedirect("customer-bookings.jsp");
            return;
        }

        try (Connection conn = DBCon.getConnection()) {
            String sql = "UPDATE table_bookings SET status='canceled' WHERE id=? AND email=? AND status='pending'";
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, Integer.parseInt(bookingIdStr));
                ps.setString(2, customerEmail);
                int updated = ps.executeUpdate();
                if (updated > 0) {
                    response.sendRedirect("customer-bookings.jsp?msg=canceled");
                } else {
                    response.sendRedirect("customer-bookings.jsp?msg=error");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("customer-bookings.jsp?msg=error");
        }
    }
}
