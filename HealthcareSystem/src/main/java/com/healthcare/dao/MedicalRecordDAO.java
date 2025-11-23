package com.healthcare.dao;

import com.healthcare.model.MedicalRecord;
import com.healthcare.util.HibernateUtil;
import org.hibernate.Session;
import org.hibernate.Transaction;
import org.hibernate.query.Query;

import java.util.List;

public class MedicalRecordDAO {

    // Save a new medical record
    public boolean saveRecord(MedicalRecord record) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSession()) {
            tx = session.beginTransaction();
            session.save(record);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    // Update record
    public boolean updateRecord(MedicalRecord record) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSession()) {
            tx = session.beginTransaction();
            session.update(record);
            tx.commit();
            return true;
        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    // Get medical records by patient
    public List<MedicalRecord> getRecordsByPatientId(int patientId) {
        try (Session session = HibernateUtil.getSession()) {
            String hql = "FROM MedicalRecord mr WHERE mr.patient.id = :pid ORDER BY mr.recordDate DESC";
            Query<MedicalRecord> query = session.createQuery(hql, MedicalRecord.class);
            query.setParameter("pid", patientId);
            return query.getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    // Get medical records by doctor
    public List<MedicalRecord> getRecordsByDoctorId(int doctorId) {
        try (Session session = HibernateUtil.getSession()) {
            String hql = "FROM MedicalRecord mr WHERE mr.doctor.id = :did ORDER BY mr.recordDate DESC";
            Query<MedicalRecord> query = session.createQuery(hql, MedicalRecord.class);
            query.setParameter("did", doctorId);
            return query.getResultList();
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    // Delete record
    public boolean deleteRecord(int id) {
        Transaction tx = null;
        try (Session session = HibernateUtil.getSession()) {
            tx = session.beginTransaction();

            MedicalRecord record = session.get(MedicalRecord.class, id);
            if (record != null) {
                session.delete(record);
                tx.commit();
                return true;
            }

            // If not found, no rollback needed
            return false;

        } catch (Exception e) {
            if (tx != null) tx.rollback();
            e.printStackTrace();
            return false;
        }
    }

    // Get record by ID
    public MedicalRecord getRecordById(int id) {
        try (Session session = HibernateUtil.getSession()) {
            MedicalRecord record = session.get(MedicalRecord.class, id);
            if (record == null) {
                System.out.println("MedicalRecord with ID " + id + " not found.");
            }
            return record;
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }
}
