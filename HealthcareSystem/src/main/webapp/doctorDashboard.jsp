<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.healthcare.model.User, com.healthcare.model.Doctor" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");
    Doctor currentDoctor = (Doctor) session.getAttribute("currentDoctor");

    if (currentUser == null || !"DOCTOR".equalsIgnoreCase(currentUser.getRole()) || currentDoctor == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<jsp:include page="_header.jsp" />

<div class="container mt-5">
    <h1>Welcome Dr. <%= currentDoctor.getName() %></h1>
    <p>Specialization: <%= currentDoctor.getSpecialization() %></p>
    <p>Status: <%= currentDoctor.getStatus() %></p>

    <div class="row mt-4">
        <div class="col-md-6">
            <a href="appointments?action=doctorView" class="btn btn-success btn-block">View Appointments</a>

        </div>
        <div class="col-md-6">
            <a href="patients?action=viewList" class="btn btn-primary btn-block">View Patients</a>
        </div>
    </div>
</div>

<jsp:include page="_footer.jsp" />
