<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>

<%
HttpSession session1 = request.getSession(false);

if(session1 == null || session1.getAttribute("user_id") == null){
    response.sendRedirect("login.html");
    return;
}

Integer userId = (Integer) session1.getAttribute("user_id");

String dbURL = "jdbc:mysql://database-1.c3es86wmeqrs.ap-south-1.rds.amazonaws.com:3306/marketplace";
String dbUser = "admin";
String dbPass = "admin1234";

String username = "";
int totalProjects = 0;
double totalSales = 0;
double totalWithdraw = 0;
double balance = 0;

try{

    Class.forName("com.mysql.cj.jdbc.Driver");

    Connection con = DriverManager.getConnection(dbURL, dbUser, dbPass);

    /*
    =====================================
    GET USERNAME
    =====================================
    */

    PreparedStatement userStmt = con.prepareStatement(
        "SELECT username FROM user WHERE id=?"
    );

    userStmt.setInt(1, userId);

    ResultSet userRs = userStmt.executeQuery();

    if(userRs.next()){
        username = userRs.getString("username");
    }

    userRs.close();
    userStmt.close();

    /*
    =====================================
    TOTAL PROJECTS
    =====================================
    */

    PreparedStatement projectStmt = con.prepareStatement(
        "SELECT COUNT(*) FROM projects WHERE developer_id=?"
    );

    projectStmt.setInt(1, userId);

    ResultSet projectRs = projectStmt.executeQuery();

    if(projectRs.next()){
        totalProjects = projectRs.getInt(1);
    }

    projectRs.close();
    projectStmt.close();

    /*
    =====================================
    TOTAL SALES
    =====================================
    */

    PreparedStatement salesStmt = con.prepareStatement(
        "SELECT SUM(p.amount) " +
        "FROM purchases p " +
        "JOIN projects pr ON p.project_id = pr.project_id " +
        "WHERE pr.developer_id=?"
    );

    salesStmt.setInt(1, userId);

    ResultSet salesRs = salesStmt.executeQuery();

    if(salesRs.next()){
        totalSales = salesRs.getDouble(1);
    }

    salesRs.close();
    salesStmt.close();

    /*
    =====================================
    TOTAL WITHDRAW
    =====================================
    */

    PreparedStatement withdrawStmt = con.prepareStatement(
        "SELECT SUM(amount) FROM withdrawals WHERE developer_id=?"
    );

    withdrawStmt.setInt(1, userId);

    ResultSet withdrawRs = withdrawStmt.executeQuery();

    if(withdrawRs.next()){
        totalWithdraw = withdrawRs.getDouble(1);
    }

    withdrawRs.close();
    withdrawStmt.close();

    balance = totalSales - totalWithdraw;

    con.close();

}catch(Exception e){
    out.println("<h3 style='color:red'>" + e.getMessage() + "</h3>");
}
%>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Developer Dashboard</title>

<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">

<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" rel="stylesheet">

<style>

body{
    background-image: linear-gradient(to top, #fbc2eb 0%, #a6c1ee 100%);
    font-family: 'Segoe UI', sans-serif;
}

.navbar{
    background-color:#343a40;
}

.navbar-brand,
.nav-link,
.dropdown-toggle{
    color:white !important;
}

.main-content{
    padding:30px;
}

.card{
    border:none;
    border-radius:12px;
    box-shadow:0 4px 10px rgba(0,0,0,0.08);
}

.dynamic-banner{
    width:100%;
    height:250px;
    margin-bottom:30px;
}

.dynamic-banner img{
    width:100%;
    height:100%;
    object-fit:cover;
    border-radius:10px;
}

.profile-img{
    width:40px;
    height:40px;
    border-radius:50%;
}

.section-title{
    font-size:1.5rem;
    font-weight:bold;
    margin:30px 0 15px;
}

</style>

</head>

<body>

<nav class="navbar navbar-expand-lg navbar-dark">

<div class="container-fluid">

<a class="navbar-brand" href="#">Marketplace</a>

<button class="navbar-toggler"
        type="button"
        data-bs-toggle="collapse"
        data-bs-target="#navbarContent">

<span class="navbar-toggler-icon"></span>

</button>

<div class="collapse navbar-collapse justify-content-end" id="navbarContent">

<ul class="navbar-nav align-items-center">

<li class="nav-item">
<a class="nav-link" href="developer/upload_project.html">
Upload Project
</a>
</li>

<li class="nav-item">
<a class="nav-link" href="developer/project_sales.jsp">
My Projects & Sales
</a>
</li>

<li class="nav-item">
<a class="nav-link" href="developer/withdraw.jsp">
Withdraw Earnings
</a>
</li>

<li class="nav-item">
<a class="nav-link" href="developer/history.jsp">
Withdraw History
</a>
</li>

<li class="nav-item dropdown">

<a class="nav-link dropdown-toggle d-flex align-items-center"
   href="#"
   role="button"
   data-bs-toggle="dropdown">

<img src="https://ui-avatars.com/api/?name=<%= username %>&background=0D8ABC&color=fff"
     class="profile-img me-2">

<span><%= username %></span>

</a>

<ul class="dropdown-menu dropdown-menu-end">

<li>
<a class="dropdown-item" href="developer/edit_profile.jsp">
Edit Profile
</a>
</li>

<li>
<a class="dropdown-item" href="logout.jsp">
Logout
</a>
</li>

</ul>

</li>

</ul>

</div>

</div>

</nav>

<div class="main-content">

<div class="dynamic-banner">
<img id="bannerImage" src="img/banner1.jpg">
</div>

<div class="row mb-4">

<div class="col-md-4">

<div class="card p-4 bg-primary text-white">

<h5>Total Projects</h5>

<h2><%= totalProjects %></h2>

</div>

</div>

<div class="col-md-4">

<div class="card p-4 bg-success text-white">

<h5>Total Sales</h5>

<h2>₹<%= totalSales %></h2>

</div>

</div>

<div class="col-md-4">

<div class="card p-4 bg-warning text-dark">

<h5>Available Balance</h5>

<h2>₹<%= balance %></h2>

</div>

</div>

</div>

<h3 class="section-title">
Recent Projects
</h3>

<%
try{

    Class.forName("com.mysql.cj.jdbc.Driver");

    Connection conn = DriverManager.getConnection(dbURL, dbUser, dbPass);

    PreparedStatement stmt = conn.prepareStatement(
        "SELECT title, technology, price, upload_date " +
        "FROM projects " +
        "WHERE developer_id=? " +
        "ORDER BY project_id DESC"
    );

    stmt.setInt(1, userId);

    ResultSet rs = stmt.executeQuery();

    boolean hasProjects = false;

    while(rs.next()){

        hasProjects = true;
%>

<div class="card p-3 mb-3">

<h5><%= rs.getString("title") %></h5>

<p>
<b>Technology:</b>
<%= rs.getString("technology") %>
</p>

<p>
<b>Price:</b>
₹<%= rs.getDouble("price") %>
</p>

<p>
<b>Uploaded:</b>
<%= rs.getTimestamp("upload_date") %>
</p>

</div>

<%
    }

    if(!hasProjects){
%>

<div class="alert alert-info">
No projects uploaded yet.
</div>

<%
    }

    rs.close();
    stmt.close();
    conn.close();

}catch(Exception e){

    out.println("<div class='alert alert-danger'>" + e.getMessage() + "</div>");
}
%>

</div>

<footer class="text-center text-white mt-5"
        style="background-color:#343a40;">

<div class="container p-4">

<section class="mb-4">

<a class="btn btn-outline-light btn-floating m-1" href="#">
<i class="fab fa-facebook-f"></i>
</a>

<a class="btn btn-outline-light btn-floating m-1" href="#">
<i class="fab fa-twitter"></i>
</a>

<a class="btn btn-outline-light btn-floating m-1" href="#">
<i class="fab fa-instagram"></i>
</a>

<a class="btn btn-outline-light btn-floating m-1" href="#">
<i class="fab fa-linkedin"></i>
</a>

<a class="btn btn-outline-light btn-floating m-1" href="#">
<i class="fab fa-github"></i>
</a>

</section>

</div>

<div class="text-center p-3"
     style="background-color:rgba(0,0,0,0.2);">

© 2025 Project Marketplace

</div>

</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

<script>

window.onload = () => {

const bannerImages = [
    "img/banner1.jpg",
    "img/banner2.jpg",
    "img/banner3.jpg"
];

const bannerImage = document.getElementById("bannerImage");

let currentIndex = 0;

setInterval(() => {

    currentIndex = (currentIndex + 1) % bannerImages.length;

    bannerImage.src = bannerImages[currentIndex];

}, 5000);

};

</script>

</body>

</html>
