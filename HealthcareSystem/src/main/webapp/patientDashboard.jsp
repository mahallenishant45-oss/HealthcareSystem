<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.healthcare.model.User" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || !"PATIENT".equalsIgnoreCase(currentUser.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<jsp:include page="_header.jsp" />

<div class="container mt-5">
    <h1>Welcome, <%= currentUser.getUsername() %>!</h1>
    <p class="lead">You are logged in as <strong><%= currentUser.getRole() %></strong></p>

    <div class="row mt-4">
        <!-- Schedule Appointment -->
        <div class="col-md-6 mb-4">
            <div class="card bg-primary text-white">
                <div class="card-body">
                    <h5>Schedule New Appointment</h5>
                    <p>Book an appointment with an approved doctor.</p>
                    <a href="appointments?action=new" class="btn btn-light">Book Now</a>
                </div>
            </div>
        </div>

        <!-- Appointment History -->
        <div class="col-md-6 mb-4">
            <div class="card bg-secondary text-white">
                <div class="card-body">
                    <h5>View Appointment History</h5>
                    <p>Check your past and upcoming appointments.</p>
                   <a href="appointments?action=viewHistory" class="btn btn-primary">View Appointment History</a>

                </div>
            </div>
        </div>
    </div>

    <hr>
    <div class="text-center">
        <a href="LogoutServlet" class="btn btn-danger">Log Out</a>

    </div>
</div>

<jsp:include page="_footer.jsp" />
