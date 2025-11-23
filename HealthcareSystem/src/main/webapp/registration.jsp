<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.healthcare.model.User" %>

<%
    // Optional: Redirect logged-in users away
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser != null) {
        response.sendRedirect("dashboard.jsp");
        return;
    }
%>

<%@ include file="_header.jsp" %>

<div class="container mt-5">
    <div class="row justify-content-center">
        <div class="col-md-6">

            <div class="card shadow-sm p-4">
                <h2 class="card-title text-center mb-4">Register for HealthcareSystem</h2>

                <%-- Display error from servlet --%>
                <%
                    String errorMessage = (String) request.getAttribute("errorMessage");
                    if (errorMessage != null) {
                %>
                    <div class="alert alert-danger" role="alert"><%= errorMessage %></div>
                <% } %>

                <%-- Display success message --%>
                <%
                    String registrationSuccess = request.getParameter("registrationSuccess");
                    if ("true".equals(registrationSuccess)) {
                %>
                    <div class="alert alert-success" role="alert">Registration submitted! You can now log in.</div>
                <% } %>

                <form action="register" method="post">
                    <!-- Username -->
                    <div class="mb-3">
                        <label for="username" class="form-label"><b>Username</b></label>
                        <input type="text" class="form-control" id="username" name="username" placeholder="Enter username" required>
                    </div>

                    <!-- Password -->
                    <div class="mb-3">
                        <label for="password" class="form-label"><b>Password</b></label>
                        <input type="password" class="form-control" id="password" name="password" placeholder="Enter password" required>
                    </div>

                    <!-- Email -->
                    <div class="mb-3">
                        <label for="email" class="form-label"><b>Email</b></label>
                        <input type="email" class="form-control" id="email" name="email" placeholder="Enter email" required>
                    </div>

                    <hr>

                    <!-- Role Selection -->
                    <div class="mb-3">
                        <label class="form-label"><b>I am registering as:</b></label>
                        <div class="form-check">
                            <input class="form-check-input" type="radio" name="role" id="rolePatient" value="patient" checked>
                            <label class="form-check-label" for="rolePatient">Patient</label>
                        </div>
                        <div class="form-check">
                            <input class="form-check-input" type="radio" name="role" id="roleDoctor" value="doctor">
                            <label class="form-check-label" for="roleDoctor">Doctor (Requires Admin Approval)</label>
                        </div>
                    </div>

                    <!-- Doctor fields (hidden initially) -->
                    <div id="doctorFields" style="display: none;">
                        <div class="alert alert-warning" role="alert">
                            Doctor accounts require admin approval before dashboard access.
                        </div>

                        <div class="mb-3">
                            <label for="specialization" class="form-label"><b>Specialization</b></label>
                            <input type="text" class="form-control" id="specialization" name="specialization" placeholder="e.g., Cardiology, Pediatrics">
                        </div>

                        <div class="mb-3">
                            <label for="contactNumber" class="form-label"><b>Contact Number</b></label>
                            <input type="text" class="form-control" id="contactNumber" name="contactNumber" placeholder="e.g., 555-123-4567" pattern="\d{3}-\d{3}-\d{4}">
                        </div>
                    </div>

                    <button type="submit" class="btn btn-success w-100 mt-3">Register</button>
                </form>

                <p class="text-center mt-3">
                    Already have an account? <a href="login.jsp" class="text-success text-decoration-none">Login here.</a>
                </p>
            </div>

        </div>
    </div>
</div>

<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<script>
$(document).ready(function() {
    function toggleDoctorFields() {
        if ($('#roleDoctor').is(':checked')) {
            $('#doctorFields').slideDown();
            $('#specialization').attr('required', true);
            $('#contactNumber').attr('required', true);
        } else {
            $('#doctorFields').slideUp();
            $('#specialization').removeAttr('required');
            $('#contactNumber').removeAttr('required');
        }
    }

    // Initial check
    toggleDoctorFields();

    // Toggle when role changes
    $('input[name="role"]').change(function() {
        toggleDoctorFields();
    });
});
</script>

<%@ include file="_footer.jsp" %>
