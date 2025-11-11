<%@page import="com.demo.DBCon"%>
<%@ page import="java.sql.*" %>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<%
    // Process POST request for accept/reject
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        String bookingIdStr = request.getParameter("bookingId");
        String action = request.getParameter("action");

        if (bookingIdStr != null && action != null) {
            Connection conn = null;
            PreparedStatement ps = null;
            try {
                int bookingId = Integer.parseInt(bookingIdStr);
                String newStatus = "pending";
                if ("accept".equalsIgnoreCase(action)) {
                    newStatus = "accepted";
                } else if ("reject".equalsIgnoreCase(action)) {
                    newStatus = "rejected";
                }

                conn = DBCon.getConnection();
                ps = conn.prepareStatement("UPDATE table_bookings SET status = ? WHERE id = ?");
                ps.setString(1, newStatus);
                ps.setInt(2, bookingId);
                int updated = ps.executeUpdate();

                if (updated > 0) {
                    out.println("<p style='color:green; text-align:center;'>Booking " + newStatus + " successfully.</p>");
                } else {
                    out.println("<p style='color:red; text-align:center;'>Booking update failed.</p>");
                }
            } catch (Exception e) {
                out.println("<p style='color:red; text-align:center;'>Error: " + e.getMessage() + "</p>");
            } finally {
                try { if (ps != null) ps.close(); } catch (Exception ex) {}
                try { if (conn != null) conn.close(); } catch (Exception ex) {}
            }
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Admin - Manage Bookings</title>
    <style>
      table { border-collapse: collapse; margin: 20px auto; width: 90%; }
      th, td { padding: 8px 12px; border: 1px solid #ccc; text-align: center; }
      th { background-color: #f5f5f5; }
      button { margin: 0 4px; padding: 6px 12px; cursor: pointer; }
      h2 { text-align: center; }
      form { display: inline; }
    </style>
</head>
<body>
<h2>Manage Bookings</h2>

<%
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;
    boolean hasBookings = false;

    try {
        conn = DBCon.getConnection();
        String sql = "SELECT id, name, booking_date, booking_time, guests, status FROM table_bookings ORDER BY booking_date DESC";
        ps = conn.prepareStatement(sql);
        rs = ps.executeQuery();
%>

<table>
    <tr>
        <th>Name</th>
        <th>Date</th>
        <th>Time</th>
        <th>Guests</th>
        <th>Status</th>
        <th>Action</th>
    </tr>

<%
        while (rs.next()) {
            hasBookings = true;
%>
    <tr>
        <td><%= rs.getString("name") %></td>
        <td><%= rs.getDate("booking_date") %></td>
        <td><%= rs.getTime("booking_time") %></td>
        <td><%= rs.getInt("guests") %></td>
        <td><%= rs.getString("status") %></td>
        <td>
            <% if ("pending".equalsIgnoreCase(rs.getString("status"))) { %>
                <form method="post" action="adminBookingStatus.jsp">
                    <input type="hidden" name="bookingId" value="<%= rs.getInt("id") %>" />
                    <button type="submit" name="action" value="accept" onclick="return confirm('Accept this booking?');">Accept</button>
                    <button type="submit" name="action" value="reject" onclick="return confirm('Reject this booking?');">Reject</button>
                </form>
            <% } else { %>
                No action
            <% } %>
        </td>
    </tr>
<%
        }
        if (!hasBookings) {
%>
    <tr><td colspan="6">No bookings found.</td></tr>
<%
        }
    } catch (Exception e) {
%>
    <tr><td colspan="6" style="color:red;">Error fetching bookings: <%= e.getMessage() %></td></tr>
<%
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ex) {}
        try { if (ps != null) ps.close(); } catch (Exception ex) {}
        try { if (conn != null) conn.close(); } catch (Exception ex) {}
    }
%>
</table>

</body>
</html>
