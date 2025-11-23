<%@ page import="com.healthcare.model.Appointment, com.healthcare.model.Doctor, com.healthcare.model.User" %>
<%@ page import="java.util.List" %>

<%
    User currentUser = (User) session.getAttribute("currentUser");
    Doctor currentDoctor = (Doctor) session.getAttribute("currentDoctor");

    if (currentUser == null || !"DOCTOR".equalsIgnoreCase(currentUser.getRole()) || currentDoctor == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    List<Appointment> appointments = (List<Appointment>) request.getAttribute("appointments");
%>

<jsp:include page="_header.jsp" />

<div class="container mt-4">
    <h2>Dr. <%= currentDoctor.getName() %> - Appointments</h2>
    <p>Specialization: <%= currentDoctor.getSpecialization() %></p>

    <% if (appointments != null && !appointments.isEmpty()) { %>
        <table class="table table-bordered mt-3">
            <thead>
                <tr>
                    <th>Patient Name</th>
                    <th>Email</th>
                    <th>Date</th>
                    <th>Time</th>
                    <th>Status</th>
                    <th>Action</th>
                </tr>
            </thead>
            <tbody>
            <% for (Appointment a : appointments) { %>
                <tr>
                    <td><%= a.getPatient().getUsername() %></td>
                    <td><%= a.getPatient().getEmail() %></td>
                    <td><%= a.getAppointmentDate() %></td>
                    <td><%= a.getAppointmentTime() %></td>
                    <td><%= a.getStatus() %></td>
                    <td>
                        <% if ("PENDING".equalsIgnoreCase(a.getStatus())) { %>
                            <a href="updateAppointmentStatus?id=<%= a.getId() %>&status=APPROVED" class="btn btn-success btn-sm">Approve</a>
                            <a href="updateAppointmentStatus?id=<%= a.getId() %>&status=REJECTED" class="btn btn-danger btn-sm">Reject</a>
                        <% } else { %>
                            <span class="text-muted">No action</span>
                        <% } %>
                    </td>
                </tr>
            <% } %>
            </tbody>
        </table>
    <% } else { %>
        <div class="alert alert-info mt-3">No appointments scheduled.</div>
    <% } %>

    <p><a href="doctorDashboard.jsp">← Go back to Dashboard</a></p>
</div>

<jsp:include page="_footer.jsp" />
