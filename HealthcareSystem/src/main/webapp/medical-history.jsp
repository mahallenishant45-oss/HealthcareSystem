<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.healthcare.model.MedicalRecord" %>
<%@ page import="com.healthcare.model.User" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>My Medical History</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background-color: #f7f7f7; }
        .container { max-width: 900px; margin: auto; background: white; padding: 25px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        h1 { color: #008CBA; border-bottom: 2px solid #ccc; padding-bottom: 10px; }
        table { width: 100%; border-collapse: collapse; margin-top: 20px; }
        th, td { border: 1px solid #ddd; padding: 12px; text-align: left; vertical-align: top; }
        th { background-color: #e9f5ff; }
        .record-notes { font-style: italic; color: #555; font-size: 0.9em; }
        .error { color: red; font-weight: bold; }
    </style>
</head>
<body>

<div class="container">
    <% 
        // Retrieve current user from session (session check is in the Servlet, but good to have)
        User patient = (User) session.getAttribute("currentUser");
        if (patient == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        // Retrieve the history list from the Servlet
        List<MedicalRecord> history = (List<MedicalRecord>) request.getAttribute("medicalHistory");
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
    %>

    <h1>🩺 <%= patient.getUsername() %>'s Medical History</h1>

    <p><a href="dashboard.jsp">← Back to Dashboard</a></p>

    <% 
        String errorMessage = (String) request.getAttribute("errorMessage");
        if (errorMessage != null) {
    %>
        <div class="error"><%= errorMessage %></div>
    <%
        }
    %>

    <% if (history != null && !history.isEmpty()) { %>
        <table>
            <thead>
                <tr>
                    <th>Date</th>
                    <th>Diagnosis</th>
                    <th>Recorded By</th>
                    <th>Notes/Treatment</th>
                </tr>
            </thead>
            <tbody>
                <% for (MedicalRecord record : history) { %>
                    <tr>
                        <td><%= sdf.format(record.getRecordDate()) %></td>
                        <td><strong><%= record.getDiagnosis() %></strong></td>
                        <td>Dr. <%= record.getDoctor().getName() %> (<%= record.getDoctor().getSpecialization() %>)</td>
                        <td class="record-notes"><%= record.getNotes() %></td>
                    </tr>
                <% } %>
            </tbody>
        </table>
    <% } else { %>
        <p>No medical records found for this patient.</p>
    <% } %>

</div>
</body>
</html>