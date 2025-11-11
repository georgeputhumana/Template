<%-- 
    Document   : placeOrder
    Created on : 9 Oct, 2025, 11:09:14 AM
    Author     : Admin
--%>

<%@ page import="java.sql.*, java.util.*, com.demo.DBCon" %>
<%
    // Get user info
    String name = request.getParameter("name");
    String email = request.getParameter("email");
    String phone = request.getParameter("phone");
    double total = Double.parseDouble(request.getParameter("total"));

    // Retrieve cart from session
    class CartItem {
        String name; double price; int qty;
        CartItem(String n, double p, int q) { name=n; price=p; qty=q; }
    }

    List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
    if (cart == null || cart.isEmpty()) {
        response.sendRedirect("menu.jsp");
        return;
    }

    Connection conn = null;
    PreparedStatement psOrder = null;
    PreparedStatement psItem = null;
    ResultSet rs = null;
    int orderId = 0;

    try {
        conn = DBCon.getConnection();

        // Insert into orders
        String sqlOrder = "INSERT INTO orders (name, email, phone, total_amount) VALUES (?, ?, ?, ?)";
        psOrder = conn.prepareStatement(sqlOrder, Statement.RETURN_GENERATED_KEYS);
        psOrder.setString(1, name);
        psOrder.setString(2, email);
        psOrder.setString(3, phone);
        psOrder.setDouble(4, total);
        psOrder.executeUpdate();

        rs = psOrder.getGeneratedKeys();
        if (rs.next()) orderId = rs.getInt(1);

        // Insert each item
        String sqlItem = "INSERT INTO order_items (order_id, item_name, price, quantity) VALUES (?, ?, ?, ?)";
        psItem = conn.prepareStatement(sqlItem);
        for (CartItem item : cart) {
            psItem.setInt(1, orderId);
            psItem.setString(2, item.name);
            psItem.setDouble(3, item.price);
            psItem.setInt(4, item.qty);
            psItem.addBatch();
        }
        psItem.executeBatch();

        session.removeAttribute("cart");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Order Confirmed</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
</head>
<body class="bg-light">
<div class="container text-center mt-5">
    <div class="alert alert-success shadow-sm">
        <h3>? Order Placed Successfully!</h3>
        <p>Thank you, <b><%= name %></b>! Your order ID is <b>#<%= orderId %></b>.</p>
        <p>We?ll contact you at <b><%= phone %></b> or <b><%= email %></b> when your order is ready.</p>
        <a href="menu.jsp" class="btn btn-primary mt-3">Back to Menu</a>
    </div>
</div>
</body>
</html>

<%
    } catch (Exception e) {
        e.printStackTrace();
        out.println("<h3 style='color:red'>Database Error: " + e.getMessage() + "</h3>");
    } finally {
        try { if (rs != null) rs.close(); } catch (Exception ignore) {}
        try { if (psOrder != null) psOrder.close(); } catch (Exception ignore) {}
        try { if (psItem != null) psItem.close(); } catch (Exception ignore) {}
        try { if (conn != null) conn.close(); } catch (Exception ignore) {}
    }
%>

