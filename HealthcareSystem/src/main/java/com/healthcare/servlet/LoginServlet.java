package com.healthcare.servlet;

import com.healthcare.dao.UserDAO;
import com.healthcare.dao.DoctorDAO;
import com.healthcare.model.User;
import com.healthcare.model.Doctor;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private UserDAO userDAO;
    private DoctorDAO doctorDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
        doctorDAO = new DoctorDAO();
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        if (username == null || password == null || username.trim().isEmpty() || password.trim().isEmpty()) {
            request.setAttribute("errorMessage", "Username and password are required");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        User user = userDAO.validateUser(username.trim(), password.trim());

        if (user == null) {
            request.setAttribute("errorMessage", "Invalid username or password");
            request.getRequestDispatcher("login.jsp").forward(request, response);
            return;
        }

        // Doctor approval check
        if ("DOCTOR".equalsIgnoreCase(user.getRole())) {
            Doctor doctor = doctorDAO.getDoctorByUserId(user.getId());
            if (doctor == null || !"APPROVED".equalsIgnoreCase(doctor.getStatus())) {
                request.setAttribute("errorMessage", "Doctor account not approved yet");
                request.getRequestDispatcher("login.jsp").forward(request, response);
                return;
            }
            // Store doctor object in session
            HttpSession session = request.getSession();
            session.setAttribute("currentUser", user);
            session.setAttribute("currentDoctor", doctor);
            response.sendRedirect("doctorDashboard.jsp");
            return;
        }

        // Admin login
        if ("ADMIN".equalsIgnoreCase(user.getRole())) {
            HttpSession session = request.getSession();
            session.setAttribute("currentUser", user);
            response.sendRedirect("adminDashboard.jsp");
            return;
        }

        // Patient login
        if ("PATIENT".equalsIgnoreCase(user.getRole())) {
            HttpSession session = request.getSession();
            session.setAttribute("currentUser", user);
            response.sendRedirect("patientDashboard.jsp");
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Redirect GET requests to login page
        response.sendRedirect("login.jsp");
    }
}
