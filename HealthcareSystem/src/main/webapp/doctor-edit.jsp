<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="com.healthcare.model.Doctor" %>

<%@ include file="_header.jsp" %>
<%-- The _header.jsp now contains the <head> section and opening <body> tag --%>

<%
    // Retrieve the Doctor object passed from the DoctorServlet's showEditForm method
    Doctor doctor = (Doctor) request.getAttribute("doctor");
    if (doctor == null) {
        // Redirect to list page if doctor object is missing
        response.sendRedirect("doctors?error=notfound");
        return;
    }
%>

<div class="container mt-5">
    <div class="row justify-content-center">
        <div class="col-md-6">
            
            <div class="card p-4 shadow-sm">
                <div class="card-body">

                    <h2 class="card-title text-center mb-4 text-primary">
                        <span class="me-2">✏️</span> Edit Doctor Details
                    </h2>
                    
                    <%-- Error Message Display (Bootstrap Alert) --%>
                    <%
                        String errorMessage = (String) request.getAttribute("errorMessage");
                        if (errorMessage != null) {
                    %>
                            <div class="alert alert-danger" role="alert"><%= errorMessage %></div>
                    <%
                        }
                    %>

                    <%-- The Edit Form --%>
                    <form action="doctors" method="post">
                        
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="id" value="<%= doctor.getId() %>">
                        
                        <div class="mb-3">
                            <label for="name" class="form-label">Name:</label>
                            <input type="text" 
                                   id="name" 
                                   name="name" 
                                   class="form-control" 
                                   value="<%= doctor.getName() %>" 
                                   required>
                        </div>
                        
                        <div class="mb-3">
                            <label for="specialization" class="form-label">Specialization:</label>
                            <input type="text" 
                                   id="specialization" 
                                   name="specialization" 
                                   class="form-control" 
                                   value="<%= doctor.getSpecialization() %>" 
                                   required>
                        </div>
                        
                        <div class="mb-3">
                            <label for="contactNumber" class="form-label">Contact Number:</label>
                            <input type="text" 
                                   id="contactNumber" 
                                   name="contactNumber" 
                                   class="form-control" 
                                   value="<%= doctor.getContactNumber() %>">
                        </div>
                        
                        <div class="mb-3">
                            <label for="email" class="form-label">Email:</label>
                            <input type="email" 
                                   id="email" 
                                   name="email" 
                                   class="form-control" 
                                   value="<%= doctor.getEmail() %>" 
                                   required>
                        </div>
                        
                        <div class="d-flex justify-content-between mt-4">
                            <button type="submit" class="btn btn-primary">Update Doctor</button>
                            
                            <a href="doctors" class="btn btn-secondary">Cancel and Go Back to List</a>
                        </div>
                    </form>

                </div>
            </div>

            <p class="text-center mt-3">
                <a href="doctors" class="text-secondary text-decoration-none">← Go back to Doctor List</a>
            </p>
            
        </div>
    </div>
</div>

<%@ include file="_footer.jsp" %>
<%-- The _footer.jsp now contains the closing </body> and </html> tags --%>