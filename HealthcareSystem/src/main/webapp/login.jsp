<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>User Login</title>
    <style>
        /* Reusing simple styling for consistency */
        body { font-family: Arial, sans-serif; margin: 20px; }
        .container { max-width: 400px; margin: auto; padding: 20px; border: 1px solid #ccc; border-radius: 5px; }
        input[type="text"], input[type="password"] { width: 100%; padding: 10px; margin: 5px 0 15px 0; display: inline-block; border: 1px solid #ccc; box-sizing: border-box; }
        button { background-color: #008CBA; color: white; padding: 14px 20px; margin: 8px 0; border: none; cursor: pointer; width: 100%; }
        .error { color: red; font-weight: bold; margin-bottom: 15px; }
        .success { color: green; font-weight: bold; margin-bottom: 15px; }
    </style>
</head>
<body>

<div class="container">
    <h2>Login to HealthcareSystem</h2>
    
    <%-- 1. Display Registration Success Message (from RegistrationServlet redirect) --%>
    <%
        String registrationSuccess = request.getParameter("registrationSuccess");
        if ("true".equals(registrationSuccess)) {
    %>
            <div class="success">Registration successful! Please log in.</div>
    <%
        }
    %>

    <%-- 2. Display Login Error Message (Passed from LoginServlet on failure) --%>
    <%
        String errorMessage = (String) request.getAttribute("errorMessage");
        if (errorMessage != null) {
    %>
            <div class="error"><%= errorMessage %></div>
    <%
        }
    %>

    <%-- 3. The Login Form --%>
    <form action="login" method="post">
        
        <label for="username"><b>Username</b></label>
        <input type="text" placeholder="Enter Username" name="username" required>

        <label for="password"><b>Password</b></label>
        <input type="password" placeholder="Enter Password" name="password" required>
        
        <button type="submit">Login</button>
    </form>
    
    <p>Don't have an account? <a href="registration.jsp">Register here</a>.</p>

</div>
</body>
</html>