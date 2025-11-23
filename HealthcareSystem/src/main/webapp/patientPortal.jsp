<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.healthcare.model.User" %>

<% 
    // Security check: Ensure a user is logged in and they are a PATIENT
    User currentUser = (User) session.getAttribute("currentUser");
    
    // Check if user is null or if the role is not PATIENT
    if (currentUser == null || !"PATIENT".equalsIgnoreCase(currentUser.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<jsp:include page="_header.jsp" /> 

<div class="container mt-5">
    <div class="jumbotron">
        <h1 class="display-4">Welcome to Your Patient Portal, <%= currentUser.getUsername() %>!</h1>
        <p class="lead">Manage your appointments, view your medical history, and connect with your doctors.</p>
        <hr class="my-4">
        <p>Your account role is **<%= currentUser.getRole() %>**.</p>
        <p>User ID: <%= currentUser.getId() %></p>
        
        <div class="row mt-4">
            <div class="col-md-4">
                <div class="card text-center p-3">
                    <i class="fa fa-calendar-alt fa-2x mb-2 text-primary"></i>
                    <h5>Appointments</h5>
                    <p class="card-text">Schedule new or view upcoming appointments.</p>
                    <a href="appointment.jsp" class="btn btn-primary">Go to Appointments</a>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card text-center p-3">
                    <i class="fa fa-file-medical fa-2x mb-2 text-success"></i>
                    <h5>Medical History</h5>
                    <p class="card-text">Access your personal medical records and test results.</p>
                    <a href="medical-history.jsp" class="btn btn-success">View History</a>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card text-center p-3">
                    <i class="fa fa-user-edit fa-2x mb-2 text-info"></i>
                    <h5>Update Profile</h5>
                    <p class="card-text">Update your contact information and preferences.</p>
                    <a href="#" class="btn btn-info">Edit Profile</a>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="_footer.jsp" />