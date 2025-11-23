package com.healthcare.dao;

import com.healthcare.model.Appointment;
import com.healthcare.model.User;
import com.healthcare.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.List;

public class AppointmentDAO {

    // Save a new appointment
    public void saveAppointment(Appointment appointment) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            session.save(appointment);
            tx.commit();
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
        }
    }

    // Get appointments for a patient
    public List<Appointment> getAppointmentsByPatientId(int patientId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "FROM Appointment a WHERE a.patient.id = :patientId ORDER BY a.appointmentDate, a.appointmentTime",
                    Appointment.class)
                    .setParameter("patientId", patientId)
                    .list();
        }
    }

    // Get appointments for a doctor
    public List<Appointment> getAppointmentsByDoctorId(int doctorId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "FROM Appointment a WHERE a.doctor.id = :doctorId ORDER BY a.appointmentDate, a.appointmentTime",
                    Appointment.class)
                    .setParameter("doctorId", doctorId)
                    .list();
        }
    }

    // Get all appointments (admin view)
    public List<Appointment> getAllAppointments() {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery("FROM Appointment a ORDER BY a.appointmentDate, a.appointmentTime", Appointment.class)
                    .list();
        }
    }

    // **New**: Get patients who have appointments with a specific doctor
    public List<User> getPatientsByDoctorAppointments(int doctorId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "SELECT DISTINCT a.patient FROM Appointment a " +
                    "WHERE a.doctor.id = :doctorId ORDER BY a.patient.username", User.class)
                    .setParameter("doctorId", doctorId)
                    .list();
        }
    }

    // Optional: update appointment status
    public void updateAppointmentStatus(int appointmentId, String status) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            Appointment appointment = session.get(Appointment.class, appointmentId);
            if (appointment != null) {
                appointment.setStatus(status);
                session.update(appointment);
            }
            tx.commit();
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
        }
    }
}
