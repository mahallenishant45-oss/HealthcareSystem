package com.healthcare.servlet;

import com.healthcare.dao.UserDAO;
import com.healthcare.model.User;
import com.healthcare.model.Doctor;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

@WebServlet("/patients")
public class PatientServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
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

            case "viewAll": // Admin view all patients
                if ("ADMIN".equalsIgnoreCase(currentUser.getRole())) {
                    List<User> allPatients = userDAO.getAllPatients();
                    request.setAttribute("patients", allPatients);
                    request.getRequestDispatcher("patient-list.jsp").forward(request, response);
                } else {
                    response.sendRedirect("login.jsp");
                }
                break;

            case "viewList": // Doctor view their approved patients
                if ("DOCTOR".equalsIgnoreCase(currentUser.getRole())) {
                    Doctor currentDoctor = (Doctor) session.getAttribute("currentDoctor");
                    List<User> approvedPatients = userDAO.getApprovedPatientsByDoctorId(currentDoctor.getId());
                    request.setAttribute("patients", approvedPatients);
                    request.getRequestDispatcher("patient-list.jsp").forward(request, response);
                } else {
                    response.sendRedirect("login.jsp");
                }
                break;

            default:
                response.sendRedirect("dashboard.jsp");
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // For now, no POST actions. Can implement patient registration if needed.
        response.sendRedirect("dashboard.jsp");
    }
}
