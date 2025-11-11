<%-- 
    Document   : cart
    Created on : 9 Oct, 2025, 10:55:40 AM
    Author     : Admin
--%>

<%@ page import="java.util.*, java.text.DecimalFormat" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    class CartItem {
        String name;
        double price;
        int qty;
        CartItem(String n, double p, int q) { name = n; price = p; qty = q; }
    }

    List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
    if (cart == null) {
        cart = new ArrayList<CartItem>();
        session.setAttribute("cart", cart);
    }

    String removeIndex = request.getParameter("remove");
    if (removeIndex != null) {
        int i = Integer.parseInt(removeIndex);
        if (i >= 0 && i < cart.size()) cart.remove(i);
    }

    String updateIndex = request.getParameter("update");
    String qtyStr = request.getParameter("qty");
    if (updateIndex != null && qtyStr != null) {
        int i = Integer.parseInt(updateIndex);
        int newQty = Integer.parseInt(qtyStr);
        if (i >= 0 && i < cart.size() && newQty > 0)
            cart.get(i).qty = newQty;
    }

    DecimalFormat df = new DecimalFormat("#,##0.00");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Your Cart</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
</head>
<body class="bg-light">
<div class="container mt-5">
    <h2 class="text-center mb-4">🛒 Your Order To Go</h2>

    <% if (cart.isEmpty()) { %>
        <div class="alert alert-warning text-center">
            Your cart is empty. <a href="menu.jsp">Go back to menu</a>
        </div>
    <% } else { %>
        <table class="table table-bordered bg-white shadow-sm">
            <thead class="table-light">
            <tr>
                <th>#</th>
                <th>Item</th>
                <th>Price</th>
                <th>Qty</th>
                <th>Total</th>
                <th>Action</th>
            </tr>
            </thead>
            <tbody>
            <%
                double grandTotal = 0;
                for (int i = 0; i < cart.size(); i++) {
                    CartItem item = cart.get(i);
                    double total = item.price * item.qty;
                    grandTotal += total;
            %>
            <tr>
                <td><%= i + 1 %></td>
                <td><%= item.name %></td>
                <td>$<%= df.format(item.price) %></td>
                <td>
                    <form method="post" style="display:inline;">
                        <input type="hidden" name="update" value="<%= i %>">
                        <input type="number" name="qty" value="<%= item.qty %>" min="1" style="width:60px;">
                        <button type="submit" class="btn btn-sm btn-outline-primary">Update</button>
                    </form>
                </td>
                <td>$<%= df.format(total) %></td>
                <td>
                    <form method="post" style="display:inline;">
                        <input type="hidden" name="remove" value="<%= i %>">
                        <button type="submit" class="btn btn-sm btn-outline-danger">Remove</button>
                    </form>
                </td>
            </tr>
            <% } %>
            </tbody>
        </table>

        <div class="d-flex justify-content-between mt-4">
            <a href="menu.jsp" class="btn btn-secondary">← Continue Shopping</a>
            <h4>Total: $<%= df.format(grandTotal) %></h4>
        </div>

        <div class="text-end mt-3">
            <a href="checkout.jsp" class="btn btn-success btn-lg">Proceed to Checkout →</a>
        </div>
    <% } %>
</div>
</body>
</html>
