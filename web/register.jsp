<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=device-width, initial-scale=1" />
<title>Register - Pizza Restaurant</title>
<style>
    /* Same reset and fonts as login page */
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

    .register-container {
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

    input[type="text"],
    input[type="email"],
    input[type="password"] {
        width: 100%;
        padding: 12px 15px;
        margin: 10px 0 20px 0;
        border: 1px solid #ccc;
        border-radius: 6px;
        font-size: 14px;
        transition: border-color 0.3s ease;
    }

    input[type="text"]:focus,
    input[type="email"]:focus,
    input[type="password"]:focus {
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

    /* Error messages styling */
    .error-message {
        color: red;
        margin-bottom: 15px;
        font-size: 13px;
    }

    /* Responsive */
    @media (max-width: 400px) {
        .register-container {
            width: 90%;
            padding: 30px 20px;
        }
    }
</style>
</head>
<body>

<div class="register-container">
    <h2>Register</h2>

    <!-- Display error messages if any -->
    <% String error = request.getParameter("error");
       if ("exists".equals(error)) { %>
        <div class="error-message">User with this email already exists!</div>
    <% } else if ("exception".equals(error)) { %>
        <div class="error-message">Server error. Please try again later.</div>
    <% } %>

    <form action="RegisterServlet" method="post">
        <input type="text" name="name" placeholder="Full Name" required />
        <input type="email" name="email" placeholder="Email" required />
        <input type="password" name="password" placeholder="Password" required />
        <input type="text" name="phone" placeholder="Phone Number" />
        <button type="submit">Register</button>
    </form>

    <p>Already have an account? <a href="loginPage.jsp">Login here</a></p>
</div>

</body>
</html>
