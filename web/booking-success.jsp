<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Booking Success</title>
    <style>
        body { font-family: Arial; background: #f9f9f9; text-align: center; padding: 50px; }
        .container { background: #fff; display: inline-block; padding: 30px 50px; border-radius: 10px; box-shadow: 0 0 10px rgba(0,0,0,0.1); }
        h1 { color: #2e8b57; }
        .button { display: inline-block; margin: 10px; padding: 10px 20px; background-color: #2e8b57; color: white; border-radius: 6px; text-decoration: none; }
        .button:hover { background-color: #256d47; }
    </style>
</head>
<body>
<div class="container">
    <h1>✅ Booking Successful!</h1>
    <p>Your table has been booked successfully. Admin will review your booking soon.</p>

    <%
        String bookingId = request.getParameter("bookingId");
        if (bookingId != null) {
    %>
        <p><strong>Your Booking ID:</strong> <%= bookingId %></p>
        <a href="booking-status.jsp?bookingId=<%= bookingId %>" class="button">View Booking Status</a>
    <%
        } else {
    %>
        <p>Booking ID not available. Contact support.</p>
    <%
        }
    %>

    <br>
    <a href="book-table.html" class="button">Book Another Table</a>
    <a href="customer-home.jsp" class="button">Go Home</a>
</div>
</body>
</html>
