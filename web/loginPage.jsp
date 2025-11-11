<%-- 
    Document   : loginPage
    Created on : 23 Sep, 2025, 8:38:25 PM
    Author     : Admin
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>

<%
    if ("logout".equals(request.getParameter("action"))) {
        session.invalidate();
        response.sendRedirect("Login.jsp?loggedout=true");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Login - Pizza Restaurant</title>
<style>
    /* Reset some default */
    * {
        box-sizing: border-box;
        margin: 0;
        padding: 0;
        font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
    }

    body {
        background: #f7f4f4;
        display: flex;
        justify-content: center;
        align-items: center;
        height: 100vh;
    }

    .login-container {
        background: #fff;
        padding: 40px 30px;
        border-radius: 10px;
        box-shadow: 0 8px 20px rgba(0,0,0,0.1);
        width: 320px;
        text-align: center;
    }

    h2 {
        margin-bottom: 25px;
        color: #d35400;
    }

    input[type="email"],
    input[type="password"],
    select {
        width: 100%;
        padding: 12px 15px;
        margin: 10px 0 20px 0;
        border: 1px solid #ccc;
        border-radius: 6px;
        font-size: 14px;
        transition: border-color 0.3s ease;
    }

    input[type="email"]:focus,
    input[type="password"]:focus,
    select:focus {
        border-color: #d35400;
        outline: none;
    }

    button {
        background-color: #d35400;
        color: white;
        padding: 12px;
        width: 100%;
        border: none;
        border-radius: 6px;
        font-size: 16px;
        cursor: pointer;
        transition: background-color 0.3s ease;
    }

    button:hover {
        background-color: #e67e22;
    }

    p {
        margin-top: 20px;
        font-size: 14px;
    }

    a {
        color: #d35400;
        text-decoration: none;
        font-weight: 600;
    }

    a:hover {
        text-decoration: underline;
    }

    /* Responsive */
    @media (max-width: 400px) {
        .login-container {
            width: 90%;
            padding: 30px 20px;
        }
    }
</style>
</head>
<body>

<div class="login-container">
    <h2>Login</h2>
    
    
    <% 
        String error = (String) request.getAttribute("error");
        if (error != null) { 
    %>
        <div class="error-message"><%= error %></div>
    <% } %>

    <% if ("true".equals(request.getParameter("loggedout"))) { %>
        <div class="success-message">Logged out successfully!</div>
    <% } %>


    <form action="LoginServlet" method="post">
        <input type="email" name="email" placeholder="Email" required />
        <input type="password" name="password" placeholder="Password" required />
        <select name="role" required>
            <option value="" disabled selected>Select Role</option>
            <option value="customer">Customer</option>
            <option value="admin">Admin</option>
        </select>
        <button type="submit">Login</button>
    </form>

    <p>New user? <a href="register.jsp">Register here</a></p>
</div>

</body>
</html>

