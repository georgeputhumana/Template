<%-- 
    Document   : checkout
    Created on : 9 Oct, 2025, 10:56:48 AM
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
    if (cart == null || cart.isEmpty()) {
        response.sendRedirect("cart.jsp");
        return;
    }

    double grandTotal = 0;
    for (CartItem item : cart) {
        grandTotal += item.price * item.qty;
    }

    DecimalFormat df = new DecimalFormat("#,##0.00");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Checkout - Order To Go</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css">
</head>
<body class="bg-light">
<div class="container mt-5">
    <h2 class="text-center mb-4">Checkout</h2>

    <div class="row">
        <div class="col-md-6">
            <div class="card shadow-sm mb-4">
                <div class="card-header bg-dark text-white">Your Order</div>
                <div class="card-body">
                    <ul class="list-group">
                        <% for (CartItem item : cart) { %>
                            <li class="list-group-item d-flex justify-content-between align-items-center">
                                <%= item.name %> (x<%= item.qty %>)
                                <span>$<%= df.format(item.price * item.qty) %></span>
                            </li>
                        <% } %>
                    </ul>
                    <hr>
                    <h5 class="text-end">Total: $<%= df.format(grandTotal) %></h5>
                </div>
            </div>
        </div>

        <div class="col-md-6">
            <form action="placeOrder.jsp" method="post" class="card shadow-sm p-4 bg-white">
                <h5 class="mb-3">Customer Details</h5>
                <div class="mb-3">
                    <label class="form-label">Full Name</label>
                    <input type="text" name="name" class="form-control" required>
                </div>
                <div class="mb-3">
                    <label class="form-label">Email</label>
                    <input type="email" name="email" class="form-control">
                </div>
                <div class="mb-3">
                    <label class="form-label">Phone</label>
                    <input type="text" name="phone" class="form-control" required>
                </div>
                <div class="mb-3">
                    <label class="form-label">Payment Method</label>
                    <select name="payment" class="form-select" required>
                        <option value="Cash on Pickup">Cash on Pickup</option>
                        <option value="Credit Card">Credit Card</option>
                        <option value="Online Payment">Online Payment</option>
                    </select>
                </div>

                <input type="hidden" name="total" value="<%= grandTotal %>">

                <div class="text-end">
                    <button type="submit" class="btn btn-success btn-lg">Place Order →</button>
                </div>
            </form>
        </div>
    </div>
</div>
</body>
</html>

