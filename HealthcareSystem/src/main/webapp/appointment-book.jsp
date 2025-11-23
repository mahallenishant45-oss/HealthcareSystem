<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.healthcare.model.Doctor"%>
<%@ page import="java.util.List"%>
<%@ page import="com.healthcare.model.User"%>

<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || !"PATIENT".equalsIgnoreCase(currentUser.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }

    List<Doctor> doctors = (List<Doctor>) request.getAttribute("doctors");
%>

<jsp:include page="_header.jsp" />

<div class="container mt-5">
    <h2>Book Appointment</h2>

    <% String errorMessage = (String) request.getAttribute("errorMessage"); 
       if (errorMessage != null) { %>
        <div class="alert alert-danger"><%= errorMessage %></div>
    <% } %>

    <form action="appointments" method="post" class="mt-3">
        <div class="mb-3">
            <label for="doctorId">Select Doctor:</label>
            <select name="doctorId" class="form-control" required>
                <% for (Doctor doc : doctors) { %>
                    <option value="<%= doc.getId() %>"><%= doc.getName() %> - <%= doc.getSpecialization() %></option>
                <% } %>
            </select>
        </div>

        <div class="mb-3">
            <label for="appointmentDate">Date:</label>
            <input type="date" name="appointmentDate" class="form-control" required>
        </div>

        <div class="mb-3">
            <label for="appointmentTime">Time:</label>
            <input type="time" name="appointmentTime" class="form-control" required>
        </div>

        <div class="mb-3">
            <label for="reason">Reason:</label>
            <input type="text" name="reason" class="form-control">
        </div>

        <button type="submit" class="btn btn-primary">Book Appointment</button>
    </form>

    <hr class="mt-4">
    <a href="patientDashboard.jsp" class="btn btn-secondary">← Back to Dashboard</a>
</div>

<jsp:include page="_footer.jsp" />
