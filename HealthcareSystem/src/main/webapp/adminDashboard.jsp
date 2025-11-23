<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.healthcare.model.User" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || !"ADMIN".equalsIgnoreCase(currentUser.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<jsp:include page="_header.jsp" />

<div class="container mt-5">
    <h1 class="mb-4">Welcome, Admin <%= currentUser.getUsername() %>!</h1>
    <p class="lead">Manage doctors, patients, and appointments from here.</p>

    <div class="row mt-4">
        <!-- Manage Doctors -->
        <div class="col-md-4 mb-4">
            <div class="card bg-primary text-white">
                <div class="card-body">
                    <h5>Manage Doctors</h5>
                    <p>View all doctors and approve or delete them.</p>
                    <a href="doctors" class="btn btn-light">View Doctors</a>
                </div>
            </div>
        </div>

        <!-- View Patients -->
        <div class="col-md-4 mb-4">
            <div class="card bg-secondary text-white">
                <div class="card-body">
                    <h5>View Patients</h5>
                    <p>Check all registered patients in the system.</p>
                    <a href="patients?action=list" class="btn btn-light">View Patients</a>
                </div>
            </div>
        </div>

        <!-- View Appointments -->
        <div class="col-md-4 mb-4">
            <div class="card bg-success text-white">
                <div class="card-body">
                    <h5>View Appointments</h5>
                    <p>Check all scheduled appointments.</p>
                    <a href="appointments" class="btn btn-light">View Appointments</a>
                </div>
            </div>
        </div>
    </div>

    <div class="mt-4">
        <a href="LogoutServlet" class="btn btn-danger">Log Out</a>
    </div>
</div>

<jsp:include page="_footer.jsp" />
