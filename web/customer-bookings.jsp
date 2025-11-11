<%@ page import="java.sql.*, com.demo.DBCon" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    // Get logged-in customer's email and role from session
    String customerEmail = (String) session.getAttribute("email");
    String role = (String) session.getAttribute("role");

    if (customerEmail == null || !"customer".equals(role)) {
        response.sendRedirect("Login.jsp");
        return;
    }

    // Display messages after canceling or errors
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Bookings Dashboard</title>
    <style>
        body { font-family: Arial, sans-serif; background: #f5f5f5; padding: 20px; }
        h1 { text-align: center; color: #2e8b57; margin-bottom: 20px; }
        .dashboard { display: flex; flex-wrap: wrap; justify-content: center; gap: 20px; }
        .card { background: #fff; width: 250px; border-radius: 10px; box-shadow: 0 6px 15px rgba(0,0,0,0.1); padding: 20px; display: flex; flex-direction: column; gap: 10px; position: relative; }
        .card h3 { margin: 0; color: #333; }
        .status { font-weight: bold; padding: 5px 10px; border-radius: 5px; width: fit-content; color: white; }
        .accepted { background-color: #28a745; }
        .pending { background-color: #ffc107; color: #333; }
        .rejected { background-color: #dc3545; }
        .canceled { background-color: #6c757d; }
        .buttons { display: flex; justify-content: space-between; margin-top: 10px; }
        .button { padding: 6px 10px; background-color: #2e8b57; color: white; text-decoration: none; border-radius: 5px; font-size: 12px; text-align: center; flex: 1; margin: 0 3px; cursor: pointer; border: none; }
        .button:hover { background-color: #256d47; }
        .cancel-button { background-color: #dc3545; }
        .cancel-button:hover { background-color: #b52b2b; }
        .center { text-align: center; margin-top: 20px; }
        /* Modal styling */
        .modal { display: none; position: fixed; z-index: 1000; left: 0; top: 0; width: 100%; height: 100%; overflow: auto; background-color: rgba(0,0,0,0.5); }
        .modal-content { background-color: #fff; margin: 10% auto; padding: 20px; border-radius: 10px; width: 300px; text-align: center; position: relative; }
        .close { position: absolute; top: 5px; right: 10px; color: #333; font-size: 20px; font-weight: bold; cursor: pointer; }
        .close:hover { color: red; }
        .qr-image { width: 200px; height: 200px; margin-top: 10px; }
    </style>
</head>
<body>

<h1>My Bookings</h1>

<%-- Show success or error messages --%>
<%
    if ("canceled".equals(msg)) {
%>
<p class="center" style="color:green;">Booking canceled successfully!</p>
<%
    } else if ("error".equals(msg)) {
%>
<p class="center" style="color:red;">Unable to cancel booking.</p>
<%
    }
%>

<div class="dashboard">
<%
    Connection conn = null;
    PreparedStatement ps = null;
    ResultSet rs = null;

    try {
        conn = DBCon.getConnection();
        ps = conn.prepareStatement("SELECT * FROM table_bookings WHERE email=? ORDER BY booking_date DESC");
        ps.setString(1, customerEmail);
        rs = ps.executeQuery();

        if (!rs.isBeforeFirst()) { // no bookings
%>
<p class="center">You have no bookings yet.</p>
<%
        } else {
            while (rs.next()) {
                String status = rs.getString("status");
                String statusClass = "pending";
                if ("accepted".equalsIgnoreCase(status)) statusClass = "accepted";
                else if ("rejected".equalsIgnoreCase(status)) statusClass = "rejected";
                else if ("canceled".equalsIgnoreCase(status)) statusClass = "canceled";

                int bookingId = rs.getInt("id");
%>
<div class="card">
    <h3>Booking #<%= bookingId %></h3>
    <p><strong>Date:</strong> <%= rs.getString("booking_date") %></p>
    <p><strong>Time:</strong> <%= rs.getString("booking_time") %></p>
    <p><strong>Guests:</strong> <%= rs.getInt("guests") %></p>
    <p class="status <%= statusClass %>"><%= status.toUpperCase() %></p>
    <div class="buttons">
        <button class="button" onclick="showQR('<%= bookingId %>')">QR</button>
        <a href="BookingPDFServlet?bookingId=<%= bookingId %>" class="button">PDF</a>
        <% if ("pending".equalsIgnoreCase(status)) { %>
        <form action="CancelBookingServlet" method="post" style="display:inline;">
            <input type="hidden" name="bookingId" value="<%= bookingId %>">
            <button type="submit" class="button cancel-button" onclick="return confirm('Are you sure you want to cancel this booking?');">Cancel</button>
        </form>
        <% } %>
    </div>
</div>
<%
            } // while
        } // else
    } catch (Exception e) {
        e.printStackTrace();
%>
<p class="center">Error loading your bookings.</p>
<%
    } finally {
        try { if (rs != null) rs.close(); } catch(Exception ex){}
        try { if (ps != null) ps.close(); } catch(Exception ex){}
        try { if (conn != null) conn.close(); } catch(Exception ex){}
    }
%>
</div>

<div class="center">
    <a href="customer-home.jsp" class="button">Home</a>
    <a href="book-table.html" class="button">Book New Table</a>
</div>

<!-- QR Modal -->
<div id="qrModal" class="modal">
    <div class="modal-content">
        <span class="close" onclick="closeQR()">&times;</span>
        <h3>Your Booking QR Code</h3>
        <img id="qrImage" class="qr-image" src="" alt="QR Code">
    </div>
</div>

<script>
    function showQR(bookingId) {
        document.getElementById('qrImage').src = "QRCodeServlet?bookingId=" + bookingId;
        document.getElementById('qrModal').style.display = "block";
    }

    function closeQR() {
        document.getElementById('qrModal').style.display = "none";
    }

    window.onclick = function(event) {
        var modal = document.getElementById('qrModal');
        if (event.target == modal) {
            modal.style.display = "none";
        }
    }
</script>

</body>
</html>
