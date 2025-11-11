<%-- 
    Document   : logout
    Created on : 23 Sep, 2025, 8:54:06 PM
    Author     : Admin
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
    <head>
        <meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
        <title>JSP Page</title>
    </head>
    <body>
       <%@ page session="true" %>
<%
    session.invalidate(); // Destroy session
    response.sendRedirect("loginPage.jsp"); // Redirect to login page
%>

    </body>
</html>
