<%-- 
    Document   : Ahomepage
    Created on : 6 Oct, 2025, 7:27:23 PM
    Author     : Admin
--%>

<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <title>Admin Dashboard - Pizza Delicious</title>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, shrink-to-fit=no">

    <!-- Google Fonts (matching your site) -->
    <link href="https://fonts.googleapis.com/css?family=Poppins:300,400,500,600,700" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css?family=Josefin+Sans" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css?family=Nothing+You+Could+Do" rel="stylesheet">

    <!-- Your Theme CSS Files (no Bootstrap) -->
    <link rel="stylesheet" href="css/open-iconic-bootstrap.min.css">
    <link rel="stylesheet" href="css/animate.css">
    <link rel="stylesheet" href="css/owl.carousel.min.css">
    <link rel="stylesheet" href="css/owl.theme.default.min.css">
    <link rel="stylesheet" href="css/magnific-popup.css">
    <link rel="stylesheet" href="css/aos.css">
    <link rel="stylesheet" href="css/ionicons.min.css">
    <link rel="stylesheet" href="css/flaticon.css">
    <link rel="stylesheet" href="css/icomoon.css">
    <link rel="stylesheet" href="css/style.css">

    <style>
        /* Global Styles */
        body { 
            font-family: 'Poppins', sans-serif; 
            background-color: #f8f9fa; 
            margin: 0; 
            padding: 0; 
        }
        .container { 
            max-width: 1200px; 
            margin: 0 auto; 
            padding: 0 15px; 
        }
        h1 { 
            font-family: 'Nothing You Could Do', cursive; 
            color: #ff6b35; /* Pizza theme orange */
            text-align: center; 
            margin: 20px 0; 
            font-size: 3em; 
        }
        h3 { 
            text-align: center; 
            color: #333; 
            margin-bottom: 20px; 
        }
        h4 { 
            color: #555; 
            margin-bottom: 10px; 
            font-size: 1.2em; 
        }

        /* Navbar Styles (Custom Responsive) */
        .navbar { 
            background-color: #000; 
            padding: 15px 0; 
            position: sticky; 
            top: 0; 
            z-index: 1000; 
        }
        .navbar .container { 
            display: flex; 
            justify-content: space-between; 
            align-items: center; 
        }
        .navbar-brand { 
            font-family: 'Josefin Sans', sans-serif; 
            color: #ff6b35 !important; 
            text-decoration: none; 
            font-size: 1.5em; 
            display: flex; 
            align-items: center; 
        }
        .navbar-brand span { 
            font-size: 2em; 
            margin-right: 10px; 
        }
        .navbar-brand small { 
            display: block; 
            font-size: 0.8em; 
            color: #ccc; 
        }
        .nav-menu { 
            display: flex; 
            list-style: none; 
            margin: 0; 
            padding: 0; 
        }
        .nav-item { 
            margin-left: 20px; 
        }
        .nav-link { 
            color: #fff !important; 
            text-decoration: none; 
            padding: 10px 15px; 
            transition: color 0.3s; 
        }
        .nav-link:hover, .nav-link.active { 
            color: #ff6b35 !important; 
        }
        .navbar-toggler { 
            background: none; 
            border: none; 
            color: #fff; 
            font-size: 1.5em; 
            cursor: pointer; 
            display: none; 
        }
        .nav-menu { 
            display: flex; 
        }

        /* Stats Cards (Flexbox Grid) */
        .stats-grid { 
            display: flex; 
            justify-content: space-around; 
            flex-wrap: wrap; 
            margin: 30px 0; 
        }
        .dashboard-card { 
            background: white; 
            border-radius: 10px; 
            box-shadow: 0 4px 8px rgba(0,0,0,0.1); 
            padding: 20px; 
            text-align: center; 
            margin: 10px; 
            flex: 1; 
            min-width: 200px; 
            max-width: 250px; 
            transition: transform 0.3s; 
        }
        .dashboard-card:hover { 
            transform: translateY(-5px); 
        }
        .total-card { border-left: 5px solid #007bff; }
        .pending-card { border-left: 5px solid orange; }
        .accepted-card { border-left: 5px solid green; }
        .rejected-card { border-left: 5px solid red; }
        .stat-number { 
            font-size: 2.5em; 
            font-weight: bold; 
            color: #333; 
            margin: 10px 0; 
        }

        /* Quick Actions */
        .quick-actions { 
            text-align: center; 
            margin-top: 40px; 
        }
        .quick-actions .btn { 
            display: inline-block; 
            margin: 10px; 
            padding: 12px 24px; 
            background-color: #007bff; 
            color: white; 
            text-decoration: none; 
            border-radius: 5px; 
            transition: background-color 0.3s; 
            font-size: 16px; 
            border: none; 
            cursor: pointer; 
        }
        .quick-actions .btn:hover { 
            background-color: #0056b3; 
        }
        .quick-actions .btn-warning { background-color: orange; }
        .quick-actions .btn-warning:hover { background-color: darkorange; }
        .quick-actions .btn-secondary { background-color: #6c757d; }
        .quick-actions .btn-secondary:hover { background-color: #545b62; }

        /* Section Padding */
        section { 
            padding: 50px 0; 
        }

        /* Mobile Responsiveness */
        @media (max-width: 768px) {
            .navbar .container { 
                flex-direction: column; 
                align-items: flex-start; 
            }
            .navbar-toggler { 
                display: block; 
                align-self: flex-end; 
                margin-top: 10px; 
            }
            .nav-menu { 
                display: none; 
                width: 100%; 
                flex-direction: column; 
                background-color: #000; 
            }
            .nav-menu.active { 
                display: flex; 
            }
            .nav-item { 
                margin: 0; 
                width: 100%; 
                text-align: center; 
            }
            .stats-grid { 
                flex-direction: column; 
                align-items: center; 
            }
            .dashboard-card { 
                max-width: 300px; 
                margin: 10px 0; 
            }
            h1 { font-size: 2em; }
        }
    </style>
</head>
<body>
    <!-- Admin Navbar (Custom CSS) -->
    <nav class="navbar">
        <div class="container">
            <a class="navbar-brand" href="index.html">
                <span class="flaticon-pizza-1"></span>Pizza<br><small>Delicious</small>
            </a>
            <button class="navbar-toggler" onclick="toggleMenu()">☰</button>
            <ul class="nav-menu" id="navMenu">
                <li class="nav-item"><a href="index.html" class="nav-link">Main Site</a></li>
                <li class="nav-item active"><a href="AdminHomeServlet" class="nav-link">Dashboard</a></li>
                <li class="nav-item"><a href="AdminBookingServlet" class="nav-link">Manage Bookings</a></li>
                <!-- Add more: e.g., <li class="nav-item"><a href="MenuServlet" class="nav-link">Manage Menu</a></li> -->
                <li class="nav-item"><a href="#" class="nav-link" onclick="alert('Logout functionality to be added')">Logout</a></li>
            </ul>
        </div>
    </nav>

    <!-- Dashboard Section -->
    <section>
        <div class="container">
            <h1>Admin Dashboard</h1>
            
            <!-- Stats Cards (Flexbox) -->
            <div class="stats-grid">
                <div class="dashboard-card total-card">
                    <h4>Total Bookings</h4>
                    <div class="stat-number"><c:out value="${stats.total}"/></div>
                </div>
                <div class="dashboard-card pending-card">
                    <h4>Pending</h4>
                    <div class="stat-number"><c:out value="${stats.pending}"/></div>
                </div>
                <div class="dashboard-card accepted-card">
                    <h4>Accepted</h4>
                    <div class="stat-number"><c:out value="${stats.accepted}"/></div>
                </div>
                <div class="dashboard-card rejected-card">
                    <h4>Rejected</h4>
                    <div class="stat-number"><c:out value="${stats.rejected}"/></div>
                </div>
            </div>

            <!-- Quick Actions -->
            <div class="quick-actions">
                <h3>Quick Actions</h3>
                <a href="AdminBookingServlet?status=pending" class="btn btn-warning">View Pending Bookings</a>
                <a href="AdminBookingServlet" class="btn btn-primary">View All Bookings</a>
                <a href="booking-table.html" class="btn btn-secondary">Test Booking (User  View)</a>
                <!-- Add more buttons as needed -->
            </div>
        </div>
    </section>

    <!-- Minimal JS for Navbar Toggle (No External Libs) -->
    <script>
        function toggleMenu() {
            const menu = document.getElementById('navMenu');
            menu.classList.toggle('active');
        }
    </script>

    <!-- Optional: Your Theme JS (for animations, etc.) -->
    <!-- <script src="js/main.js"></script> -->
</body>
</html>
