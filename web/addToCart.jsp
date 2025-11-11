<%-- 
    Document   : addToCart
    Created on : 9 Oct, 2025, 10:55:02 AM
    Author     : Admin
--%>

<%@ page import="java.util.*" %>
<%
    // Define a small CartItem class (or use a model bean)
    class CartItem {
        String name;
        double price;
        int qty;
        CartItem(String n, double p, int q) { name = n; price = p; qty = q; }
    }

    // Get the cart from session, or create a new one
    List<CartItem> cart = (List<CartItem>) session.getAttribute("cart");
    if (cart == null) {
        cart = new ArrayList<CartItem>();
        session.setAttribute("cart", cart);
    }

    String name = request.getParameter("name");
    double price = Double.parseDouble(request.getParameter("price"));
    int qty = Integer.parseInt(request.getParameter("qty"));

    // Check if item already exists in cart
    boolean found = false;
    for (CartItem item : cart) {
        if (item.name.equals(name)) {
            item.qty += qty;
            found = true;
            break;
        }
    }

    if (!found) {
        cart.add(new CartItem(name, price, qty));
    }

    response.sendRedirect("cart.jsp"); // Go to cart after adding
%>
