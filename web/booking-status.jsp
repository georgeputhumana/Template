<%@ page import="java.sql.*, com.demo.DBCon" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Booking Status</title>
    <style>
        body { font-family: Arial; padding: 30px; }
        table { border-collapse: collapse; width: 60%; margin: 0 auto; }
        th, td { border: 1px solid #ccc; padding: 8px; text-align: left; }
        th { background: #f2f2f2; }
        .button { display: inline-block; margin: 10px; padding: 10px 20px; background-color: #2e8b57; color: white; border-radius: 6px; text-decoration: none; }
        .button:hover { background-color: #256d47; }
        .center { text-align: center; }
    </style>
</head>
<body>
<%
    String bookingId = request.getParameter("bookingId");

    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    if (bookingId != null) {
        try {
            conn = DBCon.getConnection();
            ps = conn.prepareStatement("SELECT * FROM table_bookings WHERE id=?");
            ps.setInt(1, Integer.parseInt(bookingId));
            rs = ps.executeQuery();

            if (rs.next()) {
%>
<h1 class="center">Booking Status</h1>
<table>
    <tr><th>Booking ID</th><td><%= rs.getInt("id") %></td></tr>
    <tr><th>Name</th><td><%= rs.getString("name") %></td></tr>
    <tr><th>Email</th><td><%= rs.getString("email") %></td></tr>
    <tr><th>Phone</th><td><%= rs.getString("phone") %></td></tr>
    <tr><th>Date</th><td><%= rs.getString("booking_date") %></td></tr>
    <tr><th>Time</th><td><%= rs.getString("booking_time") %></td></tr>
    <tr><th>Guests</th><td><%= rs.getInt("guests") %></td></tr>
    <tr><th>Message</th><td><%= rs.getString("message") %></td></tr>
    <tr><th>Status</th><td><%= rs.getString("status") %></td></tr>
</table>

<div class="center">
    <h3>Your Booking QR Code:</h3>
    <img src="QRCodeServlet?bookingId=<%= rs.getInt("id") %>" alt="QR Code">
    <br>
    <a href="BookingPDFServlet?bookingId=<%= rs.getInt("id") %>" class="button">Download PDF</a>
</div>

<%
            } else {
%>
<p>No booking found for ID: <%= bookingId %></p>
<%
            }
        } catch (Exception e) {
            e.printStackTrace();
%>
<p>Error loading booking details.</p>
<%
        } finally {
            try { if (rs != null) rs.close(); } catch(Exception ex){}
            try { if (ps != null) ps.close(); } catch(Exception ex){}
            try { if (conn != null) conn.close(); } catch(Exception ex){}
        }
    } else {
%>
<p>Missing booking ID in URL.</p>
<%
    }
%>
<br>
<a href="customer-home.jsp" class="button">Home</a>
<a href="book-table.html" class="button">Book Again</a>
</body>
</html>
