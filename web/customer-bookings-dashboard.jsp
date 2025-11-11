<%@ page import="java.sql.*, com.demo.DBCon" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String customerEmail = (String) session.getAttribute("email");
    String role = (String) session.getAttribute("role");
    if (customerEmail == null || !"customer".equals(role)) {
        response.sendRedirect("Login.jsp");
        return;
    }
    String msg = request.getParameter("msg");
%>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>My Bookings</title>
<style>
/* styles same as earlier; keep concise here */
body{font-family:Arial; background:#f5f5f5; padding:20px;}
h1{text-align:center;color:#2e8b57;margin-bottom:20px;}
.dashboard{display:flex;flex-wrap:wrap;justify-content:center;gap:20px;}
.card{background:#fff;width:260px;border-radius:10px;box-shadow:0 6px 15px rgba(0,0,0,0.08);padding:18px;display:flex;flex-direction:column;gap:8px;}
.status{font-weight:bold;padding:5px 8px;border-radius:5px;color:#fff;width:fit-content;}
.accepted{background:#28a745;}
.pending{background:#ffc107;color:#333;}
.rejected{background:#dc3545;}
.canceled{background:#6c757d;}
.buttons{display:flex;gap:6px;margin-top:8px;}
.button{flex:1;padding:8px 6px;background:#2e8b57;color:#fff;text-decoration:none;border-radius:6px;text-align:center;border:none;cursor:pointer;}
.cancel-button{background:#dc3545;}
.center{text-align:center;margin-top:20px;}
/* modal */
.modal{display:none;position:fixed;z-index:1000;left:0;top:0;width:100%;height:100%;background:rgba(0,0,0,0.5);}
.modal-content{background:#fff;margin:8% auto;padding:20px;border-radius:10px;width:320px;text-align:center;position:relative;}
.close{position:absolute;right:10px;top:6px;font-size:20px;cursor:pointer;}
.qr-image{width:260px;height:260px;margin-top:8px;}
</style>
</head>
<body>
<h1>My Bookings</h1>
<% if ("canceled".equals(msg)) { %>
  <p style="color:green;text-align:center;">Booking canceled successfully!</p>
<% } else if ("error".equals(msg)) { %>
  <p style="color:red;text-align:center;">Unable to cancel booking.</p>
<% } %>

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
        if (!rs.isBeforeFirst()) {
%>
  <p style="text-align:center;width:100%;">You have no bookings yet.</p>
<%
        } else {
            while (rs.next()) {
                int bookingId = rs.getInt("id");
                String status = rs.getString("status");
                String statusClass = "pending";
                if ("accepted".equalsIgnoreCase(status)) statusClass = "accepted";
                else if ("rejected".equalsIgnoreCase(status)) statusClass = "rejected";
                else if ("canceled".equalsIgnoreCase(status)) statusClass = "canceled";
%>
  <div class="card">
    <h3>Booking #<%= bookingId %></h3>
    <p><strong>Date:</strong> <%= rs.getString("booking_date") %></p>
    <p><strong>Time:</strong> <%= rs.getString("booking_time") %></p>
    <p><strong>Guests:</strong> <%= rs.getInt("guests") %></p>
    <p class="status <%= statusClass %>"><%= status.toUpperCase() %></p>
    <div class="buttons">
      <button class="button" onclick="showQR('<%= bookingId %>')">QR</button>
      <a class="button" href="BookingPDFServlet?bookingId=<%= bookingId %>">PDF</a>
      <% if ("pending".equalsIgnoreCase(status)) { %>
        <form action="CancelBookingServlet" method="post" style="margin:0;">
          <input type="hidden" name="bookingId" value="<%= bookingId %>">
          <button type="submit" class="button cancel-button" onclick="return confirm('Cancel this booking?');">Cancel</button>
        </form>
      <% } %>
    </div>
  </div>
<%
            } // end while
        } // else
    } catch (Exception e) {
        e.printStackTrace();
%>
  <p style="text-align:center;width:100%;">Error loading your bookings.</p>
<%
    } finally {
        try { if (rs != null) rs.close(); } catch(Exception ex){}
        try { if (ps != null) ps.close(); } catch(Exception ex){}
        try { if (conn != null) conn.close(); } catch(Exception ex){}
    }
%>
</div>

<div class="center">
  <a class="button" href="customer-home.jsp">Home</a>
  <a class="button" href="book-table.html">Book New Table</a>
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
    var ctx = '<%= request.getContextPath() %>';
    document.getElementById('qrImage').src = ctx + "/QRCodeServlet?bookingId=" + bookingId;
    document.getElementById('qrModal').style.display = 'block';
  }
  function closeQR() {
    document.getElementById('qrModal').style.display = 'none';
  }
  window.onclick = function(e) {
    var modal = document.getElementById('qrModal');
    if (e.target == modal) modal.style.display = 'none';
  };
</script>

</body>
</html>
