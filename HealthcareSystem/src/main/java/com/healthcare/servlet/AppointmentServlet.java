package com.healthcare.servlet;

import com.healthcare.dao.AppointmentDAO;
import com.healthcare.dao.DoctorDAO;
import com.healthcare.model.Appointment;
import com.healthcare.model.Doctor;
import com.healthcare.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

@WebServlet("/appointments")
public class AppointmentServlet extends HttpServlet {

    private AppointmentDAO appointmentDAO;
    private DoctorDAO doctorDAO;

    @Override
    public void init() throws ServletException {
        appointmentDAO = new AppointmentDAO();
        doctorDAO = new DoctorDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");
        if (currentUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");

        switch (action != null ? action : "") {

            case "new": // Show booking form
                List<Doctor> doctors = doctorDAO.getAllDoctors();
                request.setAttribute("doctors", doctors);
                request.getRequestDispatcher("appointment-book.jsp").forward(request, response);
                break;

            case "viewHistory": // Patient view
                if ("PATIENT".equalsIgnoreCase(currentUser.getRole())) {
                    List<Appointment> appointments = appointmentDAO.getAppointmentsByPatientId(currentUser.getId());
                    request.setAttribute("appointments", appointments);
                    request.getRequestDispatcher("appointment-history.jsp").forward(request, response);
                } else {
                    response.sendRedirect("login.jsp");
                }
                break;

            case "viewAll": // Admin view
                if ("ADMIN".equalsIgnoreCase(currentUser.getRole())) {
                    List<Appointment> allAppointments = appointmentDAO.getAllAppointments();
                    request.setAttribute("appointments", allAppointments);
                    request.getRequestDispatcher("appointment.jsp").forward(request, response);
                } else {
                    response.sendRedirect("login.jsp");
                }
                break;

            case "doctorView": // Doctor view appointments
                if ("DOCTOR".equalsIgnoreCase(currentUser.getRole())) {
                    Doctor doctor = (Doctor) session.getAttribute("currentDoctor");
                    List<Appointment> doctorAppointments = appointmentDAO.getAppointmentsByDoctorId(doctor.getId());
                    request.setAttribute("appointments", doctorAppointments);
                    request.getRequestDispatcher("doctor-appointments.jsp").forward(request, response);
                } else {
                    response.sendRedirect("login.jsp");
                }
                break;

            case "doctorPatients": // Doctor view approved patients
                if ("DOCTOR".equalsIgnoreCase(currentUser.getRole())) {
                    Doctor doctor = (Doctor) session.getAttribute("currentDoctor");
                    List<User> approvedPatients = appointmentDAO.getPatientsByDoctorAppointments(doctor.getId());
                    request.setAttribute("approvedPatients", approvedPatients);
                    request.getRequestDispatcher("doctor-patients.jsp").forward(request, response);
                } else {
                    response.sendRedirect("login.jsp");
                }
                break;

            default:
                response.sendRedirect("patientDashboard.jsp");
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        User currentUser = (User) session.getAttribute("currentUser");

        if (currentUser == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        // Booking appointment (patient)
        if ("PATIENT".equalsIgnoreCase(currentUser.getRole())) {

            String doctorIdStr = request.getParameter("doctorId");
            String dateStr = request.getParameter("appointmentDate");
            String timeStr = request.getParameter("appointmentTime");

            if (doctorIdStr == null || dateStr == null || timeStr == null ||
                    doctorIdStr.isEmpty() || dateStr.isEmpty() || timeStr.isEmpty()) {
                request.setAttribute("errorMessage", "All fields are required.");
                request.getRequestDispatcher("appointment-book.jsp").forward(request, response);
                return;
            }

            try {
                int doctorId = Integer.parseInt(doctorIdStr);
                LocalDate appointmentDate = LocalDate.parse(dateStr);
                LocalTime appointmentTime = LocalTime.parse(timeStr);

                Doctor doctor = doctorDAO.getDoctorById(doctorId);

                if (doctor == null) {
                    request.setAttribute("errorMessage", "Selected doctor not found.");
                    request.getRequestDispatcher("appointment-book.jsp").forward(request, response);
                    return;
                }

                Appointment appointment = new Appointment();
                appointment.setPatient(currentUser);
                appointment.setDoctor(doctor);
                appointment.setAppointmentDate(appointmentDate);
                appointment.setAppointmentTime(appointmentTime);
                appointment.setStatus("PENDING");

                appointmentDAO.saveAppointment(appointment);

                response.sendRedirect("appointments?action=viewHistory");

            } catch (Exception e) {
                e.printStackTrace();
                request.setAttribute("errorMessage", "Failed to book appointment.");
                request.getRequestDispatcher("appointment-book.jsp").forward(request, response);
            }
        }
    }
}
