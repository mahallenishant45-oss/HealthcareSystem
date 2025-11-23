package com.healthcare.servlet;

import com.healthcare.dao.DoctorDAO;
import com.healthcare.dao.AppointmentDAO;
import com.healthcare.dao.UserDAO;
import com.healthcare.model.Doctor;
import com.healthcare.model.User;
import com.healthcare.model.Appointment;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/doctors")
public class DoctorServlet extends HttpServlet {

    private DoctorDAO doctorDAO;
    private AppointmentDAO appointmentDAO;

    @Override
    public void init() {
        doctorDAO = new DoctorDAO();
        appointmentDAO = new AppointmentDAO();
    }

    private boolean isAdmin(User user) {
        return user != null && "ADMIN".equalsIgnoreCase(user.getRole());
    }

    private boolean isDoctor(User user) {
        return user != null && "DOCTOR".equalsIgnoreCase(user.getRole());
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null) {
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) action = "list";

        try {
            switch (action) {
                case "edit":
                    showEditForm(request, response);
                    break;
                case "approve":
                    approveDoctor(request, response, currentUser);
                    break;
                case "delete":
                    deleteDoctor(request, response, currentUser);
                    break;
                case "viewAppointments":
                    if (isDoctor(currentUser)) {
                        viewDoctorAppointments(request, response, currentUser);
                    } else {
                        response.sendRedirect("doctors?error=unauthorized");
                    }
                    break;
                default:
                    listDoctors(request, response, currentUser);
                    break;
            }
        } catch (Exception ex) {
            throw new ServletException(ex);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (!isAdmin(currentUser)) {
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }

        String action = request.getParameter("action");
        if ("update".equalsIgnoreCase(action)) {
            updateDoctor(request, response);
        } else if ("insert".equalsIgnoreCase(action)) {
            insertDoctor(request, response);
        } else {
            response.sendRedirect("doctors?error=invalid_action");
        }
    }

    private void listDoctors(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws ServletException, IOException {

        if (isAdmin(currentUser)) {
            List<Doctor> listDoctors = doctorDAO.getAllDoctors();
            request.setAttribute("listDoctors", listDoctors);
            RequestDispatcher dispatcher = request.getRequestDispatcher("/doctor-list.jsp");
            dispatcher.forward(request, response);
        } else if (isDoctor(currentUser)) {
            response.sendRedirect("doctors?action=viewAppointments");
        } else {
            response.sendRedirect("login.jsp?error=unauthorized");
        }
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            Doctor doctor = doctorDAO.getDoctorById(id);
            if (doctor == null) {
                response.sendRedirect("doctors?error=notfound");
                return;
            }
            request.setAttribute("doctor", doctor);
            RequestDispatcher dispatcher = request.getRequestDispatcher("/doctor-edit.jsp");
            dispatcher.forward(request, response);
        } catch (NumberFormatException e) {
            response.sendRedirect("doctors?error=invalid_id");
        }
    }

    private void insertDoctor(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        String name = request.getParameter("name");
        String specialization = request.getParameter("specialization");
        String contactNumber = request.getParameter("contactNumber");
        String email = request.getParameter("email");

        try {
            // Step 1: Create User
            User doctorUser = new User();
            doctorUser.setUsername(name); // use name as username
            doctorUser.setPassword("12345"); // default password
            doctorUser.setRole("DOCTOR");
            doctorUser.setStatus("APPROVED");
            doctorUser.setEmail(email);

            UserDAO userDAO = new UserDAO();
            int userId = userDAO.saveUser(doctorUser);
            doctorUser.setId(userId);

            // Step 2: Create Doctor profile
            Doctor doctor = new Doctor();
            doctor.setName(name);
            doctor.setSpecialization(specialization);
            doctor.setContactNumber(contactNumber);
            doctor.setEmail(email);
            doctor.setStatus("APPROVED");
            doctor.setUser(doctorUser);

            doctorDAO.saveDoctor(doctor);

            response.sendRedirect("doctors?message=added");

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("doctors?error=failed");
        }
    }

    private void updateDoctor(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            Doctor doctor = doctorDAO.getDoctorById(id);
            if (doctor != null) {
                doctor.setName(request.getParameter("name"));
                doctor.setSpecialization(request.getParameter("specialization"));
                doctor.setContactNumber(request.getParameter("contactNumber"));
                doctor.setEmail(request.getParameter("email"));

                String status = request.getParameter("status");
                if (status != null && !status.isEmpty()) doctor.setStatus(status.toUpperCase());

                doctorDAO.updateDoctor(doctor);
                response.sendRedirect("doctors?message=updated");
            } else {
                response.sendRedirect("doctors?error=notfound");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect("doctors?error=invalid_id");
        }
    }

    private void approveDoctor(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        if (!isAdmin(currentUser)) {
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }

        try {
            int id = Integer.parseInt(request.getParameter("id"));
            String status = request.getParameter("status");
            Doctor doctor = doctorDAO.getDoctorById(id);
            if (doctor != null) {
                doctor.setStatus(status.toUpperCase());
                doctorDAO.updateDoctor(doctor);
                response.sendRedirect("doctors?message=status_updated&status=" + doctor.getStatus());
            } else {
                response.sendRedirect("doctors?error=notfound");
            }
        } catch (NumberFormatException e) {
            response.sendRedirect("doctors?error=invalid_id");
        }
    }

    private void deleteDoctor(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws IOException {
        if (!isAdmin(currentUser)) {
            response.sendRedirect("login.jsp?error=unauthorized");
            return;
        }
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            doctorDAO.deleteDoctor(id);
            response.sendRedirect("doctors?message=deleted");
        } catch (NumberFormatException e) {
            response.sendRedirect("doctors?error=invalid_id");
        }
    }

    private void viewDoctorAppointments(HttpServletRequest request, HttpServletResponse response, User currentUser)
            throws ServletException, IOException {

        Doctor doctor = doctorDAO.getDoctorByUserId(currentUser.getId());

        if (doctor == null) {
            request.setAttribute("errorMessage", "Doctor profile not found.");
            RequestDispatcher dispatcher = request.getRequestDispatcher("/login.jsp");
            dispatcher.forward(request, response);
            return;
        }

        if (!"APPROVED".equalsIgnoreCase(doctor.getStatus())) {
            request.setAttribute("errorMessage", "Doctor account not approved yet.");
            RequestDispatcher dispatcher = request.getRequestDispatcher("/login.jsp");
            dispatcher.forward(request, response);
            return;
        }

        List<Appointment> appointments = appointmentDAO.getAppointmentsByDoctorId(doctor.getId());
        request.setAttribute("doctor", doctor);
        request.setAttribute("doctorAppointments", appointments);
        RequestDispatcher dispatcher = request.getRequestDispatcher("/doctor-appointments.jsp");
        dispatcher.forward(request, response);
    }
}
