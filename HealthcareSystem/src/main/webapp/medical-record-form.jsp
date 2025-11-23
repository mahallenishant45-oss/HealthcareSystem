<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.healthcare.dao.UserDAO, com.healthcare.dao.DoctorDAO" %>
<%@ page import="com.healthcare.model.User, com.healthcare.model.Doctor" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.util.Date" %>

<%
    // Get logged-in user
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Instantiate DAOs
    UserDAO userDAO = new UserDAO();
    DoctorDAO doctorDAO = new DoctorDAO();

    // Fetch patients and doctors
    List<User> patients = userDAO.getAllPatients(); // only patients
    List<Doctor> doctors = doctorDAO.getAllDoctors(); // all doctors

    // Determine back link based on role
    String dashboardLink = "login.jsp";
    switch (currentUser.getRole().toUpperCase()) {
        case "ADMIN": dashboardLink = "adminDashboard.jsp"; break;
        case "DOCTOR": dashboardLink = "doctorDashboard.jsp"; break;
        case "PATIENT": dashboardLink = "patientDashboard.jsp"; break;
    }

    // Messages
    String message = request.getParameter("message");
    String errorMessage = (String) request.getAttribute("errorMessage");
%>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Add Medical Record</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background-color: #f0f2f5; }
        .container { max-width: 600px; margin: auto; background: white; padding: 30px; border-radius: 10px; box-shadow: 0 4px 12px rgba(0,0,0,0.15); }
        h1 { color: #007bff; border-bottom: 2px solid #007bff; padding-bottom: 10px; margin-bottom: 20px; }
        label { display: block; margin-top: 15px; font-weight: bold; color: #333; }
        input[type="date"], input[type="text"], select, textarea { width: 100%; padding: 12px; margin-top: 5px; border: 1px solid #ccc; border-radius: 6px; box-sizing: border-box; }
        button { background-color: #28a745; color: white; padding: 15px 25px; border: none; border-radius: 6px; cursor: pointer; margin-top: 25px; font-size: 1.1em; transition: background-color 0.3s; }
        button:hover { background-color: #1e7e34; }
        .error { color: red; font-weight: bold; padding: 10px; background-color: #fff3f3; border: 1px solid #f5c6cb; border-radius: 4px; margin-bottom: 15px; }
        .success { color: green; font-weight: bold; padding: 10px; background-color: #e6ffe6; border: 1px solid #c3e6cb; border-radius: 4px; margin-bottom: 15px; }
    </style>
</head>
<body>

<div class="container">
    <h1>📝 Add New Medical Record</h1>

    <% if ("added".equals(message)) { %>
        <div class="success">Medical record successfully added for Patient ID: <%= request.getParameter("patientId") %></div>
    <% } %>

    <% if (errorMessage != null) { %>
        <div class="error">Error: <%= errorMessage %></div>
    <% } %>

    <form action="medicalRecords" method="post">
        <label for="patientId">Select Patient:</label>
        <select id="patientId" name="patientId" required>
            <option value="">-- Select Patient --</option>
            <% for (User patient : patients) { %>
                <option value="<%= patient.getId() %>"><%= patient.getUsername() %> (<%= patient.getEmail() %>)</option>
            <% } %>
        </select>

        <label for="doctorId">Select Doctor (Recorder):</label>
        <select id="doctorId" name="doctorId" required>
            <option value="">-- Select Doctor --</option>
            <% for (Doctor doctor : doctors) { %>
                <option value="<%= doctor.getId() %>">Dr. <%= doctor.getName() %> (<%= doctor.getSpecialization() %>)</option>
            <% } %>
        </select>

        <label for="recordDate">Record Date:</label>
        <input type="date" id="recordDate" name="recordDate" value="<%= new SimpleDateFormat("yyyy-MM-dd").format(new Date()) %>" required>

        <label for="diagnosis">Diagnosis (e.g., Hypertension, Flu):</label>
        <input type="text" id="diagnosis" name="diagnosis" required>

        <label for="notes">Notes/Treatment Plan:</label>
        <textarea id="notes" name="notes" rows="5" required></textarea>

        <button type="submit">Save Medical Record</button>
    </form>

    <p style="margin-top: 20px;">
        <a href="<%= dashboardLink %>">← Back to Dashboard</a>
    </p>
</div>

</body>
</html>
