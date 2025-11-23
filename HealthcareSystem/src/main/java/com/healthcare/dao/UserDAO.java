package com.healthcare.dao;

import com.healthcare.model.User;
import com.healthcare.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;

import java.util.List;

public class UserDAO {

    // Save user and return generated ID
    public int saveUser(User user) {
        int generatedId = 0;
        Transaction tx = null;
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            tx = session.beginTransaction();
            generatedId = (int) session.save(user);
            tx.commit();
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
        }
        return generatedId;
    }

    // Get user by ID
    public User getUserById(int id) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.get(User.class, id);
        }
    }

    // Validate user for login
    public User validateUser(String username, String password) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "FROM User WHERE username = :username AND password = :password", User.class)
                    .setParameter("username", username)
                    .setParameter("password", password)
                    .uniqueResult();
        }
    }

    // Get all patients assigned to a specific doctor
    public List<User> getPatientsByDoctorId(int doctorId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "FROM User u WHERE u.role='PATIENT' AND u.assignedDoctor.id = :doctorId", User.class)
                    .setParameter("doctorId", doctorId)
                    .list();
        }
    }

    // Get only approved patients assigned to a specific doctor
    public List<User> getApprovedPatientsByDoctorId(int doctorId) {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "FROM User u WHERE u.role='PATIENT' AND u.assignedDoctor.id = :doctorId AND u.status='APPROVED' ORDER BY u.username",
                    User.class)
                    .setParameter("doctorId", doctorId)
                    .list();
        }
    }

    // Get all patients (for Admin)
    public List<User> getAllPatients() {
        try (Session session = HibernateUtil.getSessionFactory().openSession()) {
            return session.createQuery(
                    "FROM User WHERE role='PATIENT' ORDER BY username", User.class)
                    .list();
        }
    }
}
