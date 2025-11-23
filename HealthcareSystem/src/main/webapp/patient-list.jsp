<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.healthcare.model.User" %>
<%@ page import="java.util.List" %>

<%
    List<User> patients = (List<User>) request.getAttribute("patients");
%>

<jsp:include page="_header.jsp" />

<div class="container mt-5">
    <h2>My Patients</h2>

    <% if (patients == null || patients.isEmpty()) { %>
        <div class="alert alert-info">No patients assigned yet.</div>
    <% } else { %>
        <table class="table table-bordered table-striped mt-3">
            <thead class="thead-dark">
                <tr>
                    <th>ID</th>
                    <th>Username</th>
                    <th>Email</th>
                </tr>
            </thead>
            <tbody>
                <% for (User patient : patients) { %>
                    <tr>
                        <td><%= patient.getId() %></td>
                        <td><%= patient.getUsername() %></td>
                        <td><%= patient.getEmail() %></td>
                    </tr>
                <% } %>
            </tbody>
        </table>
    <% } %>
</div>

<jsp:include page="_footer.jsp" />
