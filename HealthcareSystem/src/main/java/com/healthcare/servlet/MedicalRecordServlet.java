package com.healthcare.servlet;

import com.healthcare.dao.MedicalRecordDAO;
import com.healthcare.dao.DoctorDAO;
import com.healthcare.dao.UserDAO;
import com.healthcare.model.MedicalRecord;
import com.healthcare.model.User;
import com.healthcare.model.Doctor;

import javax.servlet.RequestDispatcher;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;

@WebServlet("/medicalRecords")
public class MedicalRecordServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private MedicalRecordDAO recordDAO;
    private UserDAO userDAO;
    private DoctorDAO doctorDAO;

    @Override
    public void init() {
        recordDAO = new MedicalRecordDAO();
        userDAO = new UserDAO();
        doctorDAO = new DoctorDAO();
    }

    /**
     * Handles GET requests for displaying medical history.
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null) {
            response.sendRedirect("login.jsp?sessionExpired=true");
            return;
        }

        try {
            List<MedicalRecord> medicalHistory;

            if ("DOCTOR".equalsIgnoreCase(currentUser.getRole())) {
                // Doctor can see records for their patients
                medicalHistory = recordDAO.getRecordsByDoctorId(currentUser.getId());
            } else {
                // Patients see their own records
                medicalHistory = recordDAO.getRecordsByPatientId(currentUser.getId());
            }

            request.setAttribute("medicalHistory", medicalHistory);
            RequestDispatcher dispatcher = request.getRequestDispatcher("/medical-history.jsp");
            dispatcher.forward(request, response);

        } catch (Exception ex) {
            ex.printStackTrace();
            request.setAttribute("errorMessage", "Error loading medical records.");
            RequestDispatcher dispatcher = request.getRequestDispatcher("/dashboard.jsp");
            dispatcher.forward(request, response);
        }
    }

    /**
     * Handles POST requests for adding a new medical record (Admin/Doctor only).
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("currentUser") : null;

        if (currentUser == null || (!"DOCTOR".equalsIgnoreCase(currentUser.getRole()) && !"ADMIN".equalsIgnoreCase(currentUser.getRole()))) {
            response.sendRedirect("login.jsp");
            return;
        }

        try {
            // Get form parameters
            int patientId = Integer.parseInt(request.getParameter("patientId"));
            int doctorId = Integer.parseInt(request.getParameter("doctorId"));
            String diagnosis = request.getParameter("diagnosis");
            String notes = request.getParameter("notes");
            String recordDateStr = request.getParameter("recordDate");

            // Validate patient and doctor
            User patient = userDAO.getUserById(patientId);
            Doctor doctor = doctorDAO.getDoctorById(doctorId);
            if (patient == null || doctor == null) {
                throw new IllegalArgumentException("Invalid Patient or Doctor ID.");
            }

            // Parse date
            Date recordDate = new SimpleDateFormat("yyyy-MM-dd").parse(recordDateStr);

            // Create medical record
            MedicalRecord record = new MedicalRecord();
            record.setPatient(patient);
            record.setDoctor(doctor);
            record.setRecordDate(recordDate);
            record.setDiagnosis(diagnosis);
            record.setNotes(notes);

            // Save record
            recordDAO.saveRecord(record);

            // Redirect with success message
            response.sendRedirect("medicalRecords?patientId=" + patientId + "&message=added");

        } catch (NumberFormatException nfe) {
            nfe.printStackTrace();
            request.setAttribute("errorMessage", "Invalid ID format.");
            RequestDispatcher dispatcher = request.getRequestDispatcher("/medical-record-form.jsp");
            dispatcher.forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "Failed to add medical record: " + e.getMessage());
            RequestDispatcher dispatcher = request.getRequestDispatcher("/medical-record-form.jsp");
            dispatcher.forward(request, response);
        }
    }
}
