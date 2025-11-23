<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.healthcare.model.Appointment" %>
<%@ page import="java.util.List" %>

<%
    List<Appointment> appointments = (List<Appointment>) request.getAttribute("appointments");
%>

<jsp:include page="_header.jsp" />

<div class="container mt-5">
    <h2>My Appointment History</h2>

    <% if (appointments == null || appointments.isEmpty()) { %>
        <div class="alert alert-info">No appointments found.</div>
    <% } else { %>
        <table class="table table-bordered mt-3">
            <thead class="table-dark">
                <tr>
                    <th>ID</th>
                    <th>Doctor</th>
                    <th>Date</th>
                    <th>Time</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
                <% for (Appointment appt : appointments) { %>
                    <tr>
                        <td><%= appt.getId() %></td>
                        <td>Dr. <%= appt.getDoctor().getName() %></td>
                        <td><%= appt.getAppointmentDate() %></td>
                        <td><%= appt.getAppointmentTime() %></td>
                        <td><%= appt.getStatus() %></td>
                    </tr>
                <% } %>
            </tbody>
        </table>
    <% } %>

    <p><a href="patientDashboard.jsp">← Back to Dashboard</a></p>
</div>

<jsp:include page="_footer.jsp" />
