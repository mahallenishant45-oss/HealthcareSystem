<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.healthcare.model.User, com.healthcare.model.Doctor, com.healthcare.model.Appointment" %>
<%@ page import="java.util.List" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    List<Appointment> appointmentHistory = (List<Appointment>) request.getAttribute("appointmentHistory");
    if (appointmentHistory == null) appointmentHistory = java.util.Collections.emptyList();
%>

<jsp:include page="_header.jsp" />

<div class="container mt-5">
    <h2>Appointments</h2>

    <% if ("ADMIN".equalsIgnoreCase(currentUser.getRole())) { %>
        <p>Admin view: All scheduled appointments</p>
    <% } else if ("DOCTOR".equalsIgnoreCase(currentUser.getRole())) { %>
        Doctor view: Your scheduled appointments
    <% } else { %>
        Patient view: Your booked appointments
    <% } %>

    <table class="table table-bordered mt-3">
        <thead>
            <tr>
                <th>Doctor</th>
                <th>Patient</th>
                <th>Date</th>
                <th>Time</th>
                <th>Reason</th>
                <th>Status</th>
                <% if ("PATIENT".equalsIgnoreCase(currentUser.getRole())) { %>
                    <th>Action</th>
                <% } %>
            </tr>
        </thead>
        <tbody>
            <% if (appointmentHistory.isEmpty()) { %>
                <tr>
                    <td colspan="<%= "PATIENT".equalsIgnoreCase(currentUser.getRole()) ? 7 : 6 %>">No appointments found.</td>
                </tr>
            <% } else { 
                for (Appointment appt : appointmentHistory) { %>
                    <tr>
                        <td><%= appt.getDoctor() != null ? appt.getDoctor().getName() : "N/A" %></td>
                        <td><%= appt.getPatient() != null ? appt.getPatient().getUsername() : "N/A" %></td>
                        <td><%= appt.getAppointmentDate() %></td>
                        <td><%= appt.getAppointmentTime() %></td>
                        <td><%= appt.getReason() %></td>
                        <td><%= appt.getStatus() %></td>
                        <% if ("PATIENT".equalsIgnoreCase(currentUser.getRole())) { %>
                            <td>
                                <a href="appointments?action=delete&id=<%= appt.getId() %>" class="btn btn-danger btn-sm">Cancel</a>
                            </td>
                        <% } %>
                    </tr>
            <% } } %>
        </tbody>
    </table>
</div>

<jsp:include page="_footer.jsp" />
