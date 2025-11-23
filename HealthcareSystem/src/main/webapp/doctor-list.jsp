<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.healthcare.model.Doctor, com.healthcare.model.User, java.util.List" %>

<% 
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null || !"ADMIN".equalsIgnoreCase(currentUser.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<%@ include file="_header.jsp" %> 

<div class="container mt-4">

    <h1 class="mb-4 pb-2 border-bottom text-danger">
        <span class="me-2">🛑</span> Admin Doctor Approval Console
    </h1>

    <%-- Success/Error Messages --%>
    <%
        String messageAction = request.getParameter("message");
        String status = request.getParameter("status");
        String messageText = null;
        String alertClass = "alert-success"; 
        
        if ("added".equals(messageAction)) {
            messageText = "Doctor manually added!";
        } else if ("updated".equals(messageAction)) {
            messageText = "Doctor details successfully updated!";
        } else if ("deleted".equals(messageAction)) {
            messageText = "Doctor record successfully deleted!";
            alertClass = "alert-warning";
        } else if ("status_updated".equals(messageAction) && "APPROVED".equals(status)) {
            messageText = "Doctor status updated: APPROVED. Access granted.";
        } else if ("status_updated".equals(messageAction) && "REJECTED".equals(status)) {
            messageText = "Doctor status updated: REJECTED. Access denied.";
            alertClass = "alert-warning";
        }

        String errorMessage = (String) request.getAttribute("errorMessage");
        if (errorMessage != null || "status_failed".equals(request.getParameter("error"))) {
            messageText = errorMessage != null ? errorMessage : "Failed to update doctor status.";
            alertClass = "alert-danger";
        }
        
        if (messageText != null) {
    %>
        <div class="alert <%= alertClass %> mb-3" role="alert">
            <%= messageText %>
        </div>
    <%
        }
    %>

    <h3 class="mt-5 mb-3 text-secondary">
        <span class="me-2">📋</span> All Doctors List (Pending & Approved)
    </h3>
    
    <%
        List<Doctor> listDoctors = (List<Doctor>) request.getAttribute("listDoctors");
    %>
    
    <% if (listDoctors != null && !listDoctors.isEmpty()) { %>
        <table class="table table-striped table-hover align-middle shadow-sm">
            <thead>
                <tr class="table-dark">
                    <th>ID</th>
                    <th>Name</th>
                    <th>Specialization</th>
                    <th>Email</th>
                    <th>Status</th> 
                    <th>Admin Actions</th>
                </tr>
            </thead>
            <tbody>
                <% for (Doctor doctor : listDoctors) { %>
                <tr class="<%= "PENDING".equalsIgnoreCase(doctor.getStatus()) ? "table-warning" : "" %>">
                    <td><%= doctor.getId() %></td>
                    <td><%= doctor.getName() %></td>
                    <td><%= doctor.getSpecialization() %></td>
                    <td><%= doctor.getEmail() %></td>
                    <td>
                        <%
                            String statusBadgeClass = "badge bg-secondary";
                            if ("PENDING".equalsIgnoreCase(doctor.getStatus())) {
                                statusBadgeClass = "badge bg-warning text-dark";
                            } else if ("APPROVED".equalsIgnoreCase(doctor.getStatus())) {
                                statusBadgeClass = "badge bg-success";
                            } else if ("REJECTED".equalsIgnoreCase(doctor.getStatus())) {
                                statusBadgeClass = "badge bg-danger";
                            }
                        %>
                        <span class="<%= statusBadgeClass %>"><%= doctor.getStatus() %></span>
                    </td>
                    <td>
                        <% if ("PENDING".equalsIgnoreCase(doctor.getStatus())) { %>
                            <a href="doctors?action=approve&id=<%= doctor.getId() %>&status=APPROVED" 
                               class="btn btn-sm btn-success me-2"
                               onclick="return confirm('APPROVE Dr. <%= doctor.getName() %>?');">
                                <i class="fa fa-check"></i> Approve
                            </a>
                            <a href="doctors?action=approve&id=<%= doctor.getId() %>&status=REJECTED" 
                               class="btn btn-sm btn-danger"
                               onclick="return confirm('REJECT Dr. <%= doctor.getName() %>?');">
                                <i class="fa fa-times"></i> Reject
                            </a>
                        <% } else { %>
                            <a href="doctors?action=edit&id=<%= doctor.getId() %>" class="btn btn-sm btn-primary">Edit</a>
                            &nbsp;|&nbsp;
                            <a href="doctors?action=delete&id=<%= doctor.getId() %>"
                               onclick="return confirm('Delete <%= doctor.getName() %>?');"
                               class="btn btn-sm btn-secondary">Delete</a>
                        <% } %>
                    </td>
                </tr>
                <% } %>
            </tbody>
        </table>
    <% } else { %>
        <div class="alert alert-info mb-3">
            No doctors available.
        </div>
    <% } %>

    <hr class="mt-5">
    <h3 class="mt-3 mb-3 text-primary">
        <span class="me-2">➕</span> Add Internal Doctor
    </h3>
    <div class="alert alert-info mb-3">
        Use this form only to add internal doctor accounts.
    </div>

    <form action="doctors" method="post" class="mb-5">
        <input type="hidden" name="action" value="insert">
        <div class="d-flex flex-wrap align-items-end gap-3">
            <div class="flex-grow-1">
                <input type="text" name="name" class="form-control" placeholder="Name" required>
            </div>
            <div class="flex-grow-1">
                <input type="text" name="specialization" class="form-control" placeholder="Specialization" required>
            </div>
            <div class="flex-grow-1">
                <input type="text" name="contactNumber" class="form-control" placeholder="Contact Number">
            </div>
            <div class="flex-grow-1">
                <input type="email" name="email" class="form-control" placeholder="Email" required>
            </div>
            <div>
                <button type="submit" class="btn btn-success">Save Doctor</button>
            </div>
        </div>
    </form>

    <p class="mt-4">
        <a href="adminDashboard.jsp" class="text-secondary text-decoration-none">← Go back to Dashboard</a>
    </p>

</div>

<%@ include file="_footer.jsp" %>
