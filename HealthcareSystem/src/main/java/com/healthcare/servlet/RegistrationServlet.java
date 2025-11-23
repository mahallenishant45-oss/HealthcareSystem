package com.healthcare.servlet;

import com.healthcare.model.User;
import com.healthcare.model.Doctor;
import com.healthcare.dao.UserDAO;
import com.healthcare.dao.DoctorDAO;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/register")
public class RegistrationServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        RequestDispatcher dispatcher = request.getRequestDispatcher("/registration.jsp");
        dispatcher.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String email = request.getParameter("email");
        String roleChoice = request.getParameter("role"); // "doctor" or "patient"
        String specialization = request.getParameter("specialization");
        String contactNumber = request.getParameter("contactNumber");

        username = username != null ? username.trim() : "";
        password = password != null ? password.trim() : "";
        email = email != null ? email.trim() : "";

        String finalRole = "DOCTOR".equalsIgnoreCase(roleChoice) ? "DOCTOR" : "PATIENT";

        if (username.isEmpty() || password.isEmpty() || email.isEmpty()) {
            request.setAttribute("errorMessage", "Username, Password, and Email are required.");
            RequestDispatcher dispatcher = request.getRequestDispatcher("/registration.jsp");
            dispatcher.forward(request, response);
            return;
        }

        try {
            // Create User
            User user = new User();
            user.setUsername(username);
            user.setPassword(password); // Consider hashing in production
            user.setEmail(email);
            user.setRole(finalRole);
            user.setStatus(finalRole.equals("DOCTOR") ? "PENDING" : "APPROVED");

            UserDAO userDAO = new UserDAO();
            int userId = userDAO.saveUser(user); // returns generated ID
            user.setId(userId);

            // If Doctor, create Doctor profile
            if ("DOCTOR".equals(finalRole)) {
                Doctor doctor = new Doctor();
                doctor.setUser(user);
                doctor.setName(username);
                doctor.setEmail(email);
                doctor.setSpecialization(specialization != null ? specialization : "General Practice");
                doctor.setContactNumber(contactNumber != null ? contactNumber : "");
                doctor.setStatus("PENDING"); // Admin approval required

                DoctorDAO doctorDAO = new DoctorDAO();
                doctorDAO.saveDoctor(doctor);
            }

            // Success redirect
            response.sendRedirect("login.jsp?registrationSuccess=true");

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "Registration failed. Username or Email may already exist.");
            RequestDispatcher dispatcher = request.getRequestDispatcher("/registration.jsp");
            dispatcher.forward(request, response);
        }
    }
}
