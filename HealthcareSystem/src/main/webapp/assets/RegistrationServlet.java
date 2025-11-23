package com.healthcare.servlet;

import com.healthcare.model.User;
import com.healthcare.model.Doctor;
import com.healthcare.dao.UserDAO;
import com.healthcare.dao.DoctorDAO;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/register")
public class RegistrationServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // Show the registration form
        RequestDispatcher dispatcher = request.getRequestDispatcher("/registration.jsp");
        dispatcher.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {

        // 1. Read form parameters
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String email = request.getParameter("email");
        String roleChoice = request.getParameter("role"); // "doctor" or "patient"
        String specialization = request.getParameter("specialization");
        String contactNumber = request.getParameter("contactNumber");

        // Determine final role
        String finalRole = "DOCTOR".equalsIgnoreCase(roleChoice) ? "DOCTOR" : "PATIENT";

        // 2. Basic validation
        if (username == null || username.trim().isEmpty() ||
            password == null || password.trim().isEmpty() ||
            email == null || email.trim().isEmpty()) {

            request.setAttribute("errorMessage", "Username, Password, and Email are required.");
            RequestDispatcher dispatcher = request.getRequestDispatcher("/registration.jsp");
            dispatcher.forward(request, response);
            return;
        }

        try {
            // 3. Create and save User
            User user = new User();
            user.setUsername(username);
            user.setPassword(password); // Consider hashing in production
            user.setEmail(email);
            user.setRole(finalRole);
            user.setStatus(finalRole.equals("DOCTOR") ? "PENDING" : "APPROVED");

            UserDAO userDAO = new UserDAO();
            userDAO.saveUser(user); // ID will be set after save

            // 4. If Doctor, create Doctor record
            if ("DOCTOR".equals(finalRole)) {
                Doctor doctor = new Doctor();
                doctor.setUserId(user.getId()); // Link foreign key
                doctor.setName(username);
                doctor.setEmail(email);
                doctor.setSpecialization(specialization != null ? specialization : "General Practice");
                doctor.setContactNumber(contactNumber != null ? contactNumber : "");
                doctor.setStatus("PENDING"); // Admin approval required

                DoctorDAO doctorDAO = new DoctorDAO();
                doctorDAO.saveDoctor(doctor);
            }

            // 5. Registration success, redirect to login page
            response.sendRedirect("login.jsp?registrationSuccess=true");

        } catch (Exception e) {
            // Catch unique constraint violation or other DB errors
            e.printStackTrace();
            request.setAttribute("errorMessage", "Registration failed. Username or Email may already exist.");
            RequestDispatcher dispatcher = request.getRequestDispatcher("/registration.jsp");
            dispatcher.forward(request, response);
        }
    }
}
